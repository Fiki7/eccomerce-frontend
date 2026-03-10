// lib/data/providers/notification_provider.dart
// ════════════════════════════════════════════════════════════════════════════
// NOTIFICATION PROVIDER — State management untuk notifikasi
// ════════════════════════════════════════════════════════════════════════════
import 'package:flutter/foundation.dart';
import '../models/notification_model.dart';
import '../../core/network/api_service.dart';

class NotificationProvider extends ChangeNotifier {
  List<NotificationModel> _notifications = [];
  int _unreadCount = 0;
  bool _loading = false;
  String? _error;
  int _page = 1;
  bool _hasMore = true;

  List<NotificationModel> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get loading => _loading;
  String? get error => _error;
  bool get hasMore => _hasMore;

  // ── FETCH NOTIFICATIONS ───────────────────────────────────────────────────
  Future<void> fetchNotifications({bool refresh = false}) async {
    if (_loading) return;
    if (refresh) {
      _page = 1;
      _hasMore = true;
      _notifications = [];
    }
    if (!_hasMore) return;

    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await ApiService.instance.get(
        '/notifications',
        queryParameters: {'page': _page, 'per_page': 20},
      );

      final data = res.data['data'] as List? ?? [];
      final items = data.map((e) => NotificationModel.fromJson(e)).toList();

      if (refresh) {
        _notifications = items;
      } else {
        _notifications.addAll(items);
      }

      _unreadCount = res.data['unread_count'] ?? 0;
      _hasMore = items.length == 20;
      _page++;
    } catch (e) {
      _error = e.toString();
      // Gunakan data dummy jika API belum connect
      if (_notifications.isEmpty) _notifications = _dummyNotifications();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ── MARK AS READ ──────────────────────────────────────────────────────────
  Future<void> markAsRead(int id) async {
    try {
      await ApiService.instance.patch('/notifications/$id/read');
      final idx = _notifications.indexWhere((n) => n.id == id);
      if (idx != -1 && !_notifications[idx].isRead) {
        _notifications[idx] = _notifications[idx].copyWith(isRead: true);
        _unreadCount = (_unreadCount - 1).clamp(0, 999);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('⚠️ markAsRead error: $e');
    }
  }

  // ── MARK ALL AS READ ──────────────────────────────────────────────────────
  Future<void> markAllAsRead() async {
    try {
      await ApiService.instance.post('/notifications/mark-all-read');
      _notifications =
          _notifications.map((n) => n.copyWith(isRead: true)).toList();
      _unreadCount = 0;
      notifyListeners();
    } catch (e) {
      debugPrint('⚠️ markAllAsRead error: $e');
    }
  }

  // ── DELETE NOTIFICATION ───────────────────────────────────────────────────
  Future<void> deleteNotification(int id) async {
    try {
      await ApiService.instance.delete('/notifications/$id');
      final removed = _notifications.firstWhere(
        (n) => n.id == id,
        orElse: () => _notifications.first,
      );
      if (!removed.isRead) _unreadCount = (_unreadCount - 1).clamp(0, 999);
      _notifications.removeWhere((n) => n.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('⚠️ deleteNotification error: $e');
    }
  }

  // ── ADD NOTIF BARU (dari Firebase push) ──────────────────────────────────
  void addNotification(NotificationModel notif) {
    _notifications.insert(0, notif);
    if (!notif.isRead) {
      _unreadCount++;
    }
    notifyListeners();
  }

  // ── REFRESH UNREAD COUNT ──────────────────────────────────────────────────
  Future<void> refreshUnreadCount() async {
    try {
      final res = await ApiService.instance
          .get('/notifications/unread-count', queryParameters: {});
      _unreadCount = res.data['count'] ?? 0;
      notifyListeners();
    } catch (_) {}
  }

  // ── DUMMY DATA (fallback) ─────────────────────────────────────────────────
  List<NotificationModel> _dummyNotifications() => [
        NotificationModel(
          id: 1,
          type: 'new_order',
          title: 'Order Baru Masuk',
          body: 'Order #ORD-2026-025 dari Budi Santoso senilai Rp 350.000',
          isRead: false,
          createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
          data: {'type': 'new_order', 'id': '25'},
        ),
        NotificationModel(
          id: 2,
          type: 'payment_confirmed',
          title: 'Pembayaran Dikonfirmasi',
          body: 'Pembayaran order #ORD-2026-024 sudah dikonfirmasi',
          isRead: false,
          createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
          data: {'type': 'payment_confirmed', 'id': '24'},
        ),
        NotificationModel(
          id: 3,
          type: 'low_stock',
          title: 'Stok Hampir Habis',
          body: 'Produk "Kemeja Batik Pria" tersisa 3 unit',
          isRead: true,
          createdAt: DateTime.now().subtract(const Duration(hours: 2)),
          data: {'type': 'low_stock', 'id': '12'},
        ),
        NotificationModel(
          id: 4,
          type: 'new_review',
          title: 'Review Baru',
          body: 'Dewi Kusuma memberikan bintang 5 untuk Celana Chino',
          isRead: true,
          createdAt: DateTime.now().subtract(const Duration(hours: 5)),
          data: {'type': 'new_review', 'id': '8'},
        ),
        NotificationModel(
          id: 5,
          type: 'shipping_update',
          title: 'Update Pengiriman',
          body: 'Paket #JNE123456789 sudah sampai di kota tujuan',
          isRead: true,
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
          data: {'type': 'shipping_update', 'id': '20'},
        ),
      ];
}
