// lib/presentation/widgets/common/print_label_button.dart
// ════════════════════════════════════════════════════════════════════════════
// Print Label Button Widget — reusable di order_detail & shipping_screen
// ════════════════════════════════════════════════════════════════════════════
import 'package:flutter/material.dart';
import '../../../core/utils/shipping_label_printer.dart';
import '../../../core/theme/app_theme.dart';

// ── Tombol Print untuk AppBar actions ─────────────────────────────────────
class PrintActionsWidget extends StatelessWidget {
  final ShippingLabelData labelData;
  final double subtotal;
  final double shippingCost;
  final double discount;
  final double total;
  final String paymentMethod;

  const PrintActionsWidget({
    super.key,
    required this.labelData,
    required this.subtotal,
    required this.shippingCost,
    this.discount = 0,
    required this.total,
    required this.paymentMethod,
  });

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      // Tombol Cetak Resi
      OutlinedButton.icon(
        icon: const Icon(Icons.local_shipping_outlined, size: 16),
        label: const Text('Resi'),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFF3D5AFE)),
          foregroundColor: const Color(0xFF3D5AFE),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        onPressed: () =>
            ShippingLabelPrinter.previewShippingLabel(context, labelData),
      ),
      const SizedBox(width: 8),
      // Tombol Cetak Invoice
      OutlinedButton.icon(
        icon: const Icon(Icons.receipt_long_outlined, size: 16),
        label: const Text('Invoice'),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFF00C853)),
          foregroundColor: const Color(0xFF00C853),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        onPressed: () => ShippingLabelPrinter.printInvoice(
          context,
          labelData,
          subtotal,
          shippingCost,
          discount,
          total,
          paymentMethod,
        ),
      ),
      const SizedBox(width: 16),
    ]);
  }
}

// ── Print Dialog — pilih mau cetak apa ────────────────────────────────────
class PrintDialog extends StatelessWidget {
  final ShippingLabelData labelData;
  final double subtotal;
  final double shippingCost;
  final double discount;
  final double total;
  final String paymentMethod;

  const PrintDialog({
    super.key,
    required this.labelData,
    required this.subtotal,
    required this.shippingCost,
    this.discount = 0,
    required this.total,
    required this.paymentMethod,
  });

  static void show(
    BuildContext context, {
    required ShippingLabelData labelData,
    required double subtotal,
    required double shippingCost,
    double discount = 0,
    required double total,
    required String paymentMethod,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => PrintDialog(
        labelData: labelData,
        subtotal: subtotal,
        shippingCost: shippingCost,
        discount: discount,
        total: total,
        paymentMethod: paymentMethod,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 20),
        const Text('Pilih Dokumen untuk Dicetak',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1F36))),
        const SizedBox(height: 6),
        Text(labelData.orderNumber,
            style: const TextStyle(fontSize: 13, color: Color(0xFF697386))),
        const SizedBox(height: 24),

        // ── Resi Pengiriman ────────────────────────────────────────────
        _PrintOption(
          icon: Icons.local_shipping_rounded,
          color: const Color(0xFF3D5AFE),
          title: 'Label / Resi Pengiriman',
          subtitle:
              'Ukuran 10×15cm • Barcode + QR Code\nTempel di paket sebelum diserahkan ke kurir',
          onTap: () {
            Navigator.pop(context);
            ShippingLabelPrinter.previewShippingLabel(context, labelData);
          },
        ),
        const SizedBox(height: 12),

        // ── Invoice ────────────────────────────────────────────────────
        _PrintOption(
          icon: Icons.receipt_long_rounded,
          color: const Color(0xFF00C853),
          title: 'Invoice Pembelian',
          subtitle:
              'Ukuran A4 • Rincian item + total\nBukti transaksi untuk customer',
          onTap: () {
            Navigator.pop(context);
            ShippingLabelPrinter.printInvoice(
              context,
              labelData,
              subtotal,
              shippingCost,
              discount,
              total,
              paymentMethod,
            );
          },
        ),
        const SizedBox(height: 12),

        // ── Cetak Keduanya ─────────────────────────────────────────────
        _PrintOption(
          icon: Icons.print_rounded,
          color: const Color(0xFFFF6D00),
          title: 'Cetak Keduanya',
          subtitle: 'Resi + Invoice sekaligus dalam satu kali cetak',
          onTap: () async {
            Navigator.pop(context);
            await ShippingLabelPrinter.previewShippingLabel(context, labelData);
            if (context.mounted) {
              await ShippingLabelPrinter.printInvoice(
                context,
                labelData,
                subtotal,
                shippingCost,
                discount,
                total,
                paymentMethod,
              );
            }
          },
        ),

        const SizedBox(height: 8),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child:
              const Text('Batal', style: TextStyle(color: Color(0xFF697386))),
        ),
        const SizedBox(height: 8),
      ]),
    );
  }
}

class _PrintOption extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _PrintOption({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          border: Border.all(color: color.withOpacity(0.3)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1F36))),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: const TextStyle(
                        fontSize: 11, color: Color(0xFF697386), height: 1.4)),
              ])),
          Icon(Icons.chevron_right_rounded, color: color.withOpacity(0.7)),
        ]),
      ),
    );
  }
}

// ── Helper: build ShippingLabelData dari data order + shipment ─────────────
ShippingLabelData buildLabelData({
  required String orderNumber,
  required String trackingNumber,
  required String courier,
  required String courierService,
  required String recipientName,
  required String recipientPhone,
  required String recipientAddress,
  required String recipientCity,
  required String recipientProvince,
  required String recipientPostalCode,
  required double weight,
  required List<LabelItem> items,
  double codAmount = 0,
  String? notes,
  String senderName = 'AdminPanel Store',
  String senderPhone = '021-1234567',
  String senderAddress = 'Jl. Sudirman No.1',
  String senderCity = 'Jakarta Pusat',
}) {
  return ShippingLabelData(
    orderNumber: orderNumber,
    trackingNumber: trackingNumber.isNotEmpty
        ? trackingNumber
        : 'PENDING-${orderNumber.replaceAll('#', '')}',
    courier: courier,
    courierService: courierService,
    senderName: senderName,
    senderPhone: senderPhone,
    senderAddress: senderAddress,
    senderCity: senderCity,
    recipientName: recipientName,
    recipientPhone: recipientPhone,
    recipientAddress: recipientAddress,
    recipientCity: recipientCity,
    recipientProvince: recipientProvince,
    recipientPostalCode: recipientPostalCode,
    weight: weight,
    codAmount: codAmount,
    items: items,
    notes: notes,
    createdAt: DateTime.now(),
  );
}
