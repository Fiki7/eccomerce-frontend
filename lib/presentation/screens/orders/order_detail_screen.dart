// Lokasi: flutter_app/lib/presentation/screens/orders/order_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/animations/app_animations.dart';
import '../../../core/network/api_service.dart';
import '../../../core/utils/shipping_label_printer.dart';
import '../../../data/models/order_model.dart';
import '../../../data/providers/order_provider.dart';
import '../../widgets/common/print_label_button.dart';
import 'package:flutter_animate/flutter_animate.dart';

class OrderDetailScreen extends StatefulWidget {
  final int orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  OrderModel? _order;
  bool _loading = true;
  String? _error;
  String? _selectedStatus;
  bool _updatingStatus = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadOrder());
  }

  Future<void> _loadOrder() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final resp = await ApiService().getOrderById(widget.orderId);
      final data = resp.data['data'] ?? resp.data;
      setState(() {
        _order = OrderModel.fromJson(data);
        _selectedStatus = _order!.status;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _updateStatus() async {
    if (_selectedStatus == null || _selectedStatus == _order?.status) return;
    setState(() => _updatingStatus = true);
    try {
      await ApiService().updateOrderStatus(widget.orderId, _selectedStatus!);
      await _loadOrder();
      if (mounted) {
        context.read<OrderProvider>().fetchOrders();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Status berhasil diperbarui'),
              backgroundColor: AppTheme.successColor),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Gagal update: $e'),
              backgroundColor: AppTheme.errorColor),
        );
      }
    } finally {
      setState(() => _updatingStatus = false);
    }
  }

  void _showPrintDialog() {
    if (_order == null) return;
    final o = _order!;
    final labelData = buildLabelData(
      orderNumber: o.orderNumber,
      trackingNumber: o.trackingNumber ?? '',
      courier: 'JNE',
      courierService: 'REG',
      recipientName: o.customer?.name ?? '-',
      recipientPhone: o.customer?.phone ?? '-',
      recipientAddress: '-',
      recipientCity: '-',
      recipientProvince: '-',
      recipientPostalCode: '-',
      weight: 1.0,
      codAmount: o.paymentMethod == 'cod' ? o.totalAmount : 0,
      items: o.items
          .map((i) => LabelItem(
                name: i.productName,
                qty: i.quantity,
                price: i.unitPrice,
              ))
          .toList(),
      notes: o.notes,
    );
    PrintDialog.show(
      context,
      labelData: labelData,
      subtotal: o.subtotal,
      shippingCost: o.shippingAmount,
      discount: o.discountAmount,
      total: o.totalAmount,
      paymentMethod: o.paymentMethod ?? '-',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Animate(
      effects: const [
        FadeEffect(duration: Duration(milliseconds: 350)),
        SlideEffect(
            begin: Offset(0, 0.03),
            end: Offset.zero,
            duration: Duration(milliseconds: 350),
            curve: Curves.easeOutCubic),
      ],
      child: Scaffold(
        backgroundColor: AppTheme.bgLight,
        appBar: AppBar(
          title: Text(_order?.orderNumber ?? 'Detail Pesanan'),
          backgroundColor: AppTheme.surfaceLight,
          foregroundColor: AppTheme.textPrimary,
          elevation: 0,
          actions: [
            if (_order != null)
              IconButton(
                icon: const Icon(Icons.print_rounded),
                tooltip: 'Cetak Resi / Invoice',
                onPressed: _showPrintDialog,
              ),
            IconButton(
                icon: const Icon(Icons.refresh_rounded), onPressed: _loadOrder),
          ],
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? _buildError()
                : _buildBody(),
      ),
    );
  }

  Widget _buildError() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline,
                size: 48, color: AppTheme.errorColor),
            const SizedBox(height: 12),
            const Text('Gagal memuat pesanan',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(_error ?? '',
                style: const TextStyle(
                    color: AppTheme.textSecondary, fontSize: 12)),
            const SizedBox(height: 16),
            ElevatedButton(
                onPressed: _loadOrder, child: const Text('Coba Lagi')),
          ],
        ),
      );

  Widget _buildBody() {
    final o = _order!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
              flex: 3,
              child: Column(children: [
                _StatusCard(order: o),
                const SizedBox(height: 16),
                _ItemsCard(order: o),
                const SizedBox(height: 16),
                _PaymentCard(order: o),
              ])),
          const SizedBox(width: 20),
          Expanded(
              flex: 2,
              child: Column(children: [
                _CustomerCard(order: o),
                const SizedBox(height: 16),
                _ShippingCard(order: o),
                const SizedBox(height: 16),
                _UpdateStatusCard(
                  order: o,
                  selectedStatus: _selectedStatus,
                  updating: _updatingStatus,
                  onChanged: (v) => setState(() => _selectedStatus = v),
                  onSave: _updateStatus,
                ),
              ])),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// STATUS CARD
