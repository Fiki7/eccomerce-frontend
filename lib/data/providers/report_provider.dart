// Lokasi: flutter_app/lib/data/providers/report_provider.dart
import 'package:flutter/material.dart';
import '../../core/network/api_service.dart';

class ReportProvider extends ChangeNotifier {
  final _api = ApiService();

  Map<String, dynamic> _salesReport = {};
  Map<String, dynamic> _productReport = {};
  Map<String, dynamic> _customerReport = {};
  Map<String, dynamic> _inventoryReport = {};
  bool _loading = false;
  String? _error;

  Map<String, dynamic> get salesReport => _salesReport;
  Map<String, dynamic> get productReport => _productReport;
  Map<String, dynamic> get customerReport => _customerReport;
  Map<String, dynamic> get inventoryReport => _inventoryReport;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> fetchAll({String? startDate, String? endDate}) async {
    _loading = true;
    notifyListeners();
    final params = <String, dynamic>{
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
    };
    await Future.wait([
      _fetchSales(params),
      _fetchProducts(),
      _fetchCustomers(),
      _fetchInventory(),
    ]);
    _loading = false;
    notifyListeners();
  }

  Future<void> _fetchSales(Map<String, dynamic> params) async {
    try {
      final res = await _api.getSalesReport(params);
      _salesReport = res.data['data'] ?? res.data;
    } catch (e) {
      _error = e.toString();
    }
  }

  Future<void> _fetchProducts() async {
    try {
      final res = await _api.getProductReport();
      _productReport = res.data['data'] ?? res.data;
    } catch (_) {}
  }

  Future<void> _fetchCustomers() async {
    try {
      final res = await _api.getCustomerReport();
      _customerReport = res.data['data'] ?? res.data;
    } catch (_) {}
  }

  Future<void> _fetchInventory() async {
    try {
      final res = await _api.getInventoryReport();
      _inventoryReport = res.data['data'] ?? res.data;
    } catch (_) {}
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
