import 'dart:convert';

enum UserRole { owner, clerk }

UserRole parseRole(String raw) =>
    raw.toUpperCase() == 'OWNER' ? UserRole.owner : UserRole.clerk;

String formatSoles(int cents) {
  final neg = cents < 0;
  final abs = cents.abs();
  final whole = abs ~/ 100;
  final rem = (abs % 100).toString().padLeft(2, '0');
  return '${neg ? '-' : ''}S/ $whole.$rem';
}

class AppUser {
  final String id;
  final String merchantId;
  final String username;
  final String fullName;
  final UserRole role;

  const AppUser({
    required this.id,
    required this.merchantId,
    required this.username,
    required this.fullName,
    required this.role,
  });

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: j['id'] as String? ?? '',
        merchantId: j['merchant_id'] as String? ?? '',
        username: j['username'] as String? ?? '',
        fullName: j['full_name'] as String? ?? '',
        role: parseRole(j['role'] as String? ?? 'CLERK'),
      );
}

class MerchantInfo {
  final String id;
  final String businessName;
  final String ownerName;
  final int rusCategory;
  final String kycStatus;
  final String segregatedCci;
  final int balanceCents;

  const MerchantInfo({
    required this.id,
    required this.businessName,
    required this.ownerName,
    required this.rusCategory,
    required this.kycStatus,
    required this.segregatedCci,
    required this.balanceCents,
  });

  factory MerchantInfo.fromJson(Map<String, dynamic> j) => MerchantInfo(
        id: j['id'] as String? ?? '',
        businessName: j['business_name'] as String? ?? '',
        ownerName: j['owner_name'] as String? ?? '',
        rusCategory: (j['rus_category'] as num?)?.toInt() ?? 1,
        kycStatus: j['kyc_status'] as String? ?? '',
        segregatedCci: j['segregated_cci'] as String? ?? '',
        balanceCents: (j['balance_cents'] as num?)?.toInt() ?? 0,
      );
}

class AuthSession {
  final String token;
  final AppUser user;
  final MerchantInfo merchant;

  const AuthSession({
    required this.token,
    required this.user,
    required this.merchant,
  });

  factory AuthSession.fromJson(Map<String, dynamic> j) => AuthSession(
        token: j['token'] as String,
        user: AppUser.fromJson(j['user'] as Map<String, dynamic>),
        merchant: MerchantInfo.fromJson(j['merchant'] as Map<String, dynamic>),
      );
}

class ProductItem {
  final String id;
  final String sku;
  final String name;
  final String category;
  final int priceCents;
  final int costCents;
  final int stock;
  final int minStock;

  const ProductItem({
    required this.id,
    required this.sku,
    required this.name,
    required this.category,
    required this.priceCents,
    required this.costCents,
    required this.stock,
    required this.minStock,
  });

  bool get isLowStock => stock <= minStock;

