// lib/presentation/screens/finance/payment_screen.dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';

// ════════════════════════════════════════════════════════════════════════════
// PAYMENT SCREEN — Multi-metode dengan countdown timer 5 menit
// ════════════════════════════════════════════════════════════════════════════
class PaymentScreen extends StatefulWidget {
  final String orderId;
  final double amount;
  final String customerName;

  const PaymentScreen({
    super.key,
    required this.orderId,
    required this.amount,
    required this.customerName,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen>
    with TickerProviderStateMixin {
  // ── State ─────────────────────────────────────────────────────────────────
  _PaymentMethod? _selectedMethod;
  _PaymentStep _step = _PaymentStep.selectMethod;
  Timer? _countdownTimer;
  int _secondsLeft = 300; // 5 menit
  bool _isExpired = false;
  bool _isLoading = false;
  String _paymentCode = '';
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  final _currencyFmt =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  // ── Metode Pembayaran ─────────────────────────────────────────────────────
  final List<_PaymentMethodGroup> _methodGroups = [
    _PaymentMethodGroup(
      label: 'Transfer Bank',
      icon: Icons.account_balance_rounded,
      color: Color(0xFF1565C0),
      methods: [
        _PaymentMethod('BCA', 'Transfer Bank', 'BCA', '1234567890',
            Color(0xFF1565C0), 'assets/icons/ic_bca.svg', 0),
        _PaymentMethod('BRI', 'Transfer Bank', 'BRI', '0987654321',
            Color(0xFF003087), 'assets/icons/ic_bri.svg', 0),
        _PaymentMethod('BNI', 'Transfer Bank', 'BNI', '1122334455',
            Color(0xFF006A4E), 'assets/icons/ic_bni.svg', 0),
        _PaymentMethod('Mandiri', 'Transfer Bank', 'Mandiri', '5566778899',
            Color(0xFF003366), 'assets/icons/ic_mandiri.svg', 0),
        _PaymentMethod('BSI', 'Transfer Bank', 'BSI', '7788990011',
            Color(0xFF4CAF50), 'assets/icons/ic_bsi.svg', 0),
      ],
    ),
    _PaymentMethodGroup(
      label: 'QRIS',
      icon: Icons.qr_code_2_rounded,
      color: Color(0xFF6A0DAD),
      methods: [
        _PaymentMethod(
            'QRIS Universal', 'QRIS', 'QRIS', '', Color(0xFF6A0DAD), '', 0),
      ],
    ),
    _PaymentMethodGroup(
      label: 'Dompet Digital',
      icon: Icons.wallet_rounded,
      color: Color(0xFF00897B),
      methods: [
        _PaymentMethod(
            'GoPay', 'E-Wallet', 'GoPay', '', Color(0xFF00AA13), '', 1500),
        _PaymentMethod(
            'OVO', 'E-Wallet', 'OVO', '', Color(0xFF4C3494), '', 1500),
        _PaymentMethod(
            'Dana', 'E-Wallet', 'Dana', '', Color(0xFF118EEA), '', 1000),
        _PaymentMethod('ShopeePay', 'E-Wallet', 'ShopeePay', '',
            Color(0xFFEE4D2D), '', 1000),
        _PaymentMethod(
            'LinkAja', 'E-Wallet', 'LinkAja', '', Color(0xFFE82529), '', 1000),
      ],
    ),
    _PaymentMethodGroup(
      label: 'Kartu Kredit / Debit',
      icon: Icons.credit_card_rounded,
      color: Color(0xFFD84315),
      methods: [
        _PaymentMethod('Visa / Mastercard', 'Kartu Kredit', 'Card', '',
            Color(0xFF1A237E), '', 2000),
        _PaymentMethod(
            'JCB', 'Kartu Kredit', 'JCB', '', Color(0xFF0D47A1), '', 2000),
      ],
    ),
    _PaymentMethodGroup(
      label: 'Virtual Account',
      icon: Icons.receipt_rounded,
      color: Color(0xFF00838F),
      methods: [
        _PaymentMethod('VA BCA', 'Virtual Account', 'VA BCA', '',
            Color(0xFF1565C0), '', 0),
        _PaymentMethod('VA BRI', 'Virtual Account', 'VA BRI', '',
            Color(0xFF003087), '', 0),
        _PaymentMethod('VA BNI', 'Virtual Account', 'VA BNI', '',
            Color(0xFF006A4E), '', 0),
        _PaymentMethod('VA Mandiri', 'Virtual Account', 'VA Mandiri', '',
            Color(0xFF003366), '', 0),
        _PaymentMethod('VA Permata', 'Virtual Account', 'VA Permata', '',
            Color(0xFF880E4F), '', 0),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _pulseCtrl.dispose();
    super.dispose();
  }

  // ── Timer ─────────────────────────────────────────────────────────────────
  void _startCountdown() {
    _secondsLeft = 300;
    _isExpired = false;
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() {
        if (_secondsLeft > 0) {
          _secondsLeft--;
        } else {
          _isExpired = true;
          t.cancel();
          _onPaymentExpired();
        }
      });
    });
  }

  void _onPaymentExpired() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppTheme.errorColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.timer_off_rounded,
                  color: AppTheme.errorColor, size: 32),
            ),
            const SizedBox(height: 16),
            const Text('Waktu Pembayaran Habis',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Text(
              'Kode pembayaran sudah kedaluwarsa.\nSilakan pilih metode pembayaran lagi.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  _step = _PaymentStep.selectMethod;
                  _selectedMethod = null;
                  _paymentCode = '';
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.secondaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Pilih Metode Lagi'),
            ),
          ),
        ],
      ),
    );
  }

  // ── Generate kode pembayaran ───────────────────────────────────────────────
  String _generateCode(String type) {
    final rand = Random();
    switch (type) {
      case 'Virtual Account':
        return List.generate(16, (_) => rand.nextInt(10)).join();
      case 'Transfer Bank':
        return _selectedMethod?.accountNumber ?? '1234567890';
      default:
        return List.generate(12, (_) => rand.nextInt(10)).join();
    }
  }

  Future<void> _proceedPayment() async {
    if (_selectedMethod == null) return;
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 800));
    setState(() {
      _isLoading = false;
      _paymentCode = _generateCode(_selectedMethod!.type);
      _step = _selectedMethod!.type == 'QRIS'
          ? _PaymentStep.qris
          : _PaymentStep.paymentCode;
    });
    _startCountdown();
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon:
              const Icon(Icons.arrow_back_rounded, color: AppTheme.textPrimary),
          onPressed: () {
            if (_step != _PaymentStep.selectMethod) {
              setState(() {
                _step = _PaymentStep.selectMethod;
                _countdownTimer?.cancel();
              });
            } else {
              Navigator.pop(context);
            }
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Pembayaran',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary)),
            Text(widget.orderId,
                style:
                    const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: AppTheme.borderLight),
        ),
      ),
      body: Column(
        children: [
          // Order summary strip
          _buildOrderSummaryStrip(),
          // Step indicator
          _buildStepIndicator(),
          // Content
          Expanded(
            child: _step == _PaymentStep.selectMethod
                ? _buildSelectMethodStep()
                : _step == _PaymentStep.qris
                    ? _buildQrisStep()
                    : _buildPaymentCodeStep(),
          ),
        ],
      ),
      bottomNavigationBar:
          _step == _PaymentStep.selectMethod ? _buildBottomBar() : null,
    );
  }

  // ── Order Summary Strip ───────────────────────────────────────────────────
  Widget _buildOrderSummaryStrip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      color: AppTheme.secondaryColor.withOpacity(0.06),
      child: Row(
        children: [
          const Icon(Icons.shopping_bag_outlined,
              size: 16, color: AppTheme.secondaryColor),
          const SizedBox(width: 8),
          Text('${widget.customerName} · ${widget.orderId}',
              style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.w500)),
          const Spacer(),
          Text(_currencyFmt.format(widget.amount),
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.secondaryColor)),
        ],
      ),
    );
  }

  // ── Step Indicator ────────────────────────────────────────────────────────
  Widget _buildStepIndicator() {
    final steps = ['Pilih Metode', 'Bayar', 'Selesai'];
    final current = _step == _PaymentStep.selectMethod ? 0 : 1;
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: steps.asMap().entries.map((e) {
          final i = e.key;
          final label = e.value;
          final isActive = i == current;
          final isDone = i < current;
          return Row(
            children: [
              if (i > 0)
                Container(
                    width: 40,
                    height: 1.5,
                    color: isDone
                        ? AppTheme.secondaryColor
                        : AppTheme.borderLight),
              Column(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: isActive
                          ? AppTheme.secondaryColor
                          : isDone
                              ? AppTheme.secondaryColor.withOpacity(0.2)
                              : AppTheme.borderLight,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: isDone
                          ? const Icon(Icons.check_rounded,
                              size: 14, color: AppTheme.secondaryColor)
                          : Text('${i + 1}',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isActive
                                      ? Colors.white
                                      : AppTheme.textMuted)),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(label,
                      style: TextStyle(
                          fontSize: 10,
                          fontWeight:
                              isActive ? FontWeight.w600 : FontWeight.w400,
                          color: isActive
                              ? AppTheme.secondaryColor
                              : AppTheme.textMuted)),
                ],
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════════════════
  // STEP 1 — Pilih Metode
  // ════════════════════════════════════════════════════════════════════════════
  Widget _buildSelectMethodStep() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _methodGroups.length,
      itemBuilder: (_, i) => _buildMethodGroup(_methodGroups[i]),
    );
  }

  Widget _buildMethodGroup(_PaymentMethodGroup group) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 8, left: 4),
          child: Row(
            children: [
              Icon(group.icon, size: 16, color: group.color),
              const SizedBox(width: 8),
              Text(group.label,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: group.color)),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.borderLight),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 6,
                  offset: const Offset(0, 2)),
            ],
          ),
          child: Column(
            children: group.methods.asMap().entries.map((e) {
              final i = e.key;
              final method = e.value;
              final isLast = i == group.methods.length - 1;
              final isSelected = _selectedMethod?.name == method.name;
              return GestureDetector(
                onTap: () => setState(() => _selectedMethod = method),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.secondaryColor.withOpacity(0.05)
                        : Colors.transparent,
                    borderRadius: isLast
                        ? const BorderRadius.vertical(
                            bottom: Radius.circular(12))
                        : BorderRadius.zero,
                    border: !isLast
                        ? const Border(
                            bottom: BorderSide(
                                color: Color(0xFFF1F5F9), width: 0.8))
                        : null,
                  ),
                  child: Row(
                    children: [
                      // Method icon/logo
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: method.color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            _methodEmoji(method.name),
                            style: const TextStyle(fontSize: 18),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(method.name,
                                style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected
                                        ? AppTheme.secondaryColor
                                        : AppTheme.textPrimary)),
                            Text(method.type,
                                style: const TextStyle(
                                    fontSize: 11, color: AppTheme.textMuted)),
                          ],
                        ),
                      ),
                      // Fee badge
                      if (method.fee > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF8E1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Fee ${_currencyFmt.format(method.fee)}',
                            style: const TextStyle(
                                fontSize: 10,
                                color: Color(0xFFE65100),
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      const SizedBox(width: 8),
                      // Radio
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.secondaryColor
                                : AppTheme.borderLight,
                            width: 2,
                          ),
                          color: isSelected
                              ? AppTheme.secondaryColor
                              : Colors.transparent,
                        ),
                        child: isSelected
                            ? const Icon(Icons.check_rounded,
                                size: 12, color: Colors.white)
                            : null,
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  // ── Bottom Bar (Bayar Sekarang) ────────────────────────────────────────────
  Widget _buildBottomBar() {
    final totalAmount = widget.amount + (_selectedMethod?.fee ?? 0);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppTheme.borderLight)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, -3)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Detail harga
          if (_selectedMethod != null) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total Pesanan',
                    style:
                        TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                Text(_currencyFmt.format(widget.amount),
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w500)),
              ],
            ),
            if (_selectedMethod!.fee > 0) ...[
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Biaya Layanan',
                      style: TextStyle(
                          fontSize: 12, color: AppTheme.textSecondary)),
                  Text(_currencyFmt.format(_selectedMethod!.fee),
                      style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFE65100),
                          fontWeight: FontWeight.w500)),
                ],
              ),
            ],
            const Divider(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total Bayar',
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                Text(_currencyFmt.format(totalAmount),
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.secondaryColor)),
              ],
            ),
            const SizedBox(height: 12),
          ],
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _selectedMethod == null ? null : _proceedPayment,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.secondaryColor,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppTheme.borderLight,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : Text(
                      _selectedMethod == null
                          ? 'Pilih Metode Pembayaran'
                          : 'Bayar dengan ${_selectedMethod!.name}',
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(height: 6),
          const Text('🔒 Pembayaran diamankan dengan enkripsi SSL',
              style: TextStyle(fontSize: 10, color: AppTheme.textMuted)),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════════════════
  // STEP 2A — QRIS
  // ════════════════════════════════════════════════════════════════════════════
  Widget _buildQrisStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _buildCountdownCard(),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.borderLight),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 3)),
              ],
            ),
            child: Column(
              children: [
                const Text('Scan QRIS untuk Membayar',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary)),
                const SizedBox(height: 4),
                const Text('Gunakan aplikasi apapun yang mendukung QRIS',
                    style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                const SizedBox(height: 24),
                // QR Code placeholder
                ScaleTransition(
                  scale: _pulseAnim,
                  child: Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: _isExpired
                              ? AppTheme.errorColor
                              : const Color(0xFF6A0DAD),
                          width: 3),
                      boxShadow: [
                        BoxShadow(
                            color: const Color(0xFF6A0DAD).withOpacity(0.15),
                            blurRadius: 20,
                            spreadRadius: 2),
                      ],
                    ),
                    child: _isExpired
                        ? const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.qr_code_rounded,
                                    size: 60, color: AppTheme.errorColor),
                                SizedBox(height: 8),
                                Text('QR Kedaluwarsa',
                                    style: TextStyle(
                                        color: AppTheme.errorColor,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13)),
                              ],
                            ),
                          )
                        : Padding(
                            padding: const EdgeInsets.all(12),
                            child: _buildFakeQR(),
                          ),
                  ),
                ),
                const SizedBox(height: 20),
                // Total
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6A0DAD).withOpacity(0.06),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      const Text('Total Pembayaran',
                          style: TextStyle(
                              fontSize: 12, color: AppTheme.textSecondary)),
                      const SizedBox(height: 4),
                      Text(_currencyFmt.format(widget.amount),
                          style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF6A0DAD))),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Supported apps
                const Text('Didukung oleh:',
                    style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    'GoPay',
                    'OVO',
                    'Dana',
                    'ShopeePay',
                    'LinkAja',
                    'BCA',
                    'BRI',
                    'BNI',
                    'Mandiri',
                    'BSI'
                  ]
                      .map((app) => Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(app,
                                style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.textSecondary)),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 20),
                // Refresh QR
                if (_isExpired)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => setState(() {
                        _step = _PaymentStep.selectMethod;
                        _selectedMethod = null;
                      }),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Generate QR Baru'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.secondaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                if (!_isExpired)
                  OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.download_rounded, size: 16),
                    label: const Text('Simpan QR Code'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF6A0DAD),
                      side: const BorderSide(color: Color(0xFF6A0DAD)),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildPaymentSteps([
            'Buka aplikasi e-wallet atau mobile banking',
            'Pilih menu Scan QR / QRIS',
            'Scan kode QR di atas',
            'Konfirmasi jumlah pembayaran',
            'Selesaikan pembayaran'
          ]),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════════════════
  // STEP 2B — Transfer / VA / E-Wallet Code
  // ════════════════════════════════════════════════════════════════════════════
  Widget _buildPaymentCodeStep() {
    final m = _selectedMethod!;
    final isVA = m.type == 'Virtual Account';
    final isEwallet = m.type == 'E-Wallet';
    final isTransfer = m.type == 'Transfer Bank';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _buildCountdownCard(),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.borderLight),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 3)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: m.color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(_methodEmoji(m.name),
                            style: const TextStyle(fontSize: 24)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Bayar via ${m.name}',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: m.color)),
                        Text(m.type,
                            style: const TextStyle(
                                fontSize: 12, color: AppTheme.textMuted)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Divider(color: AppTheme.borderLight),
                const SizedBox(height: 16),

                // Nomor rekening / VA / kode
                Text(
                  isVA
                      ? 'Nomor Virtual Account'
                      : isTransfer
                          ? 'Nomor Rekening Tujuan'
                          : 'Kode Pembayaran',
                  style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: m.color.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: m.color.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _paymentCode,
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: m.color,
                              letterSpacing: 3,
                              fontFamily: 'monospace'),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: _paymentCode));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Kode disalin!'),
                              backgroundColor: AppTheme.secondaryColor,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: m.color,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.copy_rounded,
                                  size: 14, color: Colors.white),
                              SizedBox(width: 4),
                              Text('Salin',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Nama penerima (khusus transfer)
                if (isTransfer) ...[
                  _infoRow('Nama Penerima', 'AdminPanel Pro'),
                  _infoRow('Bank', m.name),
                  const SizedBox(height: 4),
                ],

                // Total bayar
                _infoRow('Total Pembayaran',
                    _currencyFmt.format(widget.amount + m.fee),
                    valueStyle: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: m.color)),
                if (m.fee > 0)
                  _infoRow('Biaya Layanan', _currencyFmt.format(m.fee),
                      valueStyle: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFFE65100),
                          fontWeight: FontWeight.w600)),

                const SizedBox(height: 16),
                // Peringatan nominal
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8E1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFFFE082)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded,
                          size: 16, color: Color(0xFFE65100)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Transfer tepat sesuai nominal. Pembayaran tidak akan diproses jika nominal berbeda.',
                          style: const TextStyle(
                              fontSize: 11, color: Color(0xFFE65100)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Cara bayar
          _buildPaymentSteps(
            isTransfer
                ? [
                    'Buka aplikasi ${m.name} atau ATM',
                    'Pilih Transfer → Ke Sesama / Rekening Lain',
                    'Masukkan nomor rekening di atas',
                    'Masukkan nominal ${_currencyFmt.format(widget.amount + m.fee)} tepat',
                    'Konfirmasi dan selesaikan transfer',
                  ]
                : isVA
                    ? [
                        'Buka mobile banking atau ATM',
                        'Pilih Transfer → Virtual Account',
                        'Masukkan nomor VA di atas',
                        'Pastikan nama dan nominal sesuai',
                        'Konfirmasi pembayaran',
                      ]
                    : isEwallet
                        ? [
                            'Buka aplikasi ${m.name} di HP kamu',
                            'Pilih menu Bayar / Transfer',
                            'Masukkan kode pembayaran di atas',
                            'Konfirmasi jumlah ${_currencyFmt.format(widget.amount + m.fee)}',
                            'Selesaikan pembayaran',
                          ]
                        : [],
          ),
          const SizedBox(height: 16),
          // Tombol konfirmasi
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isExpired ? null : () => _showConfirmationDialog(),
              icon: const Icon(Icons.check_circle_outline_rounded),
              label: const Text('Saya Sudah Membayar'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.successColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Countdown Card ────────────────────────────────────────────────────────
  Widget _buildCountdownCard() {
    final mins = _secondsLeft ~/ 60;
    final secs = _secondsLeft % 60;
    final pct = _secondsLeft / 300.0;
    final color = _isExpired
        ? AppTheme.errorColor
        : pct > 0.5
            ? AppTheme.successColor
            : pct > 0.2
                ? AppTheme.warningColor
                : AppTheme.errorColor;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: _isExpired
            ? AppTheme.errorColor.withOpacity(0.08)
            : color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(
            _isExpired ? Icons.timer_off_rounded : Icons.timer_rounded,
            color: color,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isExpired ? 'Waktu Pembayaran Habis!' : 'Selesaikan dalam',
                  style: TextStyle(
                      fontSize: 12, color: color, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: pct,
                    backgroundColor: color.withOpacity(0.15),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                    minHeight: 5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _isExpired
                  ? '00:00'
                  : '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: color,
                  fontFamily: 'monospace'),
            ),
          ),
        ],
      ),
    );
  }

  // ── Cara Bayar Steps ──────────────────────────────────────────────────────
  Widget _buildPaymentSteps(List<String> steps) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.help_outline_rounded,
                  size: 16, color: AppTheme.secondaryColor),
              SizedBox(width: 6),
              Text('Cara Pembayaran',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary)),
            ],
          ),
          const SizedBox(height: 12),
          ...steps.asMap().entries.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: AppTheme.secondaryColor,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text('${e.key + 1}',
                            style: const TextStyle(
                                fontSize: 10,
                                color: Colors.white,
                                fontWeight: FontWeight.w700)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(e.value,
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                              height: 1.5)),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  // ── Info Row ──────────────────────────────────────────────────────────────
  Widget _infoRow(String label, String value, {TextStyle? valueStyle}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style:
                  const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
          Text(value,
              style: valueStyle ??
                  const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  // ── Fake QR visual ────────────────────────────────────────────────────────
  Widget _buildFakeQR() {
    return CustomPaint(
      painter: _QRPainter(),
      size: const Size(196, 196),
    );
  }

  // ── Konfirmasi bayar dialog ───────────────────────────────────────────────
  void _showConfirmationDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Konfirmasi Pembayaran',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: const Text(
          'Pembayaran Anda sedang kami verifikasi. Anda akan mendapat konfirmasi melalui email dalam 1-5 menit.',
          style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.successColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('OK, Kembali'),
          ),
        ],
      ),
    );
  }

  // ── Emoji helper ──────────────────────────────────────────────────────────
  String _methodEmoji(String name) {
    switch (name) {
      case 'BCA':
        return '🏦';
      case 'BRI':
        return '🏛️';
      case 'BNI':
        return '🏢';
      case 'Mandiri':
        return '🔷';
      case 'BSI':
        return '🌙';
      case 'QRIS Universal':
        return '📱';
      case 'GoPay':
        return '💚';
      case 'OVO':
        return '💜';
      case 'Dana':
        return '💙';
      case 'ShopeePay':
        return '🧡';
      case 'LinkAja':
        return '❤️';
      case 'VA BCA':
        return '🏦';
      case 'VA BRI':
        return '🏛️';
      case 'VA BNI':
        return '🏢';
      case 'VA Mandiri':
        return '🔷';
      case 'VA Permata':
        return '💎';
      default:
        return '💳';
    }
  }
}

