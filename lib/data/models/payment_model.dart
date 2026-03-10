// Lokasi: flutter_app/lib/data/models/payment_model.dart

class PaymentModel {
  final int id;
  final String paymentNumber;
  final int orderId;
  final int customerId;
  final String paymentMethod;
  final String paymentProvider;
  final String? paymentChannel;
  final double amount;
  final double fee;
  final double totalAmount;
  final String? paymentCode;
  final String? qrUrl;
  final String status;
  final String expiredAt;
  final String? paidAt;
  final String? referenceNumber;
  final String? notes;
  final String createdAt;

  const PaymentModel({
    required this.id,
    required this.paymentNumber,
    required this.orderId,
    required this.customerId,
    required this.paymentMethod,
    required this.paymentProvider,
    this.paymentChannel,
    required this.amount,
    required this.fee,
    required this.totalAmount,
    this.paymentCode,
    this.qrUrl,
    required this.status,
    required this.expiredAt,
    this.paidAt,
    this.referenceNumber,
    this.notes,
    required this.createdAt,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> j) => PaymentModel(
        id: j['id'],
        paymentNumber: j['payment_number'] ?? '',
        orderId: j['order_id'],
        customerId: j['customer_id'],
        paymentMethod: j['payment_method'] ?? '',
        paymentProvider: j['payment_provider'] ?? '',
        paymentChannel: j['payment_channel'],
        amount: double.tryParse(j['amount'].toString()) ?? 0,
        fee: double.tryParse(j['fee'].toString()) ?? 0,
        totalAmount: double.tryParse(j['total_amount'].toString()) ?? 0,
        paymentCode: j['payment_code'],
        qrUrl: j['qr_url'],
        status: j['status'] ?? 'pending',
        expiredAt: j['expired_at'] ?? '',
        paidAt: j['paid_at'],
        referenceNumber: j['reference_number'],
        notes: j['notes'],
        createdAt: j['created_at'] ?? '',
      );

  String get statusLabel =>
      const {
        'pending': 'Menunggu',
        'paid': 'Lunas',
        'expired': 'Kadaluarsa',
        'failed': 'Gagal',
        'cancelled': 'Dibatalkan',
        'refunded': 'Refund',
      }[status] ??
      status;

  bool get isPaid => status == 'paid';
}
