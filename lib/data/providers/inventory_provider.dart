// Lokasi: flutter_app/lib/data/providers/inventory_provider.dart
import 'package:flutter/material.dart';
import '../models/inventory_model.dart';
import '../../core/network/api_service.dart';

class InventoryProvider extends ChangeNotifier {
  final _api = ApiService();

  List<InventoryLogModel> _logs = [];
  Map<String, dynamic> _report = {};
  bool _loading = false;
  String? _error;
  int _currentPage = 1;
  int _totalPages = 1;
  String? _search;

  List<InventoryLogModel> get logs => _logs;
  Map<String, dynamic> get report => _report;
  bool get loading => _loading;
  String? get error => _error;
  bool get hasMore => _currentPage <= _totalPages;

  void setFilter({String? search}) {
    _search = search;
    _currentPage = 1;
    _logs = [];
    fetchLogs();
  }

  Future<void> fetchAll() async {
    await Future.wait([fetchLogs(), fetchReport()]);
  }

  Future<void> fetchLogs({bool loadMore = false}) async {
    if (loadMore && !hasMore) return;
    if (!loadMore) {
      _currentPage = 1;
      _logs = [];
    }
    _loading = true;
    notifyListeners();
    try {
      final res = await _api.getInventory(page: _currentPage, search: _search);
      final raw = res.data['data'];
      final list = raw is List ? raw : (raw['data'] as List? ?? []);
      final items = list.map((e) => InventoryLogModel.fromJson(e)).toList();
      _logs = loadMore ? [..._logs, ...items] : items;
      _currentPage = (raw is Map ? (raw['current_page'] ?? 1) : 1) + 1;
      _totalPages = raw is Map ? (raw['last_page'] ?? 1) : 1;
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> fetchReport() async {
    try {
      final res = await _api.getInventoryReport();
      _report = res.data['data'] ?? res.data;
    } catch (_) {}
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
