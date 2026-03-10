// Lokasi: flutter_app/lib/data/models/product_model.dart
import 'dart:convert';

class ProductModel {
  final int id;
  final String name;
  final String slug;
  final String? description;
  final String? sku;
  final double price;
  final double? comparePrice;
  final double? costPrice;
  final int stock;
  final int minStock;
  final String status;
  final bool isFeatured;
  final List<String> images;
  final Map<String, dynamic>? attributes;
  final int? categoryId;
  final String? categoryName;
  final int? supplierId;
  final String createdAt;

  const ProductModel({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    this.sku,
    required this.price,
    this.comparePrice,
    this.costPrice,
    required this.stock,
    required this.minStock,
    required this.status,
    required this.isFeatured,
    required this.images,
    this.attributes,
    this.categoryId,
    this.categoryName,
    this.supplierId,
    required this.createdAt,
  });

  factory ProductModel.fromJson(Map<String, dynamic> j) {
    // Handle images: bisa List, bisa JSON string, bisa null
    List<String> parseImages(dynamic raw) {
      if (raw == null) return [];
      if (raw is List) return raw.map((e) => e.toString()).toList();
      if (raw is String && raw.isNotEmpty) {
        try {
          final decoded = jsonDecode(raw);
          if (decoded is List) return decoded.map((e) => e.toString()).toList();
        } catch (_) {}
      }
      return [];
    }

    // Handle attributes: bisa Map, bisa JSON string, bisa null
    Map<String, dynamic>? parseAttributes(dynamic raw) {
      if (raw == null) return null;
      if (raw is Map) return raw.cast<String, dynamic>();
      if (raw is String && raw.isNotEmpty) {
        try {
          final decoded = jsonDecode(raw);
          if (decoded is Map) return decoded.cast<String, dynamic>();
        } catch (_) {}
      }
      return null;
    }

    return ProductModel(
      id: j['id'] ?? 0,
      name: j['name'] ?? '',
      slug: j['slug'] ?? '',
      description: j['description'],
      sku: j['sku'],
      price: double.tryParse(j['price'].toString()) ?? 0,
      comparePrice: j['compare_price'] != null
          ? double.tryParse(j['compare_price'].toString())
          : null,
      costPrice: j['cost_price'] != null
          ? double.tryParse(j['cost_price'].toString())
          : null,
      stock: j['stock'] ?? 0,
      minStock: j['min_stock'] ?? 5,
      status: j['status'] ?? 'active',
      isFeatured: j['is_featured'] == true || j['is_featured'] == 1,
      images: parseImages(j['images']),
      attributes: parseAttributes(j['attributes']),
      categoryId: j['category_id'],
      categoryName: j['category']?['name'],
      supplierId: j['supplier_id'],
      createdAt: j['created_at'] ?? '',
    );
  }

  bool get isActive => status == 'active';
  bool get isOutOfStock => stock == 0;
  bool get isLowStock => stock > 0 && stock <= minStock;

  int? get discountPercent => comparePrice != null && comparePrice! > price
      ? ((comparePrice! - price) / comparePrice! * 100).round()
      : null;

  String get firstImage => images.isNotEmpty ? images.first : '';

  String get emoji {
    final cat = categoryName?.toLowerCase() ?? '';
    final nm = name.toLowerCase();
    if (cat.contains('smartphone') ||
        nm.contains('iphone') ||
        nm.contains('samsung') ||
        nm.contains('xiaomi') ||
        nm.contains('oppo')) return '📱';
    if (cat.contains('laptop') ||
        nm.contains('macbook') ||
        nm.contains('laptop') ||
        nm.contains('thinkpad')) return '💻';
    if (cat.contains('audio') ||
        nm.contains('headphone') ||
        nm.contains('speaker') ||
        nm.contains('airpods')) return '🎧';
    if (cat.contains('aksesori') ||
        nm.contains('charger') ||
        nm.contains('mouse') ||
        nm.contains('powerbank')) return '🔌';
    if (cat.contains('fashion') ||
        nm.contains('kemeja') ||
        nm.contains('celana') ||
        nm.contains('dress')) return '👕';
    if (cat.contains('kesehatan') ||
        nm.contains('tensimeter') ||
        nm.contains('omron')) return '💊';
    if (cat.contains('olahraga') ||
        nm.contains('treadmill') ||
        nm.contains('dumbbell')) return '⚽';
    if (cat.contains('elektronik')) return '📱';
    return '📦';
  }

  String get statusLabel =>
      const {
        'active': 'Aktif',
        'inactive': 'Tidak Aktif',
        'out_of_stock': 'Habis',
        'discontinued': 'Dihentikan',
      }[status] ??
      status;
}
