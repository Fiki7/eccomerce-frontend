// lib/data/providers/order_provider.dart
import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../../core/network/api_service.dart';

enum LoadState { idle, loading, loaded, error }

class OrderProvider extends ChangeNotifier {
  final _api = ApiService();

  LoadState _state = LoadState.idle;
  List<OrderModel> _orders = [];
  OrderModel? _selected;
  String? _error;
  int _currentPage = 1;
  int _totalPages = 1;
  Map<String, dynamic> _summary = {};

  // Filter state
  String? _statusFilter;
  String? _paymentFilter;
  String? _searchQuery;

  LoadState get state => _state;
  List<OrderModel> get orders => _orders;
  OrderModel? get selected => _selected;
  String? get error => _error;
  bool get hasMore => _currentPage < _totalPages;
  Map<String, dynamic> get summary => _summary;
  String? get statusFilter => _statusFilter;

  void setFilter({String? status, String? payment, String? search}) {
    _statusFilter = status;
    _paymentFilter = payment;
    _searchQuery = search;
    _currentPage = 1;
    _orders = [];
    fetchOrders();
  }

  Future<void> fetchOrders({bool loadMore = false}) async {
    if (loadMore && !hasMore) return;
    if (!loadMore) {
      _currentPage = 1;
      _orders = [];
    }
    _state = LoadState.loading;
    notifyListeners();
    try {
      final res = await _api.getOrders(
        page: _currentPage,
        status: _statusFilter,
        startDate: null,
        endDate: null,
      );
      final body = res.data;
      final data = body['data'];
      final newItems =
          (data['data'] as List).map((e) => OrderModel.fromJson(e)).toList();
      _orders = loadMore ? [..._orders, ...newItems] : newItems;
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

  Future<void> fetchOrder(int id) async {
    _state = LoadState.loading;
    notifyListeners();
    try {
      final res = await _api.getOrderById(id);
      _selected = OrderModel.fromJson(res.data['data']);
      _state = LoadState.loaded;
    } catch (e) {
      _error = e.toString();
      _state = LoadState.error;
    }
    notifyListeners();
  }

  Future<bool> updateStatus(int id, String status,
      {String? notes, String? tracking, String? courier}) async {
    try {
      await _api.patch('/orders/$id/status', data: {
        'status': status,
        if (notes != null) 'notes': notes,
        if (tracking != null) 'tracking_number': tracking,
        if (courier != null) 'courier': courier,
      });

      // Refresh local list
      await fetchOrders();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> createOrder(Map<String, dynamic> data) async {
    try {
      await _api.createOrder(data);
      await fetchOrders();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  void clearSelected() {
    _selected = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
