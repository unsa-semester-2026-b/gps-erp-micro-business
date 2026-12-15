import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:microerp_pos/data/services/api_client.dart';
import 'package:microerp_pos/data/services/local_storage_service.dart';
import 'package:microerp_pos/data/services/ws_service.dart';
import 'package:microerp_pos/domain/models.dart';
import 'package:microerp_pos/main.dart';
import 'package:microerp_pos/ui/view_models/app_view_model.dart';

class _FakeApiClient extends ApiClient {
  _FakeApiClient() : super(baseUrl: 'http://localhost:8080');

  UserRole currentRole = UserRole.clerk;

  @override
  Future<AuthSession> login(String username, String password) async {
    currentRole = username == 'titular' ? UserRole.owner : UserRole.clerk;
    return AuthSession(
      token: 'fake-jwt-token',
      user: AppUser(
        id: 'u1',
        merchantId: 'm1',
        username: username,
        fullName: currentRole == UserRole.owner ? 'Pepe Titular' : 'Rosa Cajera',
        role: currentRole,
      ),
      merchant: MerchantInfo(
        id: 'm1',
        businessName: 'Bodega Test',
        ownerName: 'Pepe Titular',
        rusCategory: 1,
        kycStatus: 'VERIFIED_SBS',
        segregatedCci: currentRole == UserRole.owner ? '002191123456' : '',
        balanceCents: currentRole == UserRole.owner ? 125000 : 0,
      ),
    );
  }

  @override
  Future<List<ProductItem>> listProducts() async => const [
        ProductItem(
          id: 'p1',
          sku: 'ARR-01',
          name: 'Arroz Extra 1kg',
          category: 'Abarrotes',
          priceCents: 480,
          costCents: 390,
          stock: 3,
          minStock: 5,
        ),
      ];

  @override
  Future<List<CustomerItem>> listCustomers() async => const [
        CustomerItem(
          id: 'c1',
          name: 'Sra. Carmen',
          phone: '987654321',
          creditLimitCents: 10000,
          debtCents: 2000,
        ),
      ];

  @override
  Future<ShiftRecord?> getCurrentShift() async => ShiftRecord(
        id: 'sh1',
        operatorName: 'Rosa Cajera',
        openingCashCents: 10000,
        expectedCashCents: 0,
        countedCashCents: 0,
        varianceCents: 0,
        status: 'OPEN',
        openedAt: DateTime(2026, 12, 10),
      );

  @override
  Future<List<SaleRecord>> listCurrentShiftSales() async => const [];

  @override
  Future<SaleRecord> createSale(Map<String, dynamic> payload) async {
    return SaleRecord(
      id: 'sal_1',
      idempotencyKey: payload['idempotency_key'] as String,
      totalCents: payload['amount_cents'] as int,
      method: payload['method'] as String,
      status: payload['method'] == 'QR_DYNAMIC' ? 'PENDING' : 'PAID',
      qrTransactionId: 'LIGO-TX-TEST-0001',
      qrPayload: '00020101021226380010PE.BCRP.QR',
      offlineQueued: false,
      createdAt: DateTime(2026, 12, 10),
    );
  }

  @override
  Future<void> simulateLigoFraud(String txId, int amountCents) async {
    throw ApiException(401, 'firma HMAC inválida: posible fraude');
  }

  @override
  Future<void> simulateLigoPay(String txId, int amountCents) async {}

  @override
  Future<int> syncBatch(List<OfflineQueuedSale> queued) async => queued.length;

  @override
  Future<TreasurySummaryModel> getTreasurySummary() async =>
      const TreasurySummaryModel(
        segregatedCci: '002191123456',
        balanceCents: 125000,
        kycStatus: 'VERIFIED_SBS',
        payouts: [],
        auditEvents: [],
      );

