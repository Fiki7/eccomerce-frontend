// Lokasi: flutter_app/lib/data/models/review_model.dart

class ReviewModel {
  final int id;
  final int productId;
  final int customerId;
  final int? orderId;
  final int rating;
  final String? comment;
  final List<String>? images;
  final bool isVerified;
  final String status;
  final String? adminReply;
  final String? repliedAt;
  final String createdAt;
  final String? productName;
  final String? customerName;

  const ReviewModel({
    required this.id,
    required this.productId,
    required this.customerId,
    this.orderId,
    required this.rating,
    this.comment,
    this.images,
    required this.isVerified,
    required this.status,
    this.adminReply,
    this.repliedAt,
    required this.createdAt,
    this.productName,
    this.customerName,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> j) => ReviewModel(
        id: j['id'],
        productId: j['product_id'],
        customerId: j['customer_id'],
        orderId: j['order_id'],
        rating: j['rating'] ?? 0,
        comment: j['comment'],
        images: (j['images'] as List?)?.map((e) => e.toString()).toList(),
        isVerified: j['is_verified'] == true || j['is_verified'] == 1,
        status: j['status'] ?? 'pending',
        adminReply: j['admin_reply'],
        repliedAt: j['replied_at'],
        createdAt: j['created_at'] ?? '',
        productName: j['product']?['name'],
        customerName: j['customer']?['name'],
      );

  String get statusLabel =>
      const {
        'pending': 'Menunggu',
        'published': 'Dipublikasi',
        'flagged': 'Dilaporkan',
        'rejected': 'Ditolak',
      }[status] ??
      status;
}