  factory ProductItem.fromJson(Map<String, dynamic> j) => ProductItem(
        id: j['id'] as String? ?? '',
        sku: j['sku'] as String? ?? '',
        name: j['name'] as String? ?? '',
        category: j['category'] as String? ?? 'Abarrotes',
        priceCents: (j['price_cents'] as num?)?.toInt() ?? 0,
        costCents: (j['cost_cents'] as num?)?.toInt() ?? 0,
        stock: (j['stock'] as num?)?.toInt() ?? 0,
        minStock: (j['min_stock'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'sku': sku,
        'name': name,
        'category': category,
        'price_cents': priceCents,
        'cost_cents': costCents,
        'stock': stock,
        'min_stock': minStock,
      };
}

class CustomerItem {
  final String id;
  final String name;
  final String phone;
  final int creditLimitCents;
  final int debtCents;

  const CustomerItem({
    required this.id,
    required this.name,
    required this.phone,
    required this.creditLimitCents,
    required this.debtCents,
  });

  int get availableCents =>
      (creditLimitCents - debtCents).clamp(0, creditLimitCents);

  factory CustomerItem.fromJson(Map<String, dynamic> j) => CustomerItem(
        id: j['id'] as String? ?? '',
        name: j['name'] as String? ?? '',
        phone: j['phone'] as String? ?? '',
        creditLimitCents: (j['credit_limit_cents'] as num?)?.toInt() ?? 0,
        debtCents: (j['debt_cents'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'credit_limit_cents': creditLimitCents,
        'debt_cents': debtCents,
      };
}

class SaleRecord {
  final String id;
  final String idempotencyKey;
  final int totalCents;
  final String method;
  final String status;
  final String qrTransactionId;
  final String qrPayload;
  final bool offlineQueued;
  final DateTime createdAt;

  const SaleRecord({
    required this.id,
    required this.idempotencyKey,
    required this.totalCents,
    required this.method,
    required this.status,
    required this.qrTransactionId,
    required this.qrPayload,
    required this.offlineQueued,
    required this.createdAt,
  });

  factory SaleRecord.fromJson(Map<String, dynamic> j) => SaleRecord(
        id: j['id'] as String? ?? '',
        idempotencyKey: j['idempotency_key'] as String? ?? '',
        totalCents: (j['total_cents'] as num?)?.toInt() ?? 0,
        method: j['method'] as String? ?? 'CASH',
        status: j['status'] as String? ?? 'PAID',
        qrTransactionId: j['qr_transaction_id'] as String? ?? '',
        qrPayload: j['qr_payload'] as String? ?? '',
        offlineQueued: j['offline_queued'] as bool? ?? false,
        createdAt: DateTime.tryParse(j['created_at'] as String? ?? '') ??
            DateTime.now(),
      );
}

class ShiftRecord {
  final String id;
  final String operatorName;
  final int openingCashCents;
  final int expectedCashCents;
  final int countedCashCents;
  final int varianceCents;
  final String status;
  final DateTime openedAt;

  const ShiftRecord({
    required this.id,
    required this.operatorName,
    required this.openingCashCents,
    required this.expectedCashCents,
    required this.countedCashCents,
    required this.varianceCents,
    required this.status,
    required this.openedAt,
  });

  factory ShiftRecord.fromJson(Map<String, dynamic> j) => ShiftRecord(
        id: j['id'] as String? ?? '',
        operatorName: j['operator_name'] as String? ?? '',
        openingCashCents: (j['opening_cash_cents'] as num?)?.toInt() ?? 0,
        expectedCashCents: (j['expected_cash_cents'] as num?)?.toInt() ?? 0,
        countedCashCents: (j['counted_cash_cents'] as num?)?.toInt() ?? 0,
        varianceCents: (j['variance_cents'] as num?)?.toInt() ?? 0,
        status: j['status'] as String? ?? 'OPEN',
        openedAt: DateTime.tryParse(j['opened_at'] as String? ?? '') ??
            DateTime.now(),
      );
}

class RusStatusModel {
  final int category;
  final int monthlySalesCents;
  final int limitCents;
  final int thresholdCents;
  final double usagePercent;
  final bool alertTriggered;
  final bool limitExceeded;
  final String recommendationText;

  const RusStatusModel({
    required this.category,
    required this.monthlySalesCents,
    required this.limitCents,
    required this.thresholdCents,
    required this.usagePercent,
    required this.alertTriggered,
    required this.limitExceeded,
    required this.recommendationText,
  });

  factory RusStatusModel.fromJson(Map<String, dynamic> j) => RusStatusModel(
        category: (j['category'] as num?)?.toInt() ?? 1,
        monthlySalesCents: (j['monthly_sales_cents'] as num?)?.toInt() ?? 0,
        limitCents: (j['limit_cents'] as num?)?.toInt() ?? 500000,
        thresholdCents: (j['threshold_cents'] as num?)?.toInt() ?? 400000,
        usagePercent: (j['usage_percent'] as num?)?.toDouble() ?? 0.0,
        alertTriggered: j['alert_triggered'] as bool? ?? false,
        limitExceeded: j['limit_exceeded'] as bool? ?? false,
        recommendationText: j['recommendation_text'] as String? ?? '',
      );
}

class TreasurySummaryModel {
  final String segregatedCci;
  final int balanceCents;
  final String kycStatus;
  final List<Map<String, dynamic>> payouts;
  final List<Map<String, dynamic>> auditEvents;

  const TreasurySummaryModel({
    required this.segregatedCci,
    required this.balanceCents,
    required this.kycStatus,
    required this.payouts,
    required this.auditEvents,
  });

  factory TreasurySummaryModel.fromJson(Map<String, dynamic> j) =>
      TreasurySummaryModel(
        segregatedCci: j['segregated_cci'] as String? ?? '',
        balanceCents: (j['balance_cents'] as num?)?.toInt() ?? 0,
        kycStatus: j['kyc_status'] as String? ?? '',
        payouts: ((j['payouts'] as List?) ?? [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList(),
        auditEvents: ((j['audit_events'] as List?) ?? [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList(),
      );
}

class OfflineQueuedSale {
  final String idempotencyKey;
  final String method;
  final int amountCents;
  final String? customerId;
  final List<Map<String, dynamic>> items;
  final DateTime queuedAt;

  const OfflineQueuedSale({
    required this.idempotencyKey,
    required this.method,
    required this.amountCents,
    this.customerId,
    required this.items,
    required this.queuedAt,
  });

  Map<String, dynamic> toSyncJson() => {
        'idempotency_key': idempotencyKey,
        'method': method,
        'amount_cents': amountCents,
        if (customerId != null && customerId!.isNotEmpty)
          'customer_id': customerId,
        if (items.isNotEmpty) 'items': items,
        'offline_queued': true,
      };

  Map<String, dynamic> toStorageJson() => {
        ...toSyncJson(),
        'queued_at': queuedAt.toIso8601String(),
      };

  factory OfflineQueuedSale.fromJson(Map<String, dynamic> j) =>
      OfflineQueuedSale(
        idempotencyKey: j['idempotency_key'] as String,
        method: j['method'] as String,
        amountCents: (j['amount_cents'] as num).toInt(),
        customerId: j['customer_id'] as String?,
        items: ((j['items'] as List?) ?? [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList(),
        queuedAt: DateTime.tryParse(j['queued_at'] as String? ?? '') ??
            DateTime.now(),
      );

  static String encodeList(List<OfflineQueuedSale> list) =>
      jsonEncode(list.map((e) => e.toStorageJson()).toList());

  static List<OfflineQueuedSale> decodeList(String raw) {
    if (raw.isEmpty) return [];
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => OfflineQueuedSale.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
