import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../../data/services/api_client.dart';
import '../../data/services/local_storage_service.dart';
import '../../data/services/ws_service.dart';
import '../../domain/models.dart';

class CartLine {
  final ProductItem product;
  final int quantity;
  const CartLine({required this.product, required this.quantity});
  int get subtotalCents => product.priceCents * quantity;
}

class AppViewModel extends ChangeNotifier {
  final ApiClient api;
  final LocalStorageService storage;
  final WsService ws;
  final _uuid = const Uuid();

  AppViewModel({
    required this.api,
    required this.storage,
    required this.ws,
  }) {
    _wsSub = ws.events.listen(_handleWsEvent);
  }

  StreamSubscription? _wsSub;

  AuthSession? session;
  bool isLoading = false;
  bool isOffline = false;
  String? errorMessage;
  String? infoMessage;

  List<ProductItem> products = [];
  List<CustomerItem> customers = [];
  List<SaleRecord> currentShiftSales = [];
  List<OfflineQueuedSale> outbox = [];
  ShiftRecord? currentShift;
  ShiftRecord? lastClosedShift;

  // Owner-only data (structurally empty for CLERK)
  TreasurySummaryModel? treasury;
  RusStatusModel? rusStatus;
  List<ShiftRecord> shiftHistory = [];
  List<AppUser> operators = [];

  // POS state
  String numpadText = '';
  final List<CartLine> cart = [];
  SaleRecord? pendingQrSale;
  SaleRecord? confirmedQrSale;
  String? qrFraudError;

  bool get isAuthenticated => session != null;
  bool get isOwner => session?.user.role == UserRole.owner;

  int get cartTotalCents =>
      cart.fold(0, (sum, line) => sum + line.subtotalCents);

  int get activeAmountCents {
    if (cart.isNotEmpty) return cartTotalCents;
    final parsed = double.tryParse(numpadText.isEmpty ? '0' : numpadText) ?? 0;
    return (parsed * 100).round();
  }

  List<ProductItem> get lowStockProducts =>
      products.where((p) => p.isLowStock).toList();

  void clearMessages() {
    errorMessage = null;
    infoMessage = null;
    notifyListeners();
  }

  Future<void> initFromStorage() async {
    outbox = await storage.loadOutbox();
    products = await storage.loadCachedProducts();
    customers = await storage.loadCachedCustomers();
    notifyListeners();
  }

