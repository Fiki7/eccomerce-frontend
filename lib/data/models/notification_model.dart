// lib/data/models/notification_model.dart
class NotificationModel {
  final int id;
  final String type;
  final String title;
  final String body;
  final bool isRead;
  final DateTime createdAt;
  final Map<String, dynamic> data;

  const NotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.isRead,
    required this.createdAt,
    this.data = const {},
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] ?? 0,
      type: json['type'] ?? 'general',
      title: json['title'] ?? '',
      body: json['body'] ?? json['message'] ?? '',
      isRead: json['read_at'] != null || json['is_read'] == true,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at']) ?? DateTime.now()
          : DateTime.now(),
      data: Map<String, dynamic>.from(json['data'] ?? {}),
    );
  }

  // Buat dari Firebase RemoteMessage data
  factory NotificationModel.fromFirebase({
    required String title,
    required String body,
    required Map<String, dynamic> data,
  }) {
    return NotificationModel(
      id: DateTime.now().millisecondsSinceEpoch,
      type: data['type'] ?? 'push',
      title: title,
      body: body,
      isRead: false,
      createdAt: DateTime.now(),
      data: data,
    );
  }

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      type: type,
      title: title,
      body: body,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
      data: data,
    );
  }

  // Icon berdasarkan type
  String get icon {
    switch (type) {
      case 'new_order':
        return '🛒';
      case 'payment_confirmed':
        return '💳';
      case 'low_stock':
        return '⚠️';
      case 'new_review':
        return '⭐';
      case 'new_customer':
        return '👤';
      case 'shipping_update':
        return '🚚';
      case 'system_alert':
        return '🔧';
      default:
        return '🔔';
    }
  }

  // Warna berdasarkan type
  static const Map<String, int> typeColors = {
    'new_order': 0xFF3D5AFE,
    'payment_confirmed': 0xFF00C853,
    'low_stock': 0xFFFF6D00,
    'new_review': 0xFFFFD600,
    'new_customer': 0xFF00BCD4,
    'shipping_update': 0xFF7C4DFF,
    'system_alert': 0xFFF44336,
  };

  int get color => typeColors[type] ?? 0xFF697386;
}