// ─────────────────────────────────────────────
class _StatusCard extends StatelessWidget {
  final OrderModel order;
  const _StatusCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final steps = ['Pending', 'Diproses', 'Dikirim', 'Selesai'];
    final currentStep = switch (order.status) {
      'pending' => 0,
      'processing' => 1,
      'shipped' => 2,
      'delivered' => 3,
      _ => 0,
    };
    return _Card(
      title: 'Status Pesanan',
      icon: Icons.local_shipping_outlined,
      child: Column(children: [
        Row(
          children: List.generate(steps.length * 2 - 1, (i) {
            if (i.isOdd) {
              final done = (i ~/ 2) < currentStep;
              return Expanded(
                  child: Container(
                      height: 3,
                      color: done
                          ? AppTheme.secondaryColor
                          : AppTheme.borderLight));
            }
            final idx = i ~/ 2;
            final done = idx <= currentStep;
            return _StepDot(
                label: steps[idx], active: idx == currentStep, done: done);
          }),
        ),
        const SizedBox(height: 16),
        Row(children: [
          _InfoChip(
              label: 'Tanggal',
              value: order.createdAt.length >= 10
                  ? order.createdAt.substring(0, 10)
                  : order.createdAt),
          const SizedBox(width: 16),
          _InfoChip(
              label: 'Pembayaran',
              value: order.paymentMethod?.toUpperCase() ?? '-'),
          const SizedBox(width: 16),
          _InfoChip(label: 'Total Item', value: '${order.items.length} item'),
        ]),
        if (order.status == 'cancelled') ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.errorColor.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.errorColor.withOpacity(0.2)),
            ),
            child: const Row(children: [
              Icon(Icons.cancel_outlined, size: 16, color: AppTheme.errorColor),
              SizedBox(width: 8),
              Text('Pesanan ini telah dibatalkan',
                  style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.errorColor,
                      fontWeight: FontWeight.w600)),
            ]),
          ),
        ],
      ]),
    );
  }
}

class _StepDot extends StatelessWidget {
  final String label;
  final bool active, done;
  const _StepDot(
      {required this.label, required this.active, required this.done});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done ? AppTheme.secondaryColor : AppTheme.bgLight,
          border: Border.all(
              color: done ? AppTheme.secondaryColor : AppTheme.borderLight,
              width: 2),
        ),
        child: done
            ? const Icon(Icons.check, size: 14, color: Colors.white)
            : active
                ? Center(
                    child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppTheme.secondaryColor)))
                : null,
      ),
      const SizedBox(height: 4),
      Text(label,
          style: TextStyle(
              fontSize: 10,
              fontWeight: active ? FontWeight.w700 : FontWeight.w400,
              color: done ? AppTheme.secondaryColor : AppTheme.textSecondary)),
    ]);
  }
}

// ─────────────────────────────────────────────
// ITEMS CARD — real dari API
// ─────────────────────────────────────────────
class _ItemsCard extends StatelessWidget {
  final OrderModel order;
  const _ItemsCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return _Card(
      title: 'Item Pesanan',
      icon: Icons.shopping_bag_outlined,
      child: Column(children: [
        if (order.items.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text('Tidak ada item',
                style: TextStyle(color: AppTheme.textSecondary)),
          )
        else
          ...order.items.map((item) => Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: const BoxDecoration(
                    border: Border(
                        bottom: BorderSide(color: AppTheme.borderLight))),
                child: Row(children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                        color: AppTheme.bgLight,
                        borderRadius: BorderRadius.circular(10)),
                    child: const Center(
                        child: Text('📦', style: TextStyle(fontSize: 22))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.productName,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600)),
                      if (item.productSku != null)
                        Text('SKU: ${item.productSku}',
                            style: const TextStyle(
                                fontSize: 11, color: AppTheme.textSecondary)),
                    ],
                  )),
                  Text('x${item.quantity}',
                      style: const TextStyle(
                          fontSize: 13, color: AppTheme.textSecondary)),
                  const SizedBox(width: 16),
                  Text('Rp ${_fmt(item.totalPrice)}',
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w700)),
                ]),
              )),
        const SizedBox(height: 12),
        _TotalRow('Subtotal', 'Rp ${_fmt(order.subtotal)}'),
        _TotalRow('Ongkir', 'Rp ${_fmt(order.shippingAmount)}'),
        if (order.discountAmount > 0)
          _TotalRow('Diskon', '-Rp ${_fmt(order.discountAmount)}'),
        if (order.taxAmount > 0)
          _TotalRow('Pajak', 'Rp ${_fmt(order.taxAmount)}'),
        const Divider(),
        _TotalRow('Total', 'Rp ${_fmt(order.totalAmount)}', isBold: true),
      ]),
    );
  }
}

// ─────────────────────────────────────────────
// PAYMENT CARD
// ─────────────────────────────────────────────
class _PaymentCard extends StatelessWidget {
  final OrderModel order;
  const _PaymentCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final isPaid = order.paymentStatus == 'paid';
    return _Card(
      title: 'Informasi Pembayaran',
      icon: Icons.payment_outlined,
      child: Column(children: [
        _Row('Metode', order.paymentMethod?.toUpperCase() ?? '-'),
        _Row('Status', order.paymentLabel,
            valueColor: isPaid ? AppTheme.successColor : AppTheme.warningColor),
        _Row(
            'Tanggal Bayar',
            isPaid
                ? ((order.shippedAt ?? order.createdAt).substring(0, 10))
                : '-'),
        _Row('Referensi', 'TRX-${order.orderNumber}', isLast: true),
      ]),
    );
  }
}

