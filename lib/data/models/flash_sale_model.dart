// Lokasi: flutter_app/lib/data/models/flash_sale_model.dart

class FlashSaleModel {
  final int id;
  final String name;
  final String slug;
  final String startDate;
  final String endDate;
  final bool isActive;
  final String? bannerImage;
  final String createdAt;
  final List<FlashSaleItemModel> items;

  const FlashSaleModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.startDate,
    required this.endDate,
    required this.isActive,
    this.bannerImage,
    required this.createdAt,
    this.items = const [],
  });

  factory FlashSaleModel.fromJson(Map<String, dynamic> j) => FlashSaleModel(
        id: j['id'],
        name: j['name'] ?? '',
        slug: j['slug'] ?? '',
        startDate: j['start_date'] ?? '',
        endDate: j['end_date'] ?? '',
        isActive: j['is_active'] == true || j['is_active'] == 1,
        bannerImage: j['banner_image'],
        createdAt: j['created_at'] ?? '',
        items: (j['items'] as List? ?? [])
            .map((e) => FlashSaleItemModel.fromJson(e))
            .toList(),
      );

  bool get isOngoing {
    final now = DateTime.now();
    final start = DateTime.tryParse(startDate);
    final end = DateTime.tryParse(endDate);
    return isActive &&
        start != null &&
        end != null &&
        now.isAfter(start) &&
        now.isBefore(end);
  }
}

class FlashSaleItemModel {
  final int id;
  final int flashSaleId;
  final int productId;
  final double discountPrice;
  final int? maxQty;
  final int soldQty;
  final String? productName;
  final double? originalPrice;

  const FlashSaleItemModel({
    required this.id,
    required this.flashSaleId,
    required this.productId,
    required this.discountPrice,
    this.maxQty,
    required this.soldQty,
    this.productName,
    this.originalPrice,
  });

  factory FlashSaleItemModel.fromJson(Map<String, dynamic> j) =>
      FlashSaleItemModel(
        id: j['id'],
        flashSaleId: j['flash_sale_id'],
        productId: j['product_id'],
        discountPrice: double.tryParse(j['discount_price'].toString()) ?? 0,
        maxQty: j['max_qty'],
        soldQty: j['sold_qty'] ?? 0,
        productName: j['product']?['name'],
        originalPrice: j['product']?['price'] != null
            ? double.tryParse(j['product']['price'].toString())
            : null,
      );

  int? get remaining => maxQty != null ? maxQty! - soldQty : null;
}
