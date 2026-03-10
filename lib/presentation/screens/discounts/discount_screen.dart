// Lokasi: flutter_app/lib/presentation/screens/discounts/discount_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/providers/discount_provider.dart';
import '../../../data/models/discount_model.dart';

// ════════════════════════════════════════════════════════════════════════════
// MODELS
// ════════════════════════════════════════════════════════════════════════════
enum DiscountType { percentage, fixed, freeShipping, buyXgetY }

class _Discount {
  final int id;
  final String code, name, description;
  final DiscountType type;
  final double value, minOrder, maxDiscount;
  final int used, quota;
  final String startDate, endDate, status;
  final bool isFlashSale;
  const _Discount({
    required this.id,
    required this.code,
    required this.name,
    required this.description,
    required this.type,
    required this.value,
    required this.minOrder,
    required this.maxDiscount,
    required this.used,
    required this.quota,
    required this.startDate,
    required this.endDate,
    required this.status,
    this.isFlashSale = false,
  });
  double get usagePercent => quota > 0 ? used / quota : 0;
  bool get isExpired => status == 'expired';
  bool get isFull => used >= quota;
}

final _discounts = [
  const _Discount(
      id: 1,
      code: 'HEMAT10',
      name: 'Diskon 10%',
      description: 'Diskon 10% untuk semua produk',
      type: DiscountType.percentage,
      value: 10,
      minOrder: 100000,
      maxDiscount: 50000,
      used: 234,
      quota: 500,
      startDate: '01 Mar 2026',
      endDate: '31 Mar 2026',
      status: 'active'),
  const _Discount(
      id: 2,
      code: 'FLASH50',
      name: 'Flash Sale 50%',
      description: 'Flash sale khusus akhir pekan',
      type: DiscountType.percentage,
      value: 50,
      minOrder: 200000,
      maxDiscount: 150000,
      used: 98,
      quota: 100,
      startDate: '06 Mar 2026',
      endDate: '07 Mar 2026',
      status: 'active',
      isFlashSale: true),
  const _Discount(
      id: 3,
      code: 'GRATIS50K',
      name: 'Potongan Rp 50.000',
      description: 'Potongan langsung Rp 50.000',
      type: DiscountType.fixed,
      value: 50000,
      minOrder: 300000,
      maxDiscount: 50000,
      used: 67,
      quota: 200,
      startDate: '01 Mar 2026',
      endDate: '15 Mar 2026',
      status: 'active'),
  const _Discount(
      id: 4,
      code: 'ONGKIR',
      name: 'Gratis Ongkir',
      description: 'Gratis ongkos kirim semua kurir',
      type: DiscountType.freeShipping,
      value: 0,
      minOrder: 150000,
      maxDiscount: 30000,
      used: 412,
      quota: 1000,
      startDate: '01 Mar 2026',
      endDate: '31 Mar 2026',
      status: 'active'),
  const _Discount(
      id: 5,
      code: 'BELI2',
      name: 'Beli 2 Gratis 1',
      description: 'Beli 2 produk, gratis 1 produk',
      type: DiscountType.buyXgetY,
      value: 1,
      minOrder: 0,
      maxDiscount: 0,
      used: 45,
      quota: 100,
      startDate: '05 Mar 2026',
      endDate: '10 Mar 2026',
      status: 'active'),
  const _Discount(
      id: 6,
      code: 'LEBARAN30',
      name: 'Diskon Lebaran',
      description: 'Promo spesial hari raya 30%',
      type: DiscountType.percentage,
      value: 30,
      minOrder: 500000,
      maxDiscount: 200000,
      used: 0,
      quota: 300,
      startDate: '28 Mar 2026',
      endDate: '05 Apr 2026',
      status: 'scheduled'),
  const _Discount(
      id: 7,
      code: 'NEWUSER20',
      name: 'New User 20%',
      description: 'Khusus pengguna baru 20% off',
      type: DiscountType.percentage,
      value: 20,
      minOrder: 50000,
      maxDiscount: 80000,
      used: 500,
      quota: 500,
      startDate: '01 Jan 2026',
      endDate: '28 Feb 2026',
      status: 'expired'),
];

// ════════════════════════════════════════════════════════════════════════════
// SCREEN
// ════════════════════════════════════════════════════════════════════════════
class DiscountScreen extends StatefulWidget {
  const DiscountScreen({super.key});
  @override
  State<DiscountScreen> createState() => _DiscountScreenState();
}

