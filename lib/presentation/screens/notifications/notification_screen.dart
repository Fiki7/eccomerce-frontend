// Lokasi: flutter_app/lib/presentation/screens/notifications/notification_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/network/api_service.dart';

// ════════════════════════════════════════════════════════════════════════════
// MODEL
// ════════════════════════════════════════════════════════════════════════════
enum _NType { order, payment, stock, promo, system, review }

class _Notif {
  final int id;
  final _NType type;
  final String title, body, time, route;
  final bool isRead;
  final Map<String, dynamic>? meta;
  const _Notif({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.time,
    required this.route,
    this.isRead = false,
    this.meta,
  });
}

final _notifs = [
  const _Notif(
      id: 1,
      type: _NType.order,
      title: 'Order baru masuk! 🛒',
      body: 'Budi Santoso membuat order #ORD-2026-020 senilai Rp 2.450.000',
      time: '2 menit lalu',
      route: '/orders',
      isRead: false),
  const _Notif(
      id: 2,
      type: _NType.payment,
      title: 'Pembayaran berhasil ✅',
      body: 'Order #ORD-2026-019 telah dibayar via Transfer BCA oleh Siti R.',
      time: '15 menit lalu',
      route: '/finance',
      isRead: false),
  const _Notif(
      id: 3,
      type: _NType.stock,
      title: '⚠️ Stok Rendah — Nike Air Max',
      body: 'Stok Nike Air Max 270 tersisa 3 unit. Segera lakukan restock.',
      time: '1 jam lalu',
      route: '/inventory',
      isRead: false),
  const _Notif(
      id: 4,
      type: _NType.stock,
      title: '🔴 Stok Habis — Sony WH-1000XM5',
      body: 'Sony WH-1000XM5 sudah habis. Customer mungkin kecewa.',
      time: '2 jam lalu',
      route: '/inventory',
      isRead: false),
  const _Notif(
      id: 5,
      type: _NType.order,
      title: 'Order dibatalkan',
      body: 'Order #ORD-2026-018 dibatalkan oleh Ahmad Fauzi.',
      time: '3 jam lalu',
      route: '/orders',
      isRead: true),
  const _Notif(
      id: 6,
      type: _NType.review,
      title: '⭐ Review baru — iPhone 15 Pro Max',
      body:
          'Ahmad F. memberikan rating 5⭐: "Produk original, pengiriman cepat!"',
      time: '5 jam lalu',
      route: '/products',
      isRead: true),
  const _Notif(
      id: 7,
      type: _NType.promo,
      title: 'Flash Sale hampir habis! ⚡',
      body:
          'Voucher FLASH50 tersisa 2 kuota dari 100. Flash sale berakhir malam ini.',
      time: '6 jam lalu',
      route: '/discounts',
      isRead: true),
  const _Notif(
      id: 8,
      type: _NType.payment,
      title: 'Pembayaran kadaluarsa',
      body: 'Order #ORD-2026-015 belum dibayar dan sudah kadaluarsa.',
      time: 'Kemarin',
      route: '/orders',
      isRead: true),
  const _Notif(
      id: 9,
      type: _NType.system,
      title: 'Backup database selesai',
      body: 'Backup otomatis berhasil disimpan. Ukuran: 245 MB.',
      time: 'Kemarin',
      route: '/backup',
      isRead: true),
  const _Notif(
      id: 10,
      type: _NType.order,
      title: '5 order menunggu diproses',
      body: 'Ada 5 order dengan status pending yang perlu diproses hari ini.',
      time: '2 hari lalu',
      route: '/orders',
      isRead: true),
];

