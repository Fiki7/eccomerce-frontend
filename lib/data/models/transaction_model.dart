// Lokasi: flutter_app/lib/data/models/transaction_model.dart

class TransactionModel {
  final int id;
  final String transactionNumber;
  final String type;
  final String? category;
  final double amount;
  final String? description;
  final int? orderId;
  final int createdBy;
  final String transactionDate;
  final String? reference;
  final String createdAt;

  const TransactionModel({
    required this.id,
    required this.transactionNumber,
    required this.type,
    this.category,
    required this.amount,
    this.description,
    this.orderId,
    required this.createdBy,
    required this.transactionDate,
    this.reference,
    required this.createdAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> j) => TransactionModel(
        id: j['id'],
        transactionNumber: j['transaction_number'] ?? '',
        type: j['type'] ?? 'income',
        category: j['category'],
        amount: double.tryParse(j['amount'].toString()) ?? 0,
        description: j['description'],
        orderId: j['order_id'],
        createdBy: j['created_by'] ?? 0,
        transactionDate: j['transaction_date'] ?? '',
        reference: j['reference'],
        createdAt: j['created_at'] ?? '',
      );

  String get typeLabel =>
      const {
        'income': 'Pemasukan',
        'expense': 'Pengeluaran',
        'refund': 'Refund',
        'transfer': 'Transfer',
      }[type] ??
      type;

  bool get isIncome => type == 'income';
}
