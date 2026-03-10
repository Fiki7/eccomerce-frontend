// Lokasi: flutter_app/lib/data/models/shipment_model.dart

class ShipmentModel {
  final int id;
  final int orderId;
  final String? trackingNumber;
  final String? courier;
  final String? service;
  final double? weight;
  final double shippingCost;
  final String status;
  final String? pickedUpAt;
  final String? deliveredAt;
  final String? estimatedDate;
  final List<dynamic>? trackingHistory;
  final String createdAt;

  const ShipmentModel({
    required this.id,
    required this.orderId,
    this.trackingNumber,
    this.courier,
    this.service,
    this.weight,
    required this.shippingCost,
    required this.status,
    this.pickedUpAt,
    this.deliveredAt,
    this.estimatedDate,
    this.trackingHistory,
    required this.createdAt,
  });

  factory ShipmentModel.fromJson(Map<String, dynamic> j) => ShipmentModel(
        id: j['id'],
        orderId: j['order_id'],
        trackingNumber: j['tracking_number'],
        courier: j['courier'],
        service: j['service'],
        weight: j['weight'] != null
            ? double.tryParse(j['weight'].toString())
            : null,
        shippingCost: double.tryParse(j['shipping_cost'].toString()) ?? 0,
        status: j['status'] ?? 'pending',
        pickedUpAt: j['picked_up_at'],
        deliveredAt: j['delivered_at'],
        estimatedDate: j['estimated_date'],
        trackingHistory: j['tracking_history'] as List?,
        createdAt: j['created_at'] ?? '',
      );

  String get statusLabel =>
      const {
        'pending': 'Menunggu',
        'label_created': 'Label Dibuat',
        'picked_up': 'Dijemput',
        'in_transit': 'Dalam Perjalanan',
        'out_for_delivery': 'Diantar',
        'delivered': 'Terkirim',
        'failed': 'Gagal',
        'returned': 'Dikembalikan',
      }[status] ??
      status;
}
