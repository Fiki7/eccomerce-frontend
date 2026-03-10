// Lokasi: flutter_app/lib/data/providers/product_provider.dart
import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../../core/network/api_service.dart';

class ProductProvider extends ChangeNotifier {
  final _api = ApiService();

  bool _loading = false;
  List<ProductModel> _products = [];
  ProductModel? _selected;
  String? _error;
  int _currentPage = 1;
  int _totalPages = 1;

  String? _search;
  String? _status;
  int? _categoryId;

  bool get loading => _loading;
  List<ProductModel> get products => _products;
  ProductModel? get selected => _selected;
  String? get error => _error;
  bool get hasMore => _currentPage <= _totalPages;
  bool get isEmpty => !_loading && _products.isEmpty && _error == null;

  void setFilter({String? search, String? status, int? categoryId}) {
    _search = search;
    _status = status;
    _categoryId = categoryId;
    _currentPage = 1;
    _products = [];
    fetchProducts();
  }

  Future<void> fetchProducts(
      {bool loadMore = false,
      String? search,
      String? status,
      int? categoryId}) async {
    // Kalau ada filter baru dari parameter, update dulu
    if (search != null) _search = search;
    if (status != null) _status = status;
    if (categoryId != null) _categoryId = categoryId;
    if (loadMore && !hasMore) return;
    if (!loadMore) {
      _currentPage = 1;
      _products = [];
    }
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await _api.getProducts(
        page: _currentPage,
        search: _search,
        status: _status,
        categoryId: _categoryId,
      );

      // Handle berbagai format response
      final resData = res.data;
      dynamic raw;

      if (resData is Map && resData['data'] != null) {
        raw = resData['data'];
      } else {
        raw = resData;
      }

      List<dynamic> list;
      int currPage = 1;
      int lastPage = 1;

      if (raw is Map) {
        // Format: { data: [...], current_page: X, last_page: Y }
        list = (raw['data'] as List?) ?? [];
        currPage = raw['current_page'] ?? 1;
        lastPage = raw['last_page'] ?? 1;
      } else if (raw is List) {
        list = raw;
      } else {
        list = [];
      }

      final items = list
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList();
      _products = loadMore ? [..._products, ...items] : items;
      _currentPage = currPage + 1;
      _totalPages = lastPage;
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> fetchProduct(int id) async {
    _loading = true;
    notifyListeners();
    try {
      final res = await _api.getProductById(id);
      final data = res.data;
      final raw = data is Map && data['data'] != null ? data['data'] : data;
      _selected = ProductModel.fromJson(raw as Map<String, dynamic>);
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<bool> deleteProduct(int id) async {
    try {
      await _api.deleteProduct(id);
      _products.removeWhere((p) => p.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateStock(int id, int qty, String type, String? notes) async {
    try {
      await _api.updateStock(id, {
        'quantity': qty,
        'type': type,
        if (notes != null) 'notes': notes,
      });
      await fetchProducts();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
