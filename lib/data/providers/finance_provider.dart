// Lokasi: flutter_app/lib/data/providers/finance_provider.dart
import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../../core/network/api_service.dart';

class FinanceProvider extends ChangeNotifier {
  final _api = ApiService();

  List<TransactionModel> _transactions = [];
  Map<String, dynamic> _summary = {};
  bool _loading = false;
  String? _error;
  int _currentPage = 1;
  int _totalPages = 1;
  String? _type;

  List<TransactionModel> get transactions => _transactions;
  Map<String, dynamic> get summary => _summary;
  bool get loading => _loading;
  String? get error => _error;
  bool get hasMore => _currentPage <= _totalPages;

  double get totalIncome => _summary['total_income'] != null
      ? double.tryParse(_summary['total_income'].toString()) ?? 0
      : 0;
  double get totalExpense => _summary['total_expense'] != null
      ? double.tryParse(_summary['total_expense'].toString()) ?? 0
      : 0;
  double get netProfit => totalIncome - totalExpense;

  void setFilter({String? type}) {
    _type = type;
    _currentPage = 1;
    _transactions = [];
    fetchTransactions();
  }

  Future<void> fetchAll() async {
    await Future.wait([fetchTransactions(), fetchSummary()]);
  }

  Future<void> fetchTransactions({bool loadMore = false}) async {
    if (loadMore && !hasMore) return;
    if (!loadMore) {
      _currentPage = 1;
      _transactions = [];
    }
    _loading = true;
    notifyListeners();
    try {
      final res = await _api.getTransactions(page: _currentPage, type: _type);
      final raw = res.data['data'];
      final list = raw is List ? raw : (raw['data'] as List? ?? []);
      final items = list.map((e) => TransactionModel.fromJson(e)).toList();
      _transactions = loadMore ? [..._transactions, ...items] : items;
      _currentPage = (raw is Map ? (raw['current_page'] ?? 1) : 1) + 1;
      _totalPages = raw is Map ? (raw['last_page'] ?? 1) : 1;
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> fetchSummary() async {
    try {
      final res = await _api.getFinanceSummary();
      _summary = res.data['data'] ?? res.data;
    } catch (_) {}
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
