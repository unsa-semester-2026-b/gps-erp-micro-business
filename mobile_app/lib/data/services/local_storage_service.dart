import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models.dart';

class LocalStorageService {
  static const _outboxKey = 'microerp_offline_outbox';
  static const _productsCacheKey = 'microerp_products_cache';
  static const _customersCacheKey = 'microerp_customers_cache';

  Future<List<OfflineQueuedSale>> loadOutbox() async {
    final prefs = await SharedPreferences.getInstance();
    return OfflineQueuedSale.decodeList(prefs.getString(_outboxKey) ?? '');
  }

  Future<void> saveOutbox(List<OfflineQueuedSale> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_outboxKey, OfflineQueuedSale.encodeList(items));
  }

  Future<void> cacheProducts(List<ProductItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _productsCacheKey,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  Future<List<ProductItem>> loadCachedProducts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_productsCacheKey) ?? '';
    if (raw.isEmpty) return [];
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => ProductItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> cacheCustomers(List<CustomerItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _customersCacheKey,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  Future<List<CustomerItem>> loadCachedCustomers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_customersCacheKey) ?? '';
    if (raw.isEmpty) return [];
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => CustomerItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
