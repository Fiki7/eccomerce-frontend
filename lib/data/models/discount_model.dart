// lib/data/models/discount_model.dart

class DiscountModel {
  final int id;
  final String code;
  final String name;
  final String? description;
  final String type;
  final double value;
  final double minOrder;
  final double maxDiscount;
  final int quota;
  final int usedCount;
  final String startDate;
  final String endDate;
  final bool isFlashSale;
  final String status;
  final String customerSegment;

  const DiscountModel({
    required this.id,
    required this.code,
    required this.name,
    this.description,
    required this.type,
    required this.value,
    required this.minOrder,
    required this.maxDiscount,
    required this.quota,
    required this.usedCount,
    required this.startDate,
    required this.endDate,
    required this.isFlashSale,
    required this.status,
    required this.customerSegment,
  });

  factory DiscountModel.fromJson(Map<String, dynamic> j) => DiscountModel(
        id: j['id'],
        code: j['code'] ?? '',
        name: j['name'] ?? '',
        description: j['description'],
        type: j['type'] ?? 'percentage',
        value: double.tryParse(j['value'].toString()) ?? 0,
        minOrder: double.tryParse(j['min_order'].toString()) ?? 0,
        maxDiscount: double.tryParse(j['max_discount'].toString()) ?? 0,
        quota: j['quota'] ?? 0,
        usedCount: j['used_count'] ?? 0,
        startDate: j['start_date'] ?? '',
        endDate: j['end_date'] ?? '',
        isFlashSale: j['is_flash_sale'] == true || j['is_flash_sale'] == 1,
        status: j['status'] ?? 'inactive',
        customerSegment: j['customer_segment'] ?? 'all',
      );

  double get usagePercent =>
      quota > 0 ? (usedCount / quota * 100).clamp(0, 100) : 0;
  int get remaining => (quota - usedCount).clamp(0, quota);
  bool get isActive => status == 'active';
  String get typeLabel =>
      const {
        'percentage': 'Persentase',
        'fixed': 'Nominal Tetap',
        'free_shipping': 'Gratis Ongkir',
        'buy_x_get_y': 'Beli X Gratis Y',
      }[type] ??
      type;
  String get valueDisplay =>
      type == 'percentage' ? '${value.toInt()}%' : 'Rp ${value.toInt()}';
}
