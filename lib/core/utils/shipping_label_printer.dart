// lib/core/utils/shipping_label_printer.dart
// ════════════════════════════════════════════════════════════════════════════
// Shipping Label & Invoice Printer — AdminPanel Pro
// Menggunakan package: pdf ^3.10.8 + printing ^5.12.0
// ════════════════════════════════════════════════════════════════════════════
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

// ════════════════════════════════════════════════════════════════════════════
// DATA MODELS
// ════════════════════════════════════════════════════════════════════════════
class ShippingLabelData {
  final String orderNumber;
  final String trackingNumber; // nomor resi
  final String courier; // JNE, J&T, SiCepat, dll
  final String courierService; // REG, YES, BEST, dll
  final String senderName;
  final String senderPhone;
  final String senderAddress;
  final String senderCity;
  final String recipientName;
  final String recipientPhone;
  final String recipientAddress;
  final String recipientCity;
  final String recipientProvince;
  final String recipientPostalCode;
  final double weight; // kg
  final double codAmount; // 0 = bukan COD
  final List<LabelItem> items;
  final String? notes;
  final DateTime createdAt;

  const ShippingLabelData({
    required this.orderNumber,
    required this.trackingNumber,
    required this.courier,
    required this.courierService,
    required this.senderName,
    required this.senderPhone,
    required this.senderAddress,
    required this.senderCity,
    required this.recipientName,
    required this.recipientPhone,
    required this.recipientAddress,
    required this.recipientCity,
    required this.recipientProvince,
    required this.recipientPostalCode,
    required this.weight,
    this.codAmount = 0,
    required this.items,
    this.notes,
    required this.createdAt,
  });
}

class LabelItem {
  final String name;
  final int qty;
  final double price;
  const LabelItem({required this.name, required this.qty, required this.price});
}

// ════════════════════════════════════════════════════════════════════════════
// PRINTER SERVICE
// ════════════════════════════════════════════════════════════════════════════
class ShippingLabelPrinter {
  static final _currency =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
  static final _dateFormat = DateFormat('dd MMM yyyy HH:mm', 'id_ID');

  // ── Cetak Resi Pengiriman (Label 10x15cm / A6) ───────────────────────────
  static Future<void> printShippingLabel(
    BuildContext context,
    ShippingLabelData data,
  ) async {
    final pdf = await _buildShippingLabel(data);
    await Printing.layoutPdf(
      onLayout: (_) async => pdf,
      name: 'Resi_${data.orderNumber}_${data.courier}',
    );
  }