class _DiscountScreenState extends State<DiscountScreen> {
  bool _loading = true;
  String _filter = 'Semua';

  // ⚠️ context.watch HANYA boleh di build() — getter ini terima parameter
  List<_Discount> _getFiltered(List<DiscountModel> apiList) {
    final source = apiList.isEmpty
        ? _discounts
        : apiList
            .map((d) => _Discount(
                  id: d.id,
                  code: d.code,
                  name: d.name,
                  description: d.description ?? '',
                  type: _mapType(d.type),
                  value: d.value,
                  minOrder: d.minOrder,
                  maxDiscount: d.maxDiscount,
                  used: d.usedCount,
                  quota: 0,
                  startDate: d.startDate,
                  endDate: d.endDate,
                  status: d.status,
                  isFlashSale: d.type == 'flash_sale',
                ))
            .toList();

    return source.where((d) {
      if (_filter == 'Semua') return true;
      if (_filter == 'Aktif') return d.status == 'active';
      if (_filter == 'Terjadwal') return d.status == 'scheduled';
      if (_filter == 'Berakhir') return d.status == 'expired';
      if (_filter == 'Flash Sale') return d.isFlashSale;
      return true;
    }).toList();
  }

  DiscountType _mapType(String? t) => switch (t) {
        'percentage' => DiscountType.percentage,
        'fixed' => DiscountType.fixed,
        'free_shipping' => DiscountType.freeShipping,
        'buy_x_get_y' => DiscountType.buyXgetY,
        _ => DiscountType.percentage,
      };

  int get _totalUsed => _discounts.fold(0, (s, d) => s + d.used);

  int _getActiveCount(List<DiscountModel> apiList) => apiList.isEmpty
      ? _discounts.where((d) => d.status == 'active').length
      : apiList.where((d) => d.status == 'active').length;