  @override
  Future<RusStatusModel> getRusStatus() async => const RusStatusModel(
        category: 1,
        monthlySalesCents: 410000,
        limitCents: 500000,
        thresholdCents: 400000,
        usagePercent: 82.0,
        alertTriggered: true,
        limitExceeded: false,
        recommendationText: 'ATENCIÓN: Alcanzó 82.0% del tope mensual.',
      );

  @override
  Future<List<ShiftRecord>> listShiftHistory() async => const [];

  @override
  Future<List<AppUser>> listOperators() async => const [];
}

class _FakeWsService extends WsService {
  @override
  void connect(String token) {}
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Clerk RBAC hides Owner tab and POS QR anti-fraud loop works',
      (tester) async {
    final vm = AppViewModel(
      api: _FakeApiClient(),
      storage: LocalStorageService(),
      ws: _FakeWsService(),
    );
    await tester.pumpWidget(MicroErpApp(vm: vm));

    await tester.tap(find.byKey(const ValueKey('demo_clerk_btn')));
    await tester.pumpAndSettle();

    // Clerk sees POS, Stock, Fiados, Caja, but NOT Dueño
    expect(find.byKey(const ValueKey('nav_pos')), findsOneWidget);
    expect(find.byKey(const ValueKey('nav_owner')), findsNothing);

    // Tap Numpad 1 5 -> S/ 15.00
    await tester.tap(find.byKey(const ValueKey('numpad_1')));
    await tester.tap(find.byKey(const ValueKey('numpad_5')));
    await tester.pump();
    expect(find.text('S/ 15.00'), findsOneWidget);

    // Start Dynamic QR -> Simulate Fraud -> Simulate Valid Payment -> Green Screen
    await tester.ensureVisible(find.byKey(const ValueKey('checkout_qr_btn')));
    await tester.tap(find.byKey(const ValueKey('checkout_qr_btn')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('qr_image_box')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('sandbox_fraud_btn')));
    await tester.tap(find.byKey(const ValueKey('sandbox_fraud_btn')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('qr_fraud_alert')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('sandbox_pay_valid_btn')));
    await tester.tap(find.byKey(const ValueKey('sandbox_pay_valid_btn')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('qr_green_confirmation_screen')),
        findsOneWidget);
  });

  testWidgets('Owner sees Dueño tab with EEDE Balance and Nuevo RUS 80% alert',
      (tester) async {
    final vm = AppViewModel(
      api: _FakeApiClient(),
      storage: LocalStorageService(),
      ws: _FakeWsService(),
    );
    await tester.pumpWidget(MicroErpApp(vm: vm));

    await tester.ensureVisible(find.byKey(const ValueKey('demo_owner_btn')));
    await tester.tap(find.byKey(const ValueKey('demo_owner_btn')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('nav_owner')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('nav_owner')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('owner_treasury_card')), findsOneWidget);
    expect(find.byKey(const ValueKey('rus_alert_banner')), findsOneWidget);
  });

  test('Offline outbox queues sales and clears upon sync', () async {
    final vm = AppViewModel(
      api: _FakeApiClient(),
      storage: LocalStorageService(),
      ws: _FakeWsService(),
    );
    await vm.login('cajero1', '1234');
    await vm.toggleOffline(true);
    vm.tapNumpad('2');
    vm.tapNumpad('0');
    final ok = await vm.checkoutCashOrFiado(method: 'CASH');
    expect(ok, isTrue);
    expect(vm.outbox.length, 1);

    await vm.toggleOffline(false);
    expect(vm.outbox.length, 0);
  });

  testWidgets('Onboarding KYC renders without overflow on narrow screens',
      (tester) async {
    tester.view.physicalSize = const Size(340, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final vm = AppViewModel(
      api: _FakeApiClient(),
      storage: LocalStorageService(),
      ws: _FakeWsService(),
    );
    await tester.pumpWidget(MicroErpApp(vm: vm));

    await tester.tap(find.byKey(const ValueKey('mode_kyc_tab')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('kyc_rus_dropdown')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
