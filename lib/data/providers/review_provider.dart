// Lokasi: flutter_app/lib/data/providers/review_provider.dart
import 'package:flutter/material.dart';
import '../models/review_model.dart';
import '../../core/network/api_service.dart';

class ReviewProvider extends ChangeNotifier {
  final _api = ApiService();

  List<ReviewModel> _reviews = [];
  bool _loading = false;
  String? _error;
  int _currentPage = 1;
  int _totalPages = 1;
  String? _status;
  int? _rating;

  List<ReviewModel> get reviews => _reviews;
  bool get loading => _loading;
  String? get error => _error;
  bool get hasMore => _currentPage <= _totalPages;

  void setFilter({String? status, int? rating}) {
    _status = status;
    _rating = rating;
    _currentPage = 1;
    _reviews = [];
    fetchReviews();
  }

  Future<void> fetchReviews({bool loadMore = false}) async {
    if (loadMore && !hasMore) return;
    if (!loadMore) {
      _currentPage = 1;
      _reviews = [];
    }
    _loading = true;
    notifyListeners();
    try {
      final res = await _api.getReviews(
          page: _currentPage, status: _status, rating: _rating);
      final raw = res.data['data'];
      final list = raw is List ? raw : (raw['data'] as List? ?? []);
      final items = list.map((e) => ReviewModel.fromJson(e)).toList();
      _reviews = loadMore ? [..._reviews, ...items] : items;
      _currentPage = (raw is Map ? (raw['current_page'] ?? 1) : 1) + 1;
      _totalPages = raw is Map ? (raw['last_page'] ?? 1) : 1;
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> updateReview(int id, Map<String, dynamic> data) async {
    await _api.updateReview(id, data);
    await fetchReviews();
  }

  Future<void> deleteReview(int id) async {
    await _api.deleteReview(id);
    _reviews.removeWhere((r) => r.id == id);
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
