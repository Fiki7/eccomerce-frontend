// Lokasi: flutter_app/lib/data/models/inventory_model.dart

class InventoryLogModel {
  final int id;
  final int productId;
  final String type;
  final int quantityBefore;
  final int quantityChange;
  final int quantityAfter;
  final String? referenceType;
  final int? referenceId;
  final String? notes;
  final int? createdBy;
  final String createdAt;
  final String? productName;

  const InventoryLogModel({
    required this.id,
    required this.productId,
    required this.type,
    required this.quantityBefore,
    required this.quantityChange,
    required this.quantityAfter,
    this.referenceType,
    this.referenceId,
    this.notes,
    this.createdBy,
    required this.createdAt,
    this.productName,
  });

  factory InventoryLogModel.fromJson(Map<String, dynamic> j) =>
      InventoryLogModel(
        id: j['id'],
        productId: j['product_id'],
        type: j['type'] ?? 'in',
        quantityBefore: j['quantity_before'] ?? 0,
        quantityChange: j['quantity_change'] ?? 0,
        quantityAfter: j['quantity_after'] ?? 0,
        referenceType: j['reference_type'],
        referenceId: j['reference_id'],
        notes: j['notes'],
        createdBy: j['created_by'],
        createdAt: j['created_at'] ?? '',
        productName: j['product']?['name'],
      );

  String get typeLabel =>
      const {
        'in': 'Stok Masuk',
        'out': 'Stok Keluar',
        'adjustment': 'Penyesuaian',
        'return': 'Retur',
      }[type] ??
      type;

  bool get isIn => type == 'in' || type == 'return';
}
