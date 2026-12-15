import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/app_config.dart';
import '../../domain/models.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException(this.statusCode, this.message);

  @override
  String toString() => message;
}

class ApiClient {
  final http.Client _client;
  final String baseUrl;
  String? _token;

  ApiClient({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        baseUrl = baseUrl ?? AppConfig.baseUrl;

  void setToken(String? token) {
    _token = token;
  }

  Map<String, String> _headers() => {
        'Content-Type': 'application/json',
        if (_token != null && _token!.isNotEmpty)
          'Authorization': 'Bearer $_token',
      };

  dynamic _decodeResponse(http.Response resp) {
    final body = resp.body.isEmpty ? '{}' : resp.body;
    final parsed = jsonDecode(body);
    if (resp.statusCode >= 400) {
      final msg = parsed is Map && parsed['error'] != null
          ? parsed['error'].toString()
          : 'Error HTTP ${resp.statusCode}';
      throw ApiException(resp.statusCode, msg);
    }
    return parsed;
  }

  Future<AuthSession> login(String username, String password) async {
    final resp = await _client.post(
      Uri.parse('$baseUrl/api/v1/auth/login'),
      headers: _headers(),
      body: jsonEncode({'username': username, 'password': password}),
    );
    return AuthSession.fromJson(
      Map<String, dynamic>.from(_decodeResponse(resp) as Map),
    );
  }

  Future<AuthSession> registerKyc(Map<String, dynamic> payload) async {
    final resp = await _client.post(
      Uri.parse('$baseUrl/api/v1/onboarding/register'),
      headers: _headers(),
      body: jsonEncode(payload),
    );
    return AuthSession.fromJson(
      Map<String, dynamic>.from(_decodeResponse(resp) as Map),
    );
  }

  Future<List<ProductItem>> listProducts() async {
    final resp = await _client.get(
      Uri.parse('$baseUrl/api/v1/products'),
      headers: _headers(),
    );
    final list = _decodeResponse(resp) as List;
    return list
        .map((e) => ProductItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<ProductItem> createProduct(Map<String, dynamic> payload) async {
    final resp = await _client.post(
      Uri.parse('$baseUrl/api/v1/products'),
      headers: _headers(),
      body: jsonEncode(payload),
    );
    return ProductItem.fromJson(
      Map<String, dynamic>.from(_decodeResponse(resp) as Map),
    );
  }

  Future<ProductItem> updateProduct(
      String id, Map<String, dynamic> payload) async {
    final resp = await _client.patch(
      Uri.parse('$baseUrl/api/v1/products/$id'),
      headers: _headers(),
      body: jsonEncode(payload),
    );
    return ProductItem.fromJson(
      Map<String, dynamic>.from(_decodeResponse(resp) as Map),
    );
  }

  Future<List<CustomerItem>> listCustomers() async {
    final resp = await _client.get(
      Uri.parse('$baseUrl/api/v1/customers'),
      headers: _headers(),
    );
    final list = _decodeResponse(resp) as List;
    return list
        .map((e) => CustomerItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<CustomerItem> createCustomer(Map<String, dynamic> payload) async {
    final resp = await _client.post(
      Uri.parse('$baseUrl/api/v1/customers'),
      headers: _headers(),
      body: jsonEncode(payload),
    );
    return CustomerItem.fromJson(
      Map<String, dynamic>.from(_decodeResponse(resp) as Map),
    );
  }

  Future<CustomerItem> recordFiadoPayment(
      String customerId, int amountCents) async {
    final resp = await _client.post(
      Uri.parse('$baseUrl/api/v1/customers/$customerId/payments'),
      headers: _headers(),
      body: jsonEncode({'amount_cents': amountCents}),
    );
    return CustomerItem.fromJson(
      Map<String, dynamic>.from(_decodeResponse(resp) as Map),
    );
  }

  Future<SaleRecord> createSale(Map<String, dynamic> payload) async {
    final resp = await _client.post(
      Uri.parse('$baseUrl/api/v1/sales'),
      headers: _headers(),
      body: jsonEncode(payload),
    );
    return SaleRecord.fromJson(
      Map<String, dynamic>.from(_decodeResponse(resp) as Map),
    );
  }

  Future<List<SaleRecord>> listCurrentShiftSales() async {
    final resp = await _client.get(
      Uri.parse('$baseUrl/api/v1/sales/current-shift'),
      headers: _headers(),
    );
    final list = _decodeResponse(resp) as List;
    return list
        .map((e) => SaleRecord.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<int> syncBatch(List<OfflineQueuedSale> queued) async {
    final resp = await _client.post(
      Uri.parse('$baseUrl/api/v1/sync/batch'),
      headers: _headers(),
      body: jsonEncode({'sales': queued.map((e) => e.toSyncJson()).toList()}),
    );
    final map = Map<String, dynamic>.from(_decodeResponse(resp) as Map);
    return (map['synced_count'] as num?)?.toInt() ?? 0;
  }

  Future<void> simulateLigoPay(String txId, int amountCents) async {
    final resp = await _client.post(
      Uri.parse('$baseUrl/api/v1/sandbox/ligo/simulate-pay'),
      headers: _headers(),
      body: jsonEncode({
        'transaction_id': txId,
        'amount_cents': amountCents,
        'payer_wallet': 'Yape',
      }),
    );
    _decodeResponse(resp);
  }

  Future<void> simulateLigoFraud(String txId, int amountCents) async {
    final resp = await _client.post(
      Uri.parse('$baseUrl/api/v1/sandbox/ligo/simulate-fraud'),
      headers: _headers(),
      body: jsonEncode({
        'transaction_id': txId,
        'amount_cents': amountCents,
      }),
    );
    _decodeResponse(resp);
  }

  Future<void> resetDemoSandbox() async {
    final resp = await _client.post(
      Uri.parse('$baseUrl/api/v1/sandbox/reset'),
      headers: _headers(),
    );
    _decodeResponse(resp);
  }

  Future<ShiftRecord?> getCurrentShift() async {
    final resp = await _client.get(
      Uri.parse('$baseUrl/api/v1/shifts/current'),
      headers: _headers(),
    );
    if (resp.statusCode == 400 || resp.statusCode == 404) {
      return null;
    }
    return ShiftRecord.fromJson(
      Map<String, dynamic>.from(_decodeResponse(resp) as Map),
    );
  }

  Future<ShiftRecord> openShift(int openingCashCents) async {
    final resp = await _client.post(
      Uri.parse('$baseUrl/api/v1/shifts/open'),
      headers: _headers(),
      body: jsonEncode({'opening_cash_cents': openingCashCents}),
    );
    return ShiftRecord.fromJson(
      Map<String, dynamic>.from(_decodeResponse(resp) as Map),
    );
  }

  Future<ShiftRecord> closeShift(int countedCashCents) async {
    final resp = await _client.post(
      Uri.parse('$baseUrl/api/v1/shifts/close'),
      headers: _headers(),
      body: jsonEncode({'counted_cash_cents': countedCashCents}),
    );
    return ShiftRecord.fromJson(
      Map<String, dynamic>.from(_decodeResponse(resp) as Map),
    );
  }

  Future<List<ShiftRecord>> listShiftHistory() async {
    final resp = await _client.get(
      Uri.parse('$baseUrl/api/v1/shifts/history'),
      headers: _headers(),
    );
    final list = _decodeResponse(resp) as List;
    return list
        .map((e) => ShiftRecord.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<TreasurySummaryModel> getTreasurySummary() async {
    final resp = await _client.get(
      Uri.parse('$baseUrl/api/v1/treasury'),
      headers: _headers(),
    );
    return TreasurySummaryModel.fromJson(
      Map<String, dynamic>.from(_decodeResponse(resp) as Map),
    );
  }

  Future<void> executePayOut(
      String destination, int amountCents, String pin) async {
    final resp = await _client.post(
      Uri.parse('$baseUrl/api/v1/treasury/payout'),
      headers: _headers(),
      body: jsonEncode({
        'destination': destination,
        'amount_cents': amountCents,
        'pin': pin,
      }),
    );
    _decodeResponse(resp);
  }

  Future<RusStatusModel> getRusStatus() async {
    final resp = await _client.get(
      Uri.parse('$baseUrl/api/v1/tax/rus-status'),
      headers: _headers(),
    );
    return RusStatusModel.fromJson(
      Map<String, dynamic>.from(_decodeResponse(resp) as Map),
    );
  }

  Future<List<AppUser>> listOperators() async {
    final resp = await _client.get(
      Uri.parse('$baseUrl/api/v1/staff'),
      headers: _headers(),
    );
    final list = _decodeResponse(resp) as List;
    return list
        .map((e) => AppUser.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<AppUser> createOperator(
      String username, String fullName, String password) async {
    final resp = await _client.post(
      Uri.parse('$baseUrl/api/v1/staff'),
      headers: _headers(),
      body: jsonEncode({
        'username': username,
        'full_name': fullName,
        'password': password,
      }),
    );
    return AppUser.fromJson(
      Map<String, dynamic>.from(_decodeResponse(resp) as Map),
    );
  }
}
