// lib/data/providers/discount_provider.dart
import 'package:flutter/material.dart';
import '../models/discount_model.dart';
import '../../core/network/api_service.dart';

enum LoadState { idle, loading, loaded, error }

class DiscountProvider extends ChangeNotifier {
  final _api = ApiService();

  LoadState _state = LoadState.idle;
  List<DiscountModel> _discounts = [];
  String? _error;
  int _currentPage = 1;
  int _totalPages = 1;
  Map<String, dynamic> _summary = {};

  String? _statusFilter;
  bool? _flashSaleOnly;

  LoadState get state => _state;
  List<DiscountModel> get discounts => _discounts;
  String? get error => _error;
  Map<String, dynamic> get summary => _summary;
  bool get hasMore => _currentPage < _totalPages;

  void setFilter({String? status, bool? flashSaleOnly}) {
    _statusFilter = status;
    _flashSaleOnly = flashSaleOnly;
    _currentPage = 1;
    _discounts = [];
    fetchDiscounts();
  }

  Future<void> fetchDiscounts({bool loadMore = false}) async {
    if (loadMore && !hasMore) return;
    if (!loadMore) {
      _currentPage = 1;
      _discounts = [];
    }
    _state = LoadState.loading;
    notifyListeners();
    try {
      final res = await _api.getDiscounts(
          page: _currentPage,
          status: _statusFilter,
          isFlashSale: _flashSaleOnly);
      final body = res.data;
      final data = body['data'];
      final items =
          (data['data'] as List).map((e) => DiscountModel.fromJson(e)).toList();
      _discounts = loadMore ? [..._discounts, ...items] : items;
      _currentPage = data['current_page'] + 1;
      _totalPages = data['last_page'];
      _summary = body['summary'] ?? {};
      _state = LoadState.loaded;
    } catch (e) {
      _error = e.toString();
      _state = LoadState.error;
    }
    notifyListeners();
  }

  Future<bool> createDiscount(Map<String, dynamic> data) async {
    try {
      await _api.createDiscount(data);
      await fetchDiscounts();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateDiscount(int id, Map<String, dynamic> data) async {
    try {
      await _api.updateDiscount(id, data);
      await fetchDiscounts();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteDiscount(int id) async {
    try {
      await _api.deleteDiscount(id);
      _discounts.removeWhere((d) => d.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<Map<String, dynamic>?> validateVoucher(
      String code, double amount) async {
    try {
      final res = await _api.validateVoucher(code: code, orderAmount: amount);
      return res.data;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