// ════════════════════════════════════════════════════════════════════════════
// QR Painter — Fake QR visual
// ════════════════════════════════════════════════════════════════════════════
class _QRPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF6A0DAD)
      ..style = PaintingStyle.fill;

    final rand = Random(42);
    final cell = size.width / 21;

    // Corner squares
    _drawCorner(canvas, paint, 0, 0, cell);
    _drawCorner(canvas, paint, 14 * cell, 0, cell);
    _drawCorner(canvas, paint, 0, 14 * cell, cell);

    // Random dots
    for (int r = 0; r < 21; r++) {
      for (int c = 0; c < 21; c++) {
        if (_isCorner(r, c)) continue;
        if (rand.nextBool()) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(c * cell + 1, r * cell + 1, cell - 2, cell - 2),
              const Radius.circular(1.5),
            ),
            paint,
          );
        }
      }
    }
  }

  void _drawCorner(
      Canvas canvas, Paint paint, double x, double y, double cell) {
    // Outer
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = cell * 0.8;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x + cell * 0.5, y + cell * 0.5, cell * 6, cell * 6),
        const Radius.circular(4),
      ),
      paint,
    );
    // Inner
    paint.style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x + cell * 2, y + cell * 2, cell * 3, cell * 3),
        const Radius.circular(3),
      ),
      paint,
    );
  }

  bool _isCorner(int r, int c) =>
      (r < 8 && c < 8) || (r < 8 && c > 12) || (r > 12 && c < 8);

  @override
  bool shouldRepaint(_) => false;
}

// ════════════════════════════════════════════════════════════════════════════
// ENUMS & MODELS
// ════════════════════════════════════════════════════════════════════════════
enum _PaymentStep { selectMethod, qris, paymentCode }

class _PaymentMethod {
  final String name;
  final String type;
  final String bankCode;
  final String accountNumber;
  final Color color;
  final String iconPath;
  final double fee;

  const _PaymentMethod(this.name, this.type, this.bankCode, this.accountNumber,
      this.color, this.iconPath, this.fee);
}

class _PaymentMethodGroup {
  final String label;
  final IconData icon;
  final Color color;
  final List<_PaymentMethod> methods;

  const _PaymentMethodGroup({
    required this.label,
    required this.icon,
    required this.color,
    required this.methods,
  });
}