// ─────────────────────────────────────────────
// CUSTOMER CARD
// ─────────────────────────────────────────────
class _CustomerCard extends StatelessWidget {
  final OrderModel order;
  const _CustomerCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final c = order.customer;
    final name = c?.name ?? 'Pelanggan';
    return _Card(
      title: 'Informasi Pelanggan',
      icon: Icons.person_outline,
      child: Column(children: [
        Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [AppTheme.secondaryColor, Color(0xFF7C3AED)]),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
                child: Text(name[0].toUpperCase(),
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w800))),
          ),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w700)),
              if (c?.email != null)
                Text(c!.email!,
                    style: const TextStyle(
                        fontSize: 11, color: AppTheme.textSecondary)),
            ],
          )),
        ]),
        const SizedBox(height: 12),
        const Divider(),
        const SizedBox(height: 8),
        _Row('Telepon', c?.phone ?? '-', isLast: true),
      ]),
    );
  }
}

// ─────────────────────────────────────────────
// SHIPPING CARD
// ─────────────────────────────────────────────
class _ShippingCard extends StatelessWidget {
  final OrderModel order;
  const _ShippingCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return _Card(
      title: 'Informasi Pengiriman',
      icon: Icons.location_on_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Row(
              'No. Resi',
              order.trackingNumber?.isNotEmpty == true
                  ? order.trackingNumber!
                  : '-'),
          if (order.shippedAt != null)
            _Row(
                'Tgl Dikirim',
                order.shippedAt!.length >= 10
                    ? order.shippedAt!.substring(0, 10)
                    : order.shippedAt!),
          if (order.deliveredAt != null)
            _Row(
                'Tgl Sampai',
                order.deliveredAt!.length >= 10
                    ? order.deliveredAt!.substring(0, 10)
                    : order.deliveredAt!),
          if (order.notes != null && order.notes!.isNotEmpty) ...[
            const Divider(),
            const Text('Catatan',
                style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
            const SizedBox(height: 4),
            Text(order.notes!,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w500, height: 1.5)),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// UPDATE STATUS CARD
// ─────────────────────────────────────────────
class _UpdateStatusCard extends StatelessWidget {
  final OrderModel order;
  final String? selectedStatus;
  final bool updating;
  final ValueChanged<String?> onChanged;
  final VoidCallback onSave;
  const _UpdateStatusCard({
    required this.order,
    required this.selectedStatus,
    required this.updating,
    required this.onChanged,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final canUpdate = selectedStatus != null && selectedStatus != order.status;
    return _Card(
      title: 'Update Status',
      icon: Icons.edit_outlined,
      child: Column(children: [
        DropdownButtonFormField<String>(
          value: selectedStatus,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
          items: const [
            DropdownMenuItem(value: 'pending', child: Text('Pending')),
            DropdownMenuItem(value: 'processing', child: Text('Diproses')),
            DropdownMenuItem(value: 'shipped', child: Text('Dikirim')),
            DropdownMenuItem(value: 'delivered', child: Text('Selesai')),
            DropdownMenuItem(value: 'cancelled', child: Text('Dibatalkan')),
            DropdownMenuItem(value: 'refunded', child: Text('Refund')),
          ],
          onChanged: onChanged,
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  canUpdate ? AppTheme.secondaryColor : AppTheme.borderLight,
              foregroundColor: Colors.white,
            ),
            onPressed: canUpdate && !updating ? onSave : null,
            child: updating
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : const Text('Simpan Perubahan'),
          ),
        ),
      ]),
    );
  }
}

// ─────────────────────────────────────────────
// SHARED WIDGETS
// ─────────────────────────────────────────────
class _Card extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  const _Card({required this.title, required this.icon, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, size: 16, color: AppTheme.secondaryColor),
          const SizedBox(width: 8),
          Text(title,
              style:
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 16),
        child,
      ]),
    );
  }
}

class _Row extends StatelessWidget {
  final String label, value;
  final bool isLast;
  final Color? valueColor;
  const _Row(this.label, this.value, {this.isLast = false, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
      child: Row(children: [
        SizedBox(
            width: 110,
            child: Text(label,
                style: const TextStyle(
                    fontSize: 12, color: AppTheme.textSecondary))),
        Expanded(
            child: Text(value,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: valueColor))),
      ]),
    );
  }
}

class _TotalRow extends StatelessWidget {
  final String label, value;
  final bool isBold;
  const _TotalRow(this.label, this.value, {this.isBold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: isBold ? FontWeight.w800 : FontWeight.w400,
                  color:
                      isBold ? AppTheme.textPrimary : AppTheme.textSecondary)),
          Text(value,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
                  color:
                      isBold ? AppTheme.secondaryColor : AppTheme.textPrimary)),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label, value;
  const _InfoChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style:
                const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
        Text(value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
      ],
    );
  }
}

String _fmt(double v) {
  final s = v.toInt().toString();
  final b = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return b.toString();
}
