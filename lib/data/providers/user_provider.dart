// // Lokasi: flutter_app/lib/data/providers/user_provider.dart
// import 'package:flutter/material.dart';
// import '../models/user_model.dart';
// import '../../core/network/api_service.dart';

// enum UserLoadState { idle, loading, loaded, error }

// class UserProvider extends ChangeNotifier {
//   final _api = ApiService();

//   UserLoadState _state = UserLoadState.idle;
//   List<UserModel> _users = [];
//   UserModel? _selected;
//   String? _error;
//   int _currentPage = 1;
//   int _totalPages = 1;
//   String? _search;
//   String? _role;

//   UserLoadState get state => _state;
//   List<UserModel> get users => _users;
//   UserModel? get selected => _selected;
//   String? get error => _error;
//   bool get hasMore => _currentPage <= _totalPages;

//   void setFilter({String? search, String? role}) {
//     _search = search;
//     _role = role;
//     _currentPage = 1;
//     _users = [];
//     fetchUsers();
//   }

//   Future<void> fetchUsers({bool loadMore = false}) async {
//     if (loadMore && !hasMore) return;
//     if (!loadMore) {
//       _currentPage = 1;
//       _users = [];
//     }
//     _state = UserLoadState.loading;
//     notifyListeners();
//     try {
//       final res =
//           await _api.getUsers(page: _currentPage, search: _search, role: _role);
//       final body = res.data;
//       final raw = body['data'];
//       final list = raw is List ? raw : (raw['data'] as List? ?? []);
//       final items = list.map((e) => UserModel.fromJson(e)).toList();
//       _users = loadMore ? [..._users, ...items] : items;
//       _currentPage = (raw is Map ? (raw['current_page'] ?? 1) : 1) + 1;
//       _totalPages = raw is Map ? (raw['last_page'] ?? 1) : 1;
//       _state = UserLoadState.loaded;
//     } catch (e) {
//       _error = e.toString();
//       _state = UserLoadState.error;
//     }
//     notifyListeners();
//   }

//   Future<void> fetchUserDetail(int id) async {
//     _state = UserLoadState.loading;
//     notifyListeners();
//     try {
//       final res = await _api.getUserById(id);
//       _selected = UserModel.fromJson(res.data['data'] ?? res.data);
//       _state = UserLoadState.loaded;
//     } catch (e) {
//       _error = e.toString();
//       _state = UserLoadState.error;
//     }
//     notifyListeners();
//   }

//   Future<void> createUser(Map<String, dynamic> data) async {
//     await _api.createUser(data);
//     await fetchUsers();
//   }

//   Future<void> updateUser(int id, Map<String, dynamic> data) async {
//     await _api.updateUser(id, data);
//     await fetchUsers();
//   }

//   Future<void> deleteUser(int id) async {
//     await _api.deleteUser(id);
//     _users.removeWhere((u) => u.id == id);
//     notifyListeners();
//   }

//   void clearError() {
//     _error = null;
//     notifyListeners();
//   }
// }
// Lokasi: flutter_app/lib/data/providers/user_provider.dart
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../../core/network/api_service.dart';

enum UserLoadState { idle, loading, loaded, error }

class UserProvider extends ChangeNotifier {
  final _api = ApiService();

  UserLoadState _state = UserLoadState.idle;
  List<UserModel> _users = [];
  UserModel? _selected;
  String? _error;
  int _currentPage = 1;
  int _totalPages = 1;
  String? _search;
  String? _role;

  UserLoadState get state => _state;
  List<UserModel> get users => _users;
  UserModel? get selected => _selected;
  String? get error => _error;
  bool get hasMore => _currentPage <= _totalPages;

  void setFilter({String? search, String? role}) {
    _search = search;
    _role = role;
    _currentPage = 1;
    _users = [];
    fetchUsers();
  }

  Future<void> fetchUsers({bool loadMore = false}) async {
    if (loadMore && !hasMore) return;
    if (!loadMore) {
      _currentPage = 1;
      _users = [];
    }
    _state = UserLoadState.loading;
    notifyListeners();
    try {
      final res =
          await _api.getUsers(page: _currentPage, search: _search, role: _role);
      final body = res.data;
      final raw = body['data'];
      final list = raw is List ? raw : (raw['data'] as List? ?? []);
      final items = list.map((e) => UserModel.fromJson(e)).toList();
      _users = loadMore ? [..._users, ...items] : items;
      _currentPage = (raw is Map ? (raw['current_page'] ?? 1) : 1) + 1;
      _totalPages = raw is Map ? (raw['last_page'] ?? 1) : 1;
      _state = UserLoadState.loaded;
    } catch (e) {
      _error = e.toString();
      _state = UserLoadState.error;
    }
    notifyListeners();
  }

  Future<void> fetchUserDetail(int id) async {
    _state = UserLoadState.loading;
    notifyListeners();
    try {
      final res = await _api.getUserById(id);
      _selected = UserModel.fromJson(res.data['data'] ?? res.data);
      _state = UserLoadState.loaded;
    } catch (e) {
      _error = e.toString();
      _state = UserLoadState.error;
    }
    notifyListeners();
  }

  Future<void> createUser(Map<String, dynamic> data) async {
    await _api.createUser(data);
    await fetchUsers();
  }

  Future<void> updateUser(int id, Map<String, dynamic> data) async {
    await _api.updateUser(id, data);
    await fetchUsers();
  }

  Future<void> deleteUser(int id) async {
    await _api.deleteUser(id);
    _users.removeWhere((u) => u.id == id);
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