  // ── Preview Resi (tampilkan dialog preview dulu) ─────────────────────────
  static Future<void> previewShippingLabel(
    BuildContext context,
    ShippingLabelData data,
  ) async {
    final pdf = await _buildShippingLabel(data);
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: Text('Preview Resi — ${data.orderNumber}'),
            backgroundColor: const Color(0xFF1A1F36),
            foregroundColor: Colors.white,
            actions: [
              TextButton.icon(
                onPressed: () async {
                  await Printing.layoutPdf(
                    onLayout: (_) async => pdf,
                    name: 'Resi_${data.orderNumber}',
                  );
                },
                icon: const Icon(Icons.print, color: Colors.white),
                label:
                    const Text('Cetak', style: TextStyle(color: Colors.white)),
              ),
              TextButton.icon(
                onPressed: () async {
                  await Printing.sharePdf(
                    bytes: pdf,
                    filename: 'Resi_${data.orderNumber}.pdf',
                  );
                },
                icon: const Icon(Icons.share, color: Colors.white),
                label: const Text('Bagikan',
                    style: TextStyle(color: Colors.white)),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: PdfPreview(
            build: (_) async => pdf,
            canChangeOrientation: false,
            canChangePageFormat: false,
            canDebug: false,
            allowPrinting: true,
            allowSharing: true,
            pdfFileName: 'Resi_${data.orderNumber}.pdf',
          ),
        ),
      ),
    );
  }

  // ── Cetak Invoice Pembelian (A4) ─────────────────────────────────────────
  static Future<void> printInvoice(
    BuildContext context,
    ShippingLabelData data,
    double subtotal,
    double shippingCost,
    double discount,
    double total,
    String paymentMethod,
  ) async {
    final pdf = await _buildInvoice(
        data, subtotal, shippingCost, discount, total, paymentMethod);
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: Text('Invoice — ${data.orderNumber}'),
            backgroundColor: const Color(0xFF1A1F36),
            foregroundColor: Colors.white,
            actions: [
              TextButton.icon(
                onPressed: () async {
                  await Printing.layoutPdf(
                    onLayout: (_) async => pdf,
                    name: 'Invoice_${data.orderNumber}',
                  );
                },
                icon: const Icon(Icons.print, color: Colors.white),
                label:
                    const Text('Cetak', style: TextStyle(color: Colors.white)),
              ),
              TextButton.icon(
                onPressed: () async {
                  await Printing.sharePdf(
                    bytes: pdf,
                    filename: 'Invoice_${data.orderNumber}.pdf',
                  );
                },
                icon: const Icon(Icons.share, color: Colors.white),
                label: const Text('Bagikan',
                    style: TextStyle(color: Colors.white)),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: PdfPreview(
            build: (_) async => pdf,
            canChangeOrientation: false,
            canDebug: false,
            allowPrinting: true,
            allowSharing: true,
            pdfFileName: 'Invoice_${data.orderNumber}.pdf',
          ),
        ),
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════════════
  // BUILDER: SHIPPING LABEL (ukuran 10cm x 15cm = A6 landscape-ish)
  // ════════════════════════════════════════════════════════════════════════
  static Future<Uint8List> _buildShippingLabel(ShippingLabelData data) async {
    final pdf = pw.Document();
    // Ukuran label: 10cm x 15cm
    const labelSize =
        PdfPageFormat(10 * PdfPageFormat.cm, 15 * PdfPageFormat.cm);

    final isCOD = data.codAmount > 0;

    pdf.addPage(pw.Page(
      pageFormat: labelSize,
      margin: const pw.EdgeInsets.all(8),
      build: (pw.Context ctx) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          // ── HEADER: Courier branding ──────────────────────────────────
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: pw.BoxDecoration(
              color: _courierColor(data.courier),
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(data.courier,
                          style: pw.TextStyle(
                              fontSize: 18,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.white)),
                      pw.Text(data.courierService,
                          style: const pw.TextStyle(
                              fontSize: 10, color: PdfColors.white)),
                    ]),
                pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('BERAT',
                          style: const pw.TextStyle(
                              fontSize: 8, color: PdfColors.white)),
                      pw.Text('${data.weight} kg',
                          style: pw.TextStyle(
                              fontSize: 12,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.white)),
                    ]),
              ],
            ),
          ),
          pw.SizedBox(height: 4),

          // ── COD BADGE (jika ada) ──────────────────────────────────────
          if (isCOD) ...[
            pw.Container(
              padding:
                  const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: pw.BoxDecoration(
                color: PdfColors.red,
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('💰 CASH ON DELIVERY (COD)',
                      style: pw.TextStyle(
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.white)),
                  pw.Text(_currency.format(data.codAmount),
                      style: pw.TextStyle(
                          fontSize: 12,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.white)),
                ],
              ),
            ),
            pw.SizedBox(height: 4),
          ],

          // ── NOMOR RESI ────────────────────────────────────────────────
          pw.Container(
            padding: const pw.EdgeInsets.all(6),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.black, width: 1.5),
              borderRadius: pw.BorderRadius.circular(4),
            ),
            child: pw.Column(children: [
              pw.Text('NO. RESI',
                  style: const pw.TextStyle(
                      fontSize: 8, color: PdfColors.grey700)),
              pw.SizedBox(height: 2),
              pw.BarcodeWidget(
                barcode: pw.Barcode.code128(),
                data: data.trackingNumber,
                height: 30,
                width: double.infinity,
                drawText: false,
              ),
              pw.SizedBox(height: 2),
              pw.Text(data.trackingNumber,
                  style: pw.TextStyle(
                      fontSize: 11,
                      fontWeight: pw.FontWeight.bold,
                      letterSpacing: 1.5)),
            ]),
          ),
          pw.SizedBox(height: 6),

          // ── PENERIMA ─────────────────────────────────────────────────
          pw.Container(
            padding: const pw.EdgeInsets.all(6),
            decoration: pw.BoxDecoration(
              color: PdfColors.grey100,
              borderRadius: pw.BorderRadius.circular(4),
              border: pw.Border.all(color: PdfColors.grey400),
            ),
            child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(children: [
                    pw.Container(
                        width: 3,
                        height: 14,
                        decoration:
                            const pw.BoxDecoration(color: PdfColors.blue800)),
                    pw.SizedBox(width: 4),
                    pw.Text('PENERIMA',
                        style: pw.TextStyle(
                            fontSize: 8,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.blue800)),
                  ]),
                  pw.SizedBox(height: 4),
                  pw.Text(data.recipientName,
                      style: pw.TextStyle(
                          fontSize: 13, fontWeight: pw.FontWeight.bold)),
                  pw.Text(data.recipientPhone,
                      style: pw.TextStyle(
                          fontSize: 11,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.blue800)),
                  pw.SizedBox(height: 2),
                  pw.Text(data.recipientAddress,
                      style: const pw.TextStyle(fontSize: 9)),
                  pw.Text(
                      '${data.recipientCity}, ${data.recipientProvince} ${data.recipientPostalCode}',
                      style: pw.TextStyle(
                          fontSize: 9, fontWeight: pw.FontWeight.bold)),
                ]),
          ),
          pw.SizedBox(height: 4),

          // ── PENGIRIM ──────────────────────────────────────────────────
          pw.Container(
            padding: const pw.EdgeInsets.all(6),
            decoration: pw.BoxDecoration(
              borderRadius: pw.BorderRadius.circular(4),
              border: pw.Border.all(color: PdfColors.grey400),
            ),
            child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(children: [
                    pw.Container(
                        width: 3,
                        height: 12,
                        decoration:
                            const pw.BoxDecoration(color: PdfColors.grey600)),
                    pw.SizedBox(width: 4),
                    pw.Text('PENGIRIM',
                        style: const pw.TextStyle(
                            fontSize: 8, color: PdfColors.grey700)),
                  ]),
                  pw.SizedBox(height: 2),
                  pw.Text(data.senderName,
                      style: pw.TextStyle(
                          fontSize: 10, fontWeight: pw.FontWeight.bold)),
                  pw.Text(data.senderPhone,
                      style: const pw.TextStyle(fontSize: 9)),
                  pw.Text(data.senderAddress,
                      style: const pw.TextStyle(
                          fontSize: 8, color: PdfColors.grey700)),
                  pw.Text(data.senderCity,
                      style: const pw.TextStyle(
                          fontSize: 8, color: PdfColors.grey700)),
                ]),
          ),
          pw.SizedBox(height: 4),

          // ── ISI PAKET ─────────────────────────────────────────────────
          pw.Container(
            padding: const pw.EdgeInsets.all(6),
            decoration: pw.BoxDecoration(
              borderRadius: pw.BorderRadius.circular(4),
              border: pw.Border.all(color: PdfColors.grey300),
            ),
            child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('ISI PAKET:',
                      style: const pw.TextStyle(
                          fontSize: 8, color: PdfColors.grey700)),
                  pw.SizedBox(height: 2),
                  ...data.items.take(3).map((item) => pw.Text(
                      '• ${item.qty}x ${item.name}',
                      style: const pw.TextStyle(fontSize: 8))),
                  if (data.items.length > 3)
                    pw.Text('  + ${data.items.length - 3} item lainnya',
                        style: const pw.TextStyle(
                            fontSize: 8, color: PdfColors.grey600)),
                  if (data.notes != null && data.notes!.isNotEmpty) ...[
                    pw.SizedBox(height: 2),
                    pw.Text('Catatan: ${data.notes}',
                        style: const pw.TextStyle(
                            fontSize: 8, color: PdfColors.orange900)),
                  ],
                ]),
          ),
          pw.SizedBox(height: 4),

          // ── FOOTER ────────────────────────────────────────────────────
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('Order: ${data.orderNumber}',
                  style: const pw.TextStyle(
                      fontSize: 8, color: PdfColors.grey600)),
              pw.Text(_dateFormat.format(data.createdAt),
                  style: const pw.TextStyle(
                      fontSize: 7, color: PdfColors.grey500)),
            ],
          ),

          // ── QR CODE (order number) ────────────────────────────────────
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.BarcodeWidget(
              barcode: pw.Barcode.qrCode(),
              data:
                  '${data.orderNumber}|${data.trackingNumber}|${data.recipientName}',
              width: 40,
              height: 40,
            ),
          ),
        ],
      ),
    ));

    return pdf.save();
  }

  // ════════════════════════════════════════════════════════════════════════
  // BUILDER: INVOICE (A4)
  // ════════════════════════════════════════════════════════════════════════
  static Future<Uint8List> _buildInvoice(
    ShippingLabelData data,
    double subtotal,
    double shippingCost,
    double discount,
    double total,
    String paymentMethod,
  ) async {
    final pdf = pw.Document();

    pdf.addPage(pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (pw.Context ctx) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          // ── HEADER ────────────────────────────────────────────────────
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('INVOICE',
                        style: pw.TextStyle(
                            fontSize: 28,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.blue900)),
                    pw.Text(data.orderNumber,
                        style: pw.TextStyle(
                            fontSize: 14, color: PdfColors.grey700)),
                    pw.SizedBox(height: 4),
                    pw.Text('Tanggal: ${_dateFormat.format(data.createdAt)}',
                        style: const pw.TextStyle(
                            fontSize: 10, color: PdfColors.grey600)),
                  ]),
              pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(data.senderName,
                        style: pw.TextStyle(
                            fontSize: 14, fontWeight: pw.FontWeight.bold)),
                    pw.Text(data.senderAddress,
                        style: const pw.TextStyle(
                            fontSize: 10, color: PdfColors.grey700)),
                    pw.Text(data.senderCity,
                        style: const pw.TextStyle(
                            fontSize: 10, color: PdfColors.grey700)),
                    pw.Text(data.senderPhone,
                        style: const pw.TextStyle(
                            fontSize: 10, color: PdfColors.grey700)),
                  ]),
            ],
          ),

          pw.Divider(color: PdfColors.grey300, thickness: 1),
          pw.SizedBox(height: 8),

          // ── BILLING TO ────────────────────────────────────────────────
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                  child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('TAGIHAN KEPADA:',
                      style: const pw.TextStyle(
                          fontSize: 9, color: PdfColors.grey600)),
                  pw.SizedBox(height: 4),
                  pw.Text(data.recipientName,
                      style: pw.TextStyle(
                          fontSize: 12, fontWeight: pw.FontWeight.bold)),
                  pw.Text(data.recipientPhone,
                      style: const pw.TextStyle(fontSize: 10)),
                  pw.Text(data.recipientAddress,
                      style: const pw.TextStyle(
                          fontSize: 10, color: PdfColors.grey700)),
                  pw.Text(
                      '${data.recipientCity}, ${data.recipientProvince} ${data.recipientPostalCode}',
                      style: const pw.TextStyle(
                          fontSize: 10, color: PdfColors.grey700)),
                ],
              )),
              pw.SizedBox(width: 40),
              pw.Expanded(
                  child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('PENGIRIMAN:',
                      style: const pw.TextStyle(
                          fontSize: 9, color: PdfColors.grey600)),
                  pw.SizedBox(height: 4),
                  pw.Text('${data.courier} - ${data.courierService}',
                      style: pw.TextStyle(
                          fontSize: 11, fontWeight: pw.FontWeight.bold)),
                  pw.Text('No. Resi: ${data.trackingNumber}',
                      style: const pw.TextStyle(fontSize: 10)),
                  pw.Text('Berat: ${data.weight} kg',
                      style: const pw.TextStyle(fontSize: 10)),
                  pw.Text('Pembayaran: $paymentMethod',
                      style: const pw.TextStyle(fontSize: 10)),
                ],
              )),
            ],
          ),

          pw.SizedBox(height: 16),

          // ── TABEL ITEM ────────────────────────────────────────────────
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
            columnWidths: {
              0: const pw.FlexColumnWidth(0.5),
              1: const pw.FlexColumnWidth(4),
              2: const pw.FlexColumnWidth(1),
              3: const pw.FlexColumnWidth(1.5),
              4: const pw.FlexColumnWidth(1.5),
            },
            children: [
              // Header row
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.blue900),
                children: [
                  _tableHeader('#'),
                  _tableHeader('NAMA PRODUK'),
                  _tableHeader('QTY'),
                  _tableHeader('HARGA'),
                  _tableHeader('SUBTOTAL'),
                ],
              ),
              // Item rows
              ...data.items.asMap().entries.map((e) => pw.TableRow(
                    decoration: pw.BoxDecoration(
                        color:
                            e.key.isEven ? PdfColors.white : PdfColors.grey50),
                    children: [
                      _tableCell('${e.key + 1}', align: pw.TextAlign.center),
                      _tableCell(e.value.name),
                      _tableCell('${e.value.qty}', align: pw.TextAlign.center),
                      _tableCell(_currency.format(e.value.price),
                          align: pw.TextAlign.right),
                      _tableCell(_currency.format(e.value.price * e.value.qty),
                          align: pw.TextAlign.right),
                    ],
                  )),
            ],
          ),

          pw.SizedBox(height: 8),

          // ── TOTAL ─────────────────────────────────────────────────────
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Container(
              width: 220,
              child: pw.Column(children: [
                _totalRow('Subtotal', subtotal),
                _totalRow('Ongkos Kirim (${data.courier})', shippingCost),
                if (discount > 0)
                  _totalRow('Diskon', -discount, isDiscount: true),
                pw.Divider(color: PdfColors.grey400),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('TOTAL',
                        style: pw.TextStyle(
                            fontSize: 12, fontWeight: pw.FontWeight.bold)),
                    pw.Text(_currency.format(total),
                        style: pw.TextStyle(
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.blue900)),
                  ],
                ),
              ]),
            ),
          ),

          pw.Spacer(),

          // ── FOOTER ────────────────────────────────────────────────────
          pw.Divider(color: PdfColors.grey300),
          pw.SizedBox(height: 4),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('Terima kasih telah berbelanja!',
                  style: const pw.TextStyle(
                      fontSize: 9, color: PdfColors.grey600)),
              pw.BarcodeWidget(
                barcode: pw.Barcode.qrCode(),
                data: data.orderNumber,
                width: 50,
                height: 50,
              ),
            ],
          ),
          pw.SizedBox(height: 4),
          pw.Text(
              'Dokumen ini dicetak secara otomatis oleh sistem AdminPanel Pro.',
              style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey500)),
        ],
      ),
    ));

    return pdf.save();
  }

  // ── HELPERS ──────────────────────────────────────────────────────────────
  static PdfColor _courierColor(String courier) {
    switch (courier.toUpperCase()) {
      case 'JNE':
        return const PdfColor(0.9, 0.3, 0.1); // Merah-orange JNE
      case 'J&T':
        return const PdfColor(0.85, 0.1, 0.1); // Merah J&T
      case 'SICEPAT':
        return const PdfColor(0.95, 0.6, 0.0); // Kuning SiCepat
      case 'POS':
        return const PdfColor(0.8, 0.1, 0.15); // Merah Pos
      case 'ANTERAJA':
        return const PdfColor(0.1, 0.5, 0.8); // Biru AnterAja
      case 'TIKI':
        return const PdfColor(0.1, 0.4, 0.7); // Biru TIKI
      default:
        return const PdfColor(0.1, 0.2, 0.6); // Biru default
    }
  }

  static pw.Widget _tableHeader(String text) => pw.Padding(
        padding: const pw.EdgeInsets.all(6),
        child: pw.Text(text,
            style: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white)),
      );

  static pw.Widget _tableCell(String text,
          {pw.TextAlign align = pw.TextAlign.left}) =>
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        child: pw.Text(text,
            style: const pw.TextStyle(fontSize: 9), textAlign: align),
      );

  static pw.Widget _totalRow(String label, double amount,
          {bool isDiscount = false}) =>
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label,
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
          pw.Text(
            '${isDiscount ? '- ' : ''}${_currency.format(amount.abs())}',
            style: pw.TextStyle(
                fontSize: 9,
                color: isDiscount ? PdfColors.green700 : PdfColors.black),
          ),
        ],
      );
}