  Future<bool> resetDemoData() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await api.resetDemoSandbox();
      outbox = [];
      await storage.saveOutbox([]);
      infoMessage = 'Datos demo reiniciados a estado inicial limpio.';
      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String username, String password) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      session = await api.login(username, password);
      api.setToken(session!.token);
      ws.connect(session!.token);
      await refreshAll();
      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> registerKyc(Map<String, dynamic> payload) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      session = await api.registerKyc(payload);
      api.setToken(session!.token);
      ws.connect(session!.token);
      await api.openShift(10000);
      await refreshAll();
      infoMessage =
          'Cuenta EEDE creada. CCI: ${session!.merchant.segregatedCci}';
      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void logout() {
    ws.disconnect();
    api.setToken(null);
    session = null;
    treasury = null;
    rusStatus = null;
    shiftHistory = [];
    operators = [];
    currentShift = null;
    lastClosedShift = null;
    pendingQrSale = null;
    confirmedQrSale = null;
    qrFraudError = null;
    cart.clear();
    numpadText = '';
    errorMessage = null;
    infoMessage = null;
    notifyListeners();
  }

  Future<void> refreshAll() async {
    if (!isAuthenticated || isOffline) return;
    try {
      products = await api.listProducts();
      await storage.cacheProducts(products);

      customers = await api.listCustomers();
      await storage.cacheCustomers(customers);

      currentShift = await api.getCurrentShift();
      currentShiftSales = await api.listCurrentShiftSales();
      outbox = await storage.loadOutbox();

      if (isOwner) {
        treasury = await api.getTreasurySummary();
        rusStatus = await api.getRusStatus();
        shiftHistory = await api.listShiftHistory();
        operators = await api.listOperators();
      }
    } catch (e) {
      errorMessage = e.toString();
    }
    notifyListeners();
  }

  Future<void> toggleOffline(bool offline) async {
    isOffline = offline;
    infoMessage = offline
        ? 'Modo Sin Conexión activo: ventas en efectivo/fiado se guardan en cola.'
        : 'Conexión restaurada.';
    notifyListeners();
    if (!offline && outbox.isNotEmpty) {
      await syncOutbox();
    }
  }

  void tapNumpad(String key) {
    if (cart.isNotEmpty) cart.clear();
    if (key == 'C') {
      numpadText = '';
    } else if (key == 'DEL') {
      if (numpadText.isNotEmpty) {
        numpadText = numpadText.substring(0, numpadText.length - 1);
      }
    } else if (key == '.') {
      if (!numpadText.contains('.')) {
        numpadText = numpadText.isEmpty ? '0.' : '$numpadText.';
      }
    } else {
      if (numpadText.contains('.')) {
        final decimals = numpadText.split('.')[1];
        if (decimals.length >= 2) return;
      }
      if (numpadText == '0' && key != '.') {
        numpadText = key;
      } else if (numpadText.length < 7) {
        numpadText += key;
      }
    }
    notifyListeners();
  }

  void addProductToCart(ProductItem product) {
    numpadText = '';
    final idx = cart.indexWhere((c) => c.product.id == product.id);
    if (idx >= 0) {
      final existing = cart[idx];
      if (existing.quantity + 1 > product.stock) {
        errorMessage = 'Stock máximo alcanzado para ${product.name}';
        notifyListeners();
        return;
      }
      cart[idx] = CartLine(product: product, quantity: existing.quantity + 1);
    } else {
      if (product.stock <= 0) {
        errorMessage = '${product.name} sin stock disponible';
        notifyListeners();
        return;
      }
      cart.add(CartLine(product: product, quantity: 1));
    }
    notifyListeners();
  }

  void clearCartAndAmount() {
    cart.clear();
    numpadText = '';
    notifyListeners();
  }

  List<Map<String, dynamic>> _buildItemsPayload() => cart
      .map((c) => {'product_id': c.product.id, 'quantity': c.quantity})
      .toList();

  Future<bool> checkoutCashOrFiado({
    required String method,
    String? customerId,
  }) async {
    final amount = activeAmountCents;
    if (amount <= 0) {
      errorMessage = 'Ingresa un monto o producto mayor a S/ 0.00';
      notifyListeners();
      return false;
    }

    final idemKey = _uuid.v4();
    final itemsPayload = _buildItemsPayload();

    if (isOffline) {
      final q = OfflineQueuedSale(
        idempotencyKey: idemKey,
        method: method,
        amountCents: amount,
        customerId: customerId,
        items: itemsPayload,
        queuedAt: DateTime.now(),
      );
      outbox = [...outbox, q];
      await storage.saveOutbox(outbox);
      // Optimistically update local product stock cache
      for (final line in cart) {
        final idx = products.indexWhere((p) => p.id == line.product.id);
        if (idx >= 0) {
          final p = products[idx];
          products[idx] = ProductItem(
            id: p.id,
            sku: p.sku,
            name: p.name,
            category: p.category,
            priceCents: p.priceCents,
            costCents: p.costCents,
            stock: (p.stock - line.quantity).clamp(0, 99999),
            minStock: p.minStock,
          );
        }
      }
      clearCartAndAmount();
      infoMessage =
          'Venta guardada offline (${formatSoles(amount)}). En cola: ${outbox.length}';
      notifyListeners();
      return true;
    }

    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await api.createSale({
        'idempotency_key': idemKey,
        'method': method,
        'amount_cents': amount,
        'customer_id': ?customerId,
        if (itemsPayload.isNotEmpty) 'items': itemsPayload,
      });
      clearCartAndAmount();
      infoMessage = 'Venta ${method == 'FIADO' ? 'al fiado' : 'en efectivo'} registrada (${formatSoles(amount)})';
      await refreshAll();
      return true;
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<SaleRecord?> startDynamicQrSale() async {
    if (isOffline) {
      errorMessage = 'El cobro con QR Dinámico requiere conexión a Internet.';
      notifyListeners();
      return null;
    }
    final amount = activeAmountCents;
    if (amount <= 0) {
      errorMessage = 'Ingresa un monto o selecciona productos antes de generar QR.';
      notifyListeners();
      return null;
    }

    isLoading = true;
    errorMessage = null;
    qrFraudError = null;
    confirmedQrSale = null;
    notifyListeners();
    try {
      final sale = await api.createSale({
        'idempotency_key': _uuid.v4(),
        'method': 'QR_DYNAMIC',
        'amount_cents': amount,
        if (cart.isNotEmpty) 'items': _buildItemsPayload(),
      });
      pendingQrSale = sale;
      clearCartAndAmount();
      notifyListeners();
      return sale;
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      return null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> simulateValidQrPayment() async {
    final sale = pendingQrSale;
    if (sale == null) return;
    qrFraudError = null;
    notifyListeners();
    try {
      await api.simulateLigoPay(sale.qrTransactionId, sale.totalCents);
      // Fallback confirmation if WS didn't deliver yet
      await Future<void>.delayed(const Duration(milliseconds: 250));
      if (confirmedQrSale == null && pendingQrSale?.id == sale.id) {
        confirmedQrSale = SaleRecord(
          id: sale.id,
          idempotencyKey: sale.idempotencyKey,
          totalCents: sale.totalCents,
          method: sale.method,
          status: 'PAID',
          qrTransactionId: sale.qrTransactionId,
          qrPayload: sale.qrPayload,
          offlineQueued: false,
          createdAt: sale.createdAt,
        );
        pendingQrSale = null;
        await refreshAll();
        notifyListeners();
      }
    } catch (e) {
      qrFraudError = e.toString();
      notifyListeners();
    }
  }

  Future<void> simulateFraudQrAttempt() async {
    final sale = pendingQrSale;
    if (sale == null) return;
    try {
      await api.simulateLigoFraud(sale.qrTransactionId, sale.totalCents);
    } catch (e) {
      qrFraudError = 'BLOQUEADO ANTI-YAPAZO: $e';
      notifyListeners();
    }
  }

  void dismissQrModal() {
    pendingQrSale = null;
    confirmedQrSale = null;
    qrFraudError = null;
    notifyListeners();
  }

  void _handleWsEvent(WsEvent ev) {
    if (ev.type == 'PAYMENT_CONFIRMED') {
      final saleId = ev.payload['sale_id'] as String? ?? '';
      if (pendingQrSale != null && pendingQrSale!.id == saleId) {
        confirmedQrSale = SaleRecord(
          id: pendingQrSale!.id,
          idempotencyKey: pendingQrSale!.idempotencyKey,
          totalCents: pendingQrSale!.totalCents,
          method: pendingQrSale!.method,
          status: 'PAID',
          qrTransactionId: pendingQrSale!.qrTransactionId,
          qrPayload: pendingQrSale!.qrPayload,
          offlineQueued: false,
          createdAt: pendingQrSale!.createdAt,
        );
        pendingQrSale = null;
        notifyListeners();
      }
      refreshAll();
    } else if (ev.type == 'PAYMENT_FRAUD_BLOCKED') {
      qrFraudError = ev.payload['reason'] as String? ??
          'Firma criptográfica HMAC inválida';
      notifyListeners();
    } else if (ev.type == 'RUS_THRESHOLD_ALERT' && isOwner) {
      rusStatus = RusStatusModel.fromJson(ev.payload);
      notifyListeners();
    }
  }

  Future<int> syncOutbox() async {
    if (outbox.isEmpty || isOffline) return 0;
    try {
      final count = await api.syncBatch(outbox);
      outbox = [];
      await storage.saveOutbox([]);
      infoMessage = 'Sincronización completada: $count operaciones enviadas.';
      await refreshAll();
      return count;
    } catch (e) {
      errorMessage = 'Error al sincronizar cola: $e';
      notifyListeners();
      return 0;
    }
  }

  Future<bool> createProduct(Map<String, dynamic> payload) async {
    try {
      await api.createProduct(payload);
      infoMessage = 'Producto registrado';
      await refreshAll();
      return true;
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> restockProduct(ProductItem p, int addQty) async {
    try {
      await api.updateProduct(p.id, {
        'sku': p.sku,
        'name': p.name,
        'category': p.category,
        'price_cents': p.priceCents,
        'cost_cents': p.costCents,
        'stock': p.stock + addQty,
        'min_stock': p.minStock,
      });
      await refreshAll();
      return true;
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> createCustomer(Map<String, dynamic> payload) async {
    try {
      await api.createCustomer(payload);
      infoMessage = 'Cliente de fiados creado';
      await refreshAll();
      return true;
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> recordFiadoPayment(String customerId, int amountCents) async {
    try {
      await api.recordFiadoPayment(customerId, amountCents);
      infoMessage = 'Abono registrado (${formatSoles(amountCents)})';
      await refreshAll();
      return true;
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> openShift(int openingCashCents) async {
    try {
      currentShift = await api.openShift(openingCashCents);
      lastClosedShift = null;
      infoMessage = 'Turno de caja abierto';
      await refreshAll();
      return true;
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> blindCloseShift(int countedCashCents) async {
    try {
      lastClosedShift = await api.closeShift(countedCashCents);
      currentShift = null;
      infoMessage = 'Arqueo ciego cerrado correctamente';
      await refreshAll();
      return true;
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> createOperator(
      String username, String fullName, String password) async {
    try {
      await api.createOperator(username, fullName, password);
      infoMessage = 'Operador $fullName creado';
      await refreshAll();
      return true;
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> executePayOut(
      String destination, int amountCents, String pin) async {
    try {
      await api.executePayOut(destination, amountCents, pin);
      infoMessage =
          'Retiro PayOut exitoso: ${formatSoles(amountCents)} hacia $destination';
      await refreshAll();
      return true;
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _wsSub?.cancel();
    ws.dispose();
    super.dispose();
  }
}
