// Lokasi: flutter_app/lib/data/providers/shipping_provider.dart
import 'package:flutter/material.dart';
import '../models/shipment_model.dart';
import '../../core/network/api_service.dart';

class ShippingProvider extends ChangeNotifier {
  final _api = ApiService();

  List<ShipmentModel> _shipments = [];
  ShipmentModel? _selected;
  bool _loading = false;
  String? _error;
  int _currentPage = 1;
  int _totalPages = 1;
  String? _status;

  List<ShipmentModel> get shipments => _shipments;
  ShipmentModel? get selected => _selected;
  bool get loading => _loading;
  String? get error => _error;
  bool get hasMore => _currentPage <= _totalPages;

  void setFilter({String? status}) {
    _status = status;
    _currentPage = 1;
    _shipments = [];
    fetchShipments();
  }

  Future<void> fetchShipments({bool loadMore = false}) async {
    if (loadMore && !hasMore) return;
    if (!loadMore) {
      _currentPage = 1;
      _shipments = [];
    }
    _loading = true;
    notifyListeners();
    try {
      final res = await _api.getShipments(page: _currentPage, status: _status);
      final raw = res.data['data'];
      final list = raw is List ? raw : (raw['data'] as List? ?? []);
      final items = list.map((e) => ShipmentModel.fromJson(e)).toList();
      _shipments = loadMore ? [..._shipments, ...items] : items;
      _currentPage = (raw is Map ? (raw['current_page'] ?? 1) : 1) + 1;
      _totalPages = raw is Map ? (raw['last_page'] ?? 1) : 1;
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> updateShipment(int id, Map<String, dynamic> data) async {
    await _api.updateShipment(id, data);
    await fetchShipments();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