// ════════════════════════════════════════════════════════════════════════════
// SCREEN
// ════════════════════════════════════════════════════════════════════════════
class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});
  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  bool _loadingApi = true;
  List<Map<String, dynamic>> _apiNotifs = [];
  String _filter = 'Semua';
  late List<_Notif> _list;

  @override
  void initState() {
    super.initState();
    _list = List.from(_notifs);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadNotifications());
  }

  Future<void> _loadNotifications() async {
    setState(() => _loadingApi = true);
    try {
      final resp = await ApiService().getNotifications();
      final body = resp.data;
      final list =
          body['data'] is List ? body['data'] : (body['data']?['data'] ?? []);
      setState(() => _apiNotifs = List<Map<String, dynamic>>.from(list));
    } catch (_) {
      // fallback ke local mock
    } finally {
      setState(() => _loadingApi = false);
    }
  }

  int get _unreadCount => _list.where((n) => !n.isRead).length;

  List<_Notif> get _filtered => _list.where((n) {
        if (_filter == 'Belum Dibaca') return !n.isRead;
        if (_filter == 'Order') return n.type == _NType.order;
        if (_filter == 'Pembayaran') return n.type == _NType.payment;
        if (_filter == 'Stok') return n.type == _NType.stock;
        if (_filter == 'Promo') return n.type == _NType.promo;
        return true;
      }).toList();

  Future<void> _markAllRead() async {
    // Update local list dulu (optimistic)
    setState(() => _list = _list
        .map((n) => _Notif(
              id: n.id,
              type: n.type,
              title: n.title,
              body: n.body,
              time: n.time,
              route: n.route,
              isRead: true,
              meta: n.meta,
            ))
        .toList());
    // Sync ke API
    try {
      await ApiService().markAllNotificationsRead();
    } catch (_) {}
  }

  void _markRead(int id) => setState(() {
        final i = _list.indexWhere((n) => n.id == id);
        if (i >= 0) {
          final n = _list[i];
          _list[i] = _Notif(
              id: n.id,
              type: n.type,
              title: n.title,
              body: n.body,
              time: n.time,
              route: n.route,
              isRead: true,
              meta: n.meta);
        }
      });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(),
        _buildFilterBar(),
        Expanded(
          child: _filtered.isEmpty
              ? _buildEmpty()
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  itemCount: _filtered.length,
                  itemBuilder: (_, i) => _buildNotifCard(_filtered[i]),
                ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('Notifikasi',
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary)),
                    if (_unreadCount > 0) ...[
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                            color: AppTheme.errorColor,
                            borderRadius: BorderRadius.circular(20)),
                        child: Text('$_unreadCount baru',
                            style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Colors.white)),
                      ),
                    ],
                  ],
                ),
                Text('${_list.length} total notifikasi',
                    style: const TextStyle(
                        fontSize: 13, color: AppTheme.textSecondary)),
              ],
            ),
          ),
          if (_unreadCount > 0)
            TextButton.icon(
              onPressed: _markAllRead,
              icon: const Icon(Icons.done_all_rounded, size: 16),
              label: const Text('Tandai semua dibaca'),
              style: TextButton.styleFrom(
                  foregroundColor: AppTheme.secondaryColor),
            ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.settings_rounded, size: 16),
            label: const Text('Pengaturan'),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            'Semua',
            'Belum Dibaca',
            'Order',
            'Pembayaran',
            'Stok',
            'Promo'
          ].map((f) {
            final isActive = _filter == f;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => setState(() => _filter = f),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: isActive ? AppTheme.secondaryColor : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: isActive
                            ? AppTheme.secondaryColor
                            : AppTheme.borderLight),
                  ),
                  child: Row(
                    children: [
                      Text(f,
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isActive
                                  ? Colors.white
                                  : AppTheme.textSecondary)),
                      if (f == 'Belum Dibaca' && _unreadCount > 0) ...[
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(
                            color: isActive
                                ? Colors.white.withOpacity(0.3)
                                : AppTheme.errorColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text('$_unreadCount',
                              style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color:
                                      isActive ? Colors.white : Colors.white)),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildNotifCard(_Notif n) {
    final typeData = _typeData(n.type);
    final color = typeData['color'] as Color;
    final icon = typeData['icon'] as IconData;

    return GestureDetector(
      onTap: () => _markRead(n.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: n.isRead
              ? Colors.white
              : AppTheme.secondaryColor.withOpacity(0.03),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: n.isRead
                ? AppTheme.borderLight
                : AppTheme.secondaryColor.withOpacity(0.2),
            width: n.isRead ? 1 : 1.5,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(n.title,
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: n.isRead
                                    ? FontWeight.w600
                                    : FontWeight.w800,
                                color: AppTheme.textPrimary)),
                      ),
                      Text(n.time,
                          style: const TextStyle(
                              fontSize: 11, color: AppTheme.textMuted)),
                      if (!n.isRead) ...[
                        const SizedBox(width: 8),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                              color: AppTheme.secondaryColor,
                              shape: BoxShape.circle),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(n.body,
                      style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                          height: 1.4)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(_typeLabel(n.type),
                            style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: color)),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () {},
                        child: Text('Lihat Detail →',
                            style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.secondaryColor,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.notifications_none_rounded,
              size: 64, color: AppTheme.textMuted),
          const SizedBox(height: 16),
          const Text('Tidak ada notifikasi',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('Filter: $_filter',
              style: const TextStyle(fontSize: 13, color: AppTheme.textMuted)),
        ],
      ),
    );
  }

  Map<String, dynamic> _typeData(_NType type) {
    return switch (type) {
      _NType.order => {
          'color': AppTheme.secondaryColor,
          'icon': Icons.shopping_bag_rounded
        },
      _NType.payment => {
          'color': AppTheme.successColor,
          'icon': Icons.payment_rounded
        },
      _NType.stock => {
          'color': AppTheme.warningColor,
          'icon': Icons.inventory_2_rounded
        },
      _NType.promo => {
          'color': const Color(0xFFE91E63),
          'icon': Icons.local_offer_rounded
        },
      _NType.system => {
          'color': AppTheme.textSecondary,
          'icon': Icons.settings_rounded
        },
      _NType.review => {
          'color': const Color(0xFFFFAB00),
          'icon': Icons.star_rounded
        },
    };
  }

  String _typeLabel(_NType type) {
    return switch (type) {
      _NType.order => 'Order',
      _NType.payment => 'Pembayaran',
      _NType.stock => 'Stok',
      _NType.promo => 'Promo',
      _NType.system => 'Sistem',
      _NType.review => 'Review',
    };
  }
}
