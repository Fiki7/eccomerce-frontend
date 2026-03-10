// lib/data/models/order_model.dart

class OrderModel {
  final int id;
  final String orderNumber;
  final String status;
  final String paymentStatus;
  final String? paymentMethod;
  final double subtotal;
  final double discountAmount;
  final double shippingAmount;
  final double taxAmount;
  final double totalAmount;
  final String? notes;
  final String? trackingNumber;
  final String? shippedAt;
  final String? deliveredAt;
  final String createdAt;
  final CustomerRef? customer;
  final List<OrderItemModel> items;

  const OrderModel({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.paymentStatus,
    this.paymentMethod,
    required this.subtotal,
    required this.discountAmount,
    required this.shippingAmount,
    required this.taxAmount,
    required this.totalAmount,
    this.notes,
    this.trackingNumber,
    this.shippedAt,
    this.deliveredAt,
    required this.createdAt,
    this.customer,
    this.items = const [],
  });

  factory OrderModel.fromJson(Map<String, dynamic> j) => OrderModel(
        id: j['id'],
        orderNumber: j['order_number'] ?? '',
        status: j['status'] ?? 'pending',
        paymentStatus: j['payment_status'] ?? 'unpaid',
        paymentMethod: j['payment_method'],
        subtotal: double.tryParse(j['subtotal'].toString()) ?? 0,
        discountAmount: double.tryParse(j['discount_amount'].toString()) ?? 0,
        shippingAmount: double.tryParse(j['shipping_amount'].toString()) ?? 0,
        taxAmount: double.tryParse(j['tax_amount'].toString()) ?? 0,
        totalAmount: double.tryParse(j['total_amount'].toString()) ?? 0,
        notes: j['notes'],
        trackingNumber: j['tracking_number'],
        shippedAt: j['shipped_at'],
        deliveredAt: j['delivered_at'],
        createdAt: j['created_at'] ?? '',
        customer:
            j['customer'] != null ? CustomerRef.fromJson(j['customer']) : null,
        items: (j['items'] as List? ?? [])
            .map((e) => OrderItemModel.fromJson(e))
            .toList(),
      );

  String get statusLabel =>
      const {
        'pending': 'Menunggu',
        'processing': 'Diproses',
        'shipped': 'Dikirim',
        'delivered': 'Selesai',
        'cancelled': 'Dibatalkan',
        'refunded': 'Refund',
      }[status] ??
      status;

  String get paymentLabel => paymentStatus == 'paid' ? 'Lunas' : 'Belum Bayar';
}

class CustomerRef {
  final int id;
  final String name;
  final String? email;
  final String? phone;
  const CustomerRef(
      {required this.id, required this.name, this.email, this.phone});
  factory CustomerRef.fromJson(Map<String, dynamic> j) => CustomerRef(
      id: j['id'], name: j['name'] ?? '', email: j['email'], phone: j['phone']);
}

class OrderItemModel {
  final int id;
  final int productId;
  final String productName;
  final String? productSku;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  const OrderItemModel(
      {required this.id,
      required this.productId,
      required this.productName,
      this.productSku,
      required this.quantity,
      required this.unitPrice,
      required this.totalPrice});
  factory OrderItemModel.fromJson(Map<String, dynamic> j) => OrderItemModel(
        id: j['id'],
        productId: j['product_id'],
        productName: j['product_name'] ?? '',
        productSku: j['product_sku'] ?? j['sku'],
        quantity: j['quantity'],
        unitPrice: double.tryParse(j['unit_price'].toString()) ?? 0,
        totalPrice: double.tryParse(j['total_price'].toString()) ?? 0,
      );
}
