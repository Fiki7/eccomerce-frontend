// lib/data/providers/auth_provider.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_model.dart';
import '../../core/network/api_service.dart';
import '../../core/constants/app_constants.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  AuthStatus _status = AuthStatus.initial;
  UserModel? _currentUser;
  String? _errorMessage;

  AuthStatus get status => _status;
  UserModel? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isSuperAdmin => _currentUser?.isSuperAdmin ?? false;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isUser => _currentUser?.role == UserRole.user;

  Future<void> checkAuthStatus() async {
    _status = AuthStatus.loading;
    notifyListeners();
    try {
      final token = await _storage.read(key: AppConstants.tokenKey);
      if (token != null) {
        final response = await _apiService.getProfile();
        _currentUser = UserModel.fromJson(response.data['data']);
        _status = AuthStatus.authenticated;
      } else {
        _status = AuthStatus.unauthenticated;
      }
    } catch (e) {
      _status = AuthStatus.unauthenticated;
      await _storage.deleteAll();
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      final response = await _apiService.login(email, password);
      final authResponse = AuthResponse.fromJson(response.data['data']);
      await _storage.write(key: AppConstants.tokenKey, value: authResponse.token);
      await _storage.write(
        key: AppConstants.userKey,
        value: jsonEncode(authResponse.user.toJson()),
      );
      _currentUser = authResponse.user;
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _parseError(e);
      _status = AuthStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(Map<String, dynamic> data) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      final response = await _apiService.register(data);
      final authResponse = AuthResponse.fromJson(response.data['data']);
      await _storage.write(key: AppConstants.tokenKey, value: authResponse.token);
      _currentUser = authResponse.user;
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _parseError(e);
      _status = AuthStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _apiService.logout();
    } catch (_) {}
    await _storage.deleteAll();
    _currentUser = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<bool> updateProfile(Map<String, dynamic> data) async {
    try {
      final response = await _apiService.updateProfile(data);
      _currentUser = UserModel.fromJson(response.data['data']);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _parseError(e);
      return false;
    }
  }

  bool hasPermission(String permission) {
    if (isSuperAdmin) return true;
    return _currentUser?.permissions?.contains(permission) ?? false;
  }

  String _parseError(dynamic e) {
    if (e.toString().contains('401')) return 'Email atau password salah';
    if (e.toString().contains('422')) return 'Data tidak valid';
    if (e.toString().contains('network')) return 'Tidak ada koneksi internet';
    return 'Terjadi kesalahan, coba lagi';
  }
}
