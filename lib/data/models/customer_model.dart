// lib/data/models/customer_model.dart

class CustomerModel {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? address;
  final String? city;
  final String? province;
  final bool isActive;
  final double totalSpent;
  final int orderCount;
  final String? segment;
  final String createdAt;

  const CustomerModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.address,
    this.city,
    this.province,
    required this.isActive,
    required this.totalSpent,
    required this.orderCount,
    this.segment,
    required this.createdAt,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> j) => CustomerModel(
        id: j['id'],
        name: j['name'] ?? '',
        email: j['email'] ?? '',
        phone: j['phone'],
        address: j['address'],
        city: j['city'],
        province: j['province'],
        isActive: j['is_active'] == true || j['is_active'] == 1,
        totalSpent: double.tryParse(j['total_spent'].toString()) ?? 0,
        orderCount: j['order_count'] ?? 0,
        segment: j['segment'],
        createdAt: j['created_at'] ?? '',
      );

  get totalOrders => null;
}
