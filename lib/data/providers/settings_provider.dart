// Lokasi: flutter_app/lib/data/providers/settings_provider.dart
import 'package:flutter/material.dart';
import '../../core/network/api_service.dart';

class SettingsProvider extends ChangeNotifier {
  final _api = ApiService();

  Map<String, dynamic> _settings = {};
  bool _loading = false;
  bool _saving = false;
  String? _error;
  String? _successMessage;

  Map<String, dynamic> get settings => _settings;
  bool get loading => _loading;
  bool get saving => _saving;
  String? get error => _error;
  String? get successMessage => _successMessage;

  String get appName => _settings['app_name'] ?? 'AdminPanel Pro';
  String get appEmail => _settings['app_email'] ?? '';
  String get appPhone => _settings['app_phone'] ?? '';
  String get currency => _settings['currency'] ?? 'IDR';
  String get timezone => _settings['timezone'] ?? 'Asia/Jakarta';
  bool get maintenance =>
      _settings['maintenance'] == true || _settings['maintenance'] == 1;

  Future<void> fetchSettings() async {
    _loading = true;
    notifyListeners();
    try {
      final res = await _api.getSettings();
      _settings = res.data['data'] ?? res.data;
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<bool> saveSettings(Map<String, dynamic> data) async {
    _saving = true;
    _error = null;
    _successMessage = null;
    notifyListeners();
    try {
      await _api.updateSettings(data);
      _settings = {..._settings, ...data};
      _successMessage = 'Pengaturan berhasil disimpan';
      _saving = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _saving = false;
      notifyListeners();
      return false;
    }
  }

  void clearMessages() {
    _error = null;
    _successMessage = null;
    notifyListeners();
  }
}