  int _getFlashCount(List<DiscountModel> apiList) => apiList.isEmpty
      ? _discounts.where((d) => d.isFlashSale).length
      : apiList.where((d) => d.type == 'flash_sale').length;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadDiscounts());
  }

  Future<void> _loadDiscounts() async {
    setState(() => _loading = true);
    try {
      await context.read<DiscountProvider>().fetchDiscounts();
    } catch (_) {}
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final apiList = context.watch<DiscountProvider>().discounts;
    final filtered = _getFiltered(apiList);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 20),
          _buildSummary(apiList),
          const SizedBox(height: 20),
          _buildFilterBar(),
          const SizedBox(height: 12),
          ...filtered.map(_buildDiscountCard),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Diskon & Voucher',
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary)),
              Text('Kelola promo, kode voucher, dan flash sale',
                  style:
                      TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
            ],
          ),
        ),
        ElevatedButton.icon(
          icon: const Icon(Icons.bolt_rounded, size: 16),
          label: const Text('Flash Sale'),
          style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6F00),
              foregroundColor: Colors.white),
          onPressed: () => _showCreateDialog(isFlash: true),
        ),
        const SizedBox(width: 10),
        ElevatedButton.icon(
          icon: const Icon(Icons.add_rounded, size: 16),
          label: const Text('Buat Voucher'),
          style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.secondaryColor,
              foregroundColor: Colors.white),
          onPressed: () => _showCreateDialog(),
        ),
      ],
    );
  }

  Widget _buildSummary(List<DiscountModel> apiList) {
    return Row(
      children: [
        _statCard('Total Voucher', '${_discounts.length}',
            Icons.local_offer_rounded, AppTheme.secondaryColor),
        const SizedBox(width: 12),
        _statCard('Aktif', '${_getActiveCount(apiList)}',
            Icons.check_circle_rounded, AppTheme.successColor),
        const SizedBox(width: 12),
        _statCard('Flash Sale', '${_getFlashCount(apiList)}',
            Icons.bolt_rounded, const Color(0xFFFF6F00)),
        const SizedBox(width: 12),
        _statCard('Total Dipakai', '$_totalUsed×', Icons.people_rounded,
            AppTheme.infoColor),
      ],
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.borderLight),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 6,
                offset: const Offset(0, 2))
          ],
        ),
        child: Row(
          children: [
            Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, color: color, size: 20)),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 11, color: AppTheme.textSecondary)),
                Text(value,
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: color)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterBar() {
    return Row(
      children:
          ['Semua', 'Aktif', 'Flash Sale', 'Terjadwal', 'Berakhir'].map((f) {
        final isActive = _filter == f;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: GestureDetector(
            onTap: () => setState(() => _filter = f),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: isActive ? AppTheme.secondaryColor : Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: isActive
                        ? AppTheme.secondaryColor
                        : AppTheme.borderLight),
              ),
              child: Text(f,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isActive ? Colors.white : AppTheme.textSecondary)),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDiscountCard(_Discount d) {
    final statusColor = d.status == 'active'
        ? AppTheme.successColor
        : d.status == 'scheduled'
            ? AppTheme.infoColor
            : AppTheme.textMuted;
    final typeIcon = switch (d.type) {
      DiscountType.percentage => Icons.percent_rounded,
      DiscountType.fixed => Icons.money_off_rounded,
      DiscountType.freeShipping => Icons.local_shipping_rounded,
      DiscountType.buyXgetY => Icons.card_giftcard_rounded,
    };
    final typeColor = switch (d.type) {
      DiscountType.percentage => AppTheme.secondaryColor,
      DiscountType.fixed => AppTheme.successColor,
      DiscountType.freeShipping => AppTheme.infoColor,
      DiscountType.buyXgetY => const Color(0xFFE91E63),
    };
    final valueText = switch (d.type) {
      DiscountType.percentage => '${d.value.toInt()}% OFF',
      DiscountType.fixed => 'Rp ${(d.value / 1000).toInt()}rb OFF',
      DiscountType.freeShipping => 'FREE ONGKIR',
      DiscountType.buyXgetY => 'BELI 2 GRATIS 1',
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: d.isFlashSale
                ? const Color(0xFFFF6F00).withOpacity(0.4)
                : AppTheme.borderLight,
            width: d.isFlashSale ? 1.5 : 1),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        children: [
          // Top row
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Icon
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                      color: typeColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12)),
                  child: Icon(typeIcon, color: typeColor, size: 26),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(d.name,
                              style: const TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w700)),
                          const SizedBox(width: 8),
                          if (d.isFlashSale)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                  color: const Color(0xFFFF6F00),
                                  borderRadius: BorderRadius.circular(4)),
                              child: const Row(
                                children: [
                                  Icon(Icons.bolt_rounded,
                                      size: 10, color: Colors.white),
                                  Text('FLASH SALE',
                                      style: TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white)),
                                ],
                              ),
                            ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6)),
                            child: Text(
                                d.status == 'active'
                                    ? 'Aktif'
                                    : d.status == 'scheduled'
                                        ? 'Terjadwal'
                                        : 'Berakhir',
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: statusColor)),
                          ),
                        ],
                      ),
                      Text(d.description,
                          style: const TextStyle(
                              fontSize: 12, color: AppTheme.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Code & value
          Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: typeColor.withOpacity(0.04),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: typeColor.withOpacity(0.15)),
            ),
            child: Row(
              children: [
                // Code
                Expanded(
                  child: Row(
                    children: [
                      Text(d.code,
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: typeColor,
                              letterSpacing: 2,
                              fontFamily: 'monospace')),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: d.code));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Kode disalin!'),
                                duration: Duration(seconds: 1),
                                behavior: SnackBarBehavior.floating),
                          );
                        },
                        child: const Icon(Icons.copy_rounded,
                            size: 14, color: AppTheme.textMuted),
                      ),
                    ],
                  ),
                ),
                // Value badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                      color: typeColor, borderRadius: BorderRadius.circular(8)),
                  child: Text(valueText,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Colors.white)),
                ),
              ],
            ),
          ),
          // Progress & info
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                        child: Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded,
                            size: 12, color: AppTheme.textMuted),
                        const SizedBox(width: 4),
                        Text('${d.startDate} – ${d.endDate}',
                            style: const TextStyle(
                                fontSize: 11, color: AppTheme.textMuted)),
                      ],
                    )),
                    if (d.minOrder > 0) ...[
                      const Icon(Icons.shopping_cart_rounded,
                          size: 12, color: AppTheme.textMuted),
                      const SizedBox(width: 4),
                      Text('Min. Rp ${(d.minOrder / 1000).toInt()}rb',
                          style: const TextStyle(
                              fontSize: 11, color: AppTheme.textMuted)),
                      const SizedBox(width: 12),
                    ],
                    Text('${d.used} / ${d.quota} dipakai',
                        style: const TextStyle(
                            fontSize: 11, color: AppTheme.textMuted)),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: d.usagePercent,
                          backgroundColor: AppTheme.borderLight,
                          valueColor: AlwaysStoppedAnimation(
                              d.usagePercent > 0.9
                                  ? AppTheme.errorColor
                                  : typeColor),
                          minHeight: 5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('${(d.usagePercent * 100).toInt()}%',
                        style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textSecondary)),
                    const SizedBox(width: 12),
                    // Edit & delete
                    GestureDetector(
                      onTap: () {},
                      child: const Icon(Icons.edit_outlined,
                          size: 16, color: AppTheme.textSecondary),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {},
                      child: const Icon(Icons.delete_outline,
                          size: 16, color: AppTheme.errorColor),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showCreateDialog({bool isFlash = false}) {
    final codeCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final valueCtrl = TextEditingController();
    final quotaCtrl = TextEditingController();
    String type = 'percentage';

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              if (isFlash)
                const Icon(Icons.bolt_rounded, color: Color(0xFFFF6F00)),
              if (isFlash) const SizedBox(width: 8),
              Text(isFlash ? 'Buat Flash Sale' : 'Buat Voucher Baru'),
            ],
          ),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Tipe
                Row(
                  children: [
                    ['percentage', 'Persen %', AppTheme.secondaryColor],
                    ['fixed', 'Nominal Rp', AppTheme.successColor],
                    ['freeship', 'Gratis Ongkir', AppTheme.infoColor],
                  ].map((t) {
                    final isActive = type == t[0];
                    return Expanded(
                        child: Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: GestureDetector(
                        onTap: () => setS(() => type = t[0] as String),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: isActive
                                ? (t[2] as Color).withOpacity(0.1)
                                : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: isActive
                                    ? t[2] as Color
                                    : Colors.transparent),
                          ),
                          child: Text(t[1] as String,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: isActive
                                      ? t[2] as Color
                                      : AppTheme.textSecondary)),
                        ),
                      ),
                    ));
                  }).toList(),
                ),
                const SizedBox(height: 14),
                _field(nameCtrl, 'Nama Voucher', 'Contoh: Diskon Akhir Tahun'),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: _field(codeCtrl, 'Kode Voucher', 'KODE123')),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _field(
                          valueCtrl,
                          type == 'percentage' ? 'Nilai (%)' : 'Nilai (Rp)',
                          '0',
                          keyboard: TextInputType.number)),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                      child: _field(quotaCtrl, 'Kuota', '100',
                          keyboard: TextInputType.number)),
                  const SizedBox(width: 10),
                  const Expanded(
                      child: _DatePickerField(label: 'Tanggal Mulai')),
                  const SizedBox(width: 10),
                  const Expanded(
                      child: _DatePickerField(label: 'Tanggal Akhir')),
                ]),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isFlash ? const Color(0xFFFF6F00) : AppTheme.secondaryColor,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(context),
              child: Text(isFlash ? 'Buat Flash Sale' : 'Simpan Voucher'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController ctrl, String label, String hint,
      {TextInputType? keyboard}) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboard,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      style: const TextStyle(fontSize: 13),
    );
  }
}

class _DatePickerField extends StatefulWidget {
  final String label;
  final ValueChanged<DateTime?>? onDateSelected;
  const _DatePickerField({required this.label, this.onDateSelected});

  @override
  State<_DatePickerField> createState() => _DatePickerFieldState();
}

class _DatePickerFieldState extends State<_DatePickerField> {
  DateTime? _selected;

  @override
  Widget build(BuildContext context) {
    return TextField(
      readOnly: true,
      controller: TextEditingController(
        text: _selected != null
            ? '${_selected!.day.toString().padLeft(2, '0')}/'
                '${_selected!.month.toString().padLeft(2, '0')}/'
                '${_selected!.year}'
            : '',
      ),
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: _selected ?? DateTime.now(),
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 365)),
        );
        if (picked != null) {
          setState(() => _selected = picked);
          widget.onDateSelected?.call(picked);
        }
      },
      decoration: InputDecoration(
        labelText: widget.label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        suffixIcon: const Icon(Icons.calendar_today_rounded, size: 14),
      ),
      style: const TextStyle(fontSize: 12),
    );
  }
}
