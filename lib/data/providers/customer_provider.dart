// Lokasi: flutter_app/lib/data/providers/customer_provider.dart
import 'package:flutter/material.dart';
import '../models/customer_model.dart';
import '../../core/network/api_service.dart';

enum LoadState { idle, loading, loaded, error }

class CustomerProvider extends ChangeNotifier {
  final _api = ApiService();

  LoadState _state = LoadState.idle;
  List<CustomerModel> _customers = [];
  CustomerModel? _selected;
  Map<String, dynamic> _detail = {};
  String? _error;
  int _currentPage = 1;
  int _totalPages = 1;
  Map<String, dynamic> _stats = {};

  String? _segment;
  String? _search;

  LoadState get state => _state;
  List<CustomerModel> get customers => _customers;
  CustomerModel? get selected => _selected;
  Map<String, dynamic> get detail => _detail;
  Map<String, dynamic> get stats => _stats;
  String? get error => _error;
  bool get hasMore => _currentPage < _totalPages;

  bool? get isLoading => null;

  get selectedCustomer => null;

  get errorMessage => null;

  void setFilter({String? segment, String? search}) {
    _segment = segment;
    _search = search;
    _currentPage = 1;
    _customers = [];
    fetchCustomers();
  }

  Future<void> fetchCustomers({bool loadMore = false}) async {
    if (loadMore && !hasMore) return;
    if (!loadMore) {
      _currentPage = 1;
      _customers = [];
    }
    _state = LoadState.loading;
    notifyListeners();
    try {
      final res = await _api.getCustomers(
        page: _currentPage,
        search: _search,
      );
      final body = res.data;
      final raw = body['data'];
      // Handle both { data: [...] } dan langsung [...]
      final list = raw is List ? raw : (raw['data'] as List? ?? []);
      final items = list.map((e) => CustomerModel.fromJson(e)).toList();
      _customers = loadMore ? [..._customers, ...items] : items;
      _currentPage = (raw is Map ? (raw['current_page'] ?? 1) : 1) + 1;
      _totalPages = raw is Map ? (raw['last_page'] ?? 1) : 1;
      _stats = body['stats'] ?? {};
      _state = LoadState.loaded;
    } catch (e) {
      _error = e.toString();
      _state = LoadState.error;
    }
    notifyListeners();
  }

  Future<void> fetchCustomerDetail(int id) async {
    _state = LoadState.loading;
    notifyListeners();
    try {
      final res = await _api.getCustomerById(id);
      final body = res.data;
      _selected = CustomerModel.fromJson(body['data']);
      _detail = body;
      _state = LoadState.loaded;
    } catch (e) {
      _error = e.toString();
      _state = LoadState.error;
    }
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<void> createCustomer(Map<String, dynamic> data) async {
    await _api.createCustomer(data);
    await fetchCustomers();
  }

  Future<void> deleteCustomer(int id) async {
    await _api.deleteCustomer(id);
    _customers.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  Future<void> updateCustomer(int id, Map<String, dynamic> data) async {
    await _api.updateCustomer(id, data);
    await fetchCustomers();
  }
}
