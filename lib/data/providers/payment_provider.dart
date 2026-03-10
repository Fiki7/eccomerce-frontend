// Lokasi: flutter_app/lib/data/providers/payment_provider.dart
import 'package:flutter/material.dart';
import '../models/payment_model.dart';
import '../../core/network/api_service.dart';

class PaymentProvider extends ChangeNotifier {
  final _api = ApiService();

  List<PaymentModel> _payments = [];
  bool _loading = false;
  String? _error;
  int _currentPage = 1;
  int _totalPages = 1;
  String? _status;

  List<PaymentModel> get payments => _payments;
  bool get loading => _loading;
  String? get error => _error;
  bool get hasMore => _currentPage <= _totalPages;

  void setFilter({String? status}) {
    _status = status;
    _currentPage = 1;
    _payments = [];
    fetchPayments();
  }

  Future<void> fetchPayments({bool loadMore = false}) async {
    if (loadMore && !hasMore) return;
    if (!loadMore) {
      _currentPage = 1;
      _payments = [];
    }
    _loading = true;
    notifyListeners();
    try {
      final res = await _api.getPayments(page: _currentPage, status: _status);
      final raw = res.data['data'];
      final list = raw is List ? raw : (raw['data'] as List? ?? []);
      final items = list.map((e) => PaymentModel.fromJson(e)).toList();
      _payments = loadMore ? [..._payments, ...items] : items;
      _currentPage = (raw is Map ? (raw['current_page'] ?? 1) : 1) + 1;
      _totalPages = raw is Map ? (raw['last_page'] ?? 1) : 1;
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
