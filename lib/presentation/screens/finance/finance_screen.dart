// lib/presentation/screens/finance/finance_screen.dart
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../widgets/common/section_title.dart';
import '../../../core/animations/app_animations.dart';
import 'package:flutter_animate/flutter_animate.dart';

class FinanceScreen extends StatefulWidget {
  const FinanceScreen({super.key});

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedPeriod = 'Bulan Ini';
  final List<String> _periods = [
    'Hari Ini',
    'Minggu Ini',
    'Bulan Ini',
    'Tahun Ini'
  ];

  final _currencyFmt = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  // ── Dummy data ───────────────────────────────────────────────────────────
  final _summaryCards = [
    _FinanceSummary(
      label: 'Total Pendapatan',
      value: 84750000,
      change: 12.5,
      isPositive: true,
      color: Color(0xFF00C853),
      icon: Icons.trending_up_rounded,
      bgColor: Color(0xFFE8FFF0),
    ),
    _FinanceSummary(
      label: 'Total Pengeluaran',
      value: 23400000,
      change: 4.2,
      isPositive: false,
      color: Color(0xFFFF1744),
      icon: Icons.trending_down_rounded,
      bgColor: Color(0xFFFFF0F0),
    ),
    _FinanceSummary(
      label: 'Keuntungan Bersih',
      value: 61350000,
      change: 18.3,
      isPositive: true,
      color: Color(0xFF3D5AFE),
      icon: Icons.account_balance_wallet_rounded,
      bgColor: Color(0xFFEEF2FF),
    ),
    _FinanceSummary(
      label: 'Transaksi Pending',
      value: 8200000,
      change: 0,
      isPositive: true,
      color: Color(0xFFFFAB00),
      icon: Icons.pending_actions_rounded,
      bgColor: Color(0xFFFFF8E1),
    ),
  ];

  final _monthlyIncome = [42, 38, 55, 48, 62, 58, 70, 65, 72, 68, 80, 85];
  final _monthlyExpense = [18, 22, 20, 25, 19, 28, 22, 30, 24, 26, 20, 23];
  final _monthLabels = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des'
  ];

  final _categoryData = [
    _CategoryData('Penjualan Produk', 68.5, Color(0xFF3D5AFE)),
    _CategoryData('Jasa & Layanan', 18.2, Color(0xFF00C853)),
    _CategoryData('Lainnya', 13.3, Color(0xFFFFAB00)),
  ];

  final _recentTransactions = [
    _RecentTx('Pembayaran Order #ORD-2025-0009', 'Penjualan', 18698000, true,
        '20 Feb 2025'),
    _RecentTx(
        'Gaji Karyawan Februari', 'Pengeluaran', 8000000, false, '28 Feb 2025'),
    _RecentTx('Pembayaran Order #ORD-2025-0006', 'Penjualan', 13498000, true,
        '10 Feb 2025'),
    _RecentTx('Iklan Digital', 'Marketing', 2000000, false, '05 Feb 2025'),
    _RecentTx('Pembayaran Order #ORD-2025-0005', 'Penjualan', 20929000, true,
        '01 Feb 2025'),
    _RecentTx(
        'Tagihan Listrik & Internet', 'Utilitas', 350000, false, '01 Feb 2025'),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
            curve: Curves.easeOutCubic)
      ],
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        body: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSummaryCards(),
                    const SizedBox(height: 24),
                    _buildRevenueChart(),
                    const SizedBox(height: 24),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: _buildRecentTransactions()),
                        const SizedBox(width: 16),
                        Expanded(flex: 2, child: _buildCategoryBreakdown()),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Header ───────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ringkasan Keuangan',
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary)),
                    SizedBox(height: 4),
                    Text('Pantau arus kas & performa keuangan bisnis',
                        style:
                            TextStyle(fontSize: 13, color: AppTheme.textMuted)),
                  ],
                ),
              ),
              // Period selector
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  border: Border.all(color: AppTheme.borderLight),
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedPeriod,
                    isDense: true,
                    icon: const Icon(Icons.keyboard_arrow_down_rounded,
                        size: 18, color: AppTheme.textSecondary),
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textPrimary),
                    items: _periods
                        .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedPeriod = v!),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.download_rounded, size: 16),
                label: const Text('Export'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.secondaryColor,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  textStyle: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TabBar(
            controller: _tabController,
            labelColor: AppTheme.secondaryColor,
            unselectedLabelColor: AppTheme.textMuted,
            indicatorColor: AppTheme.secondaryColor,
            indicatorWeight: 2.5,
            labelStyle:
                const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            tabs: const [
              Tab(text: 'Overview'),
              Tab(text: 'Arus Kas'),
            ],
          ),
        ],
      ),
    );
  }

  // ── Summary Cards ─────────────────────────────────────────────────────────
  Widget _buildSummaryCards() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 1.7,
      ),
      itemCount: _summaryCards.length,
      itemBuilder: (_, i) => _buildSummaryCard(_summaryCards[i])
          .animate(delay: Duration(milliseconds: 60 * i))
          .fadeIn(duration: const Duration(milliseconds: 300))
          .slideY(
              begin: 0.04,
              end: 0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic),
    );
  }

  Widget _buildSummaryCard(_FinanceSummary s) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                    color: s.bgColor, borderRadius: BorderRadius.circular(10)),
                child: Icon(s.icon, color: s.color, size: 18),
              ),
              const Spacer(),
              if (s.change > 0)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: s.isPositive
                        ? const Color(0xFFE8FFF0)
                        : const Color(0xFFFFF0F0),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        s.isPositive
                            ? Icons.arrow_upward_rounded
                            : Icons.arrow_downward_rounded,
                        size: 10,
                        color: s.isPositive
                            ? const Color(0xFF00C853)
                            : const Color(0xFFFF1744),
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '${s.change}%',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: s.isPositive
                              ? const Color(0xFF00C853)
                              : const Color(0xFFFF1744),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _currencyFmt.format(s.value),
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w800, color: s.color),
              ),
              const SizedBox(height: 2),
              Text(s.label,
                  style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textMuted,
                      fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }

  // ── Revenue Chart ─────────────────────────────────────────────────────────
  Widget _buildRevenueChart() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: SectionTitle(
                  title: 'Grafik Pendapatan & Pengeluaran',
                  subtitle: 'Perbandingan bulanan tahun 2025',
                  icon: Icons.bar_chart_rounded,
                ),
              ),
              // Legend
              _buildLegendDot('Pendapatan', AppTheme.secondaryColor),
              const SizedBox(width: 16),
              _buildLegendDot('Pengeluaran', AppTheme.errorColor),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 220,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 100,
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final label =
                          rodIndex == 0 ? 'Pendapatan' : 'Pengeluaran';
                      return BarTooltipItem(
                        '$label\n${rod.toY.toInt()}jt',
                        const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx < 0 || idx >= _monthLabels.length) {
                          return const SizedBox();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            _monthLabels[idx],
                            style: const TextStyle(
                                fontSize: 10,
                                color: AppTheme.textMuted,
                                fontWeight: FontWeight.w500),
                          ),
                        );
                      },
                      reservedSize: 28,
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 36,
                      getTitlesWidget: (value, meta) => Text(
                        '${value.toInt()}jt',
                        style: const TextStyle(
                            fontSize: 9, color: AppTheme.textMuted),
                      ),
                    ),
                  ),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (v) => FlLine(
                    color: AppTheme.borderLight,
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(_monthlyIncome.length, (i) {
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: _monthlyIncome[i].toDouble(),
                        color: AppTheme.secondaryColor,
                        width: 8,
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4)),
                      ),
                      BarChartRodData(
                        toY: _monthlyExpense[i].toDouble(),
                        color: AppTheme.errorColor.withOpacity(0.7),
                        width: 8,
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4)),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendDot(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
                color: color, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 5),
        Text(label,
            style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w500)),
      ],
    );
  }

  // ── Recent Transactions ───────────────────────────────────────────────────
  Widget _buildRecentTransactions() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            title: 'Transaksi Terbaru',
            subtitle: '6 transaksi terakhir',
            icon: Icons.receipt_long_rounded,
            action: TextButton(
              onPressed: () {},
              child: const Text('Lihat Semua', style: TextStyle(fontSize: 12)),
            ),
          ),
          const SizedBox(height: 16),
          ...(_recentTransactions.map((tx) => _buildTxRow(tx))),
        ],
      ),
    );
  }

  Widget _buildTxRow(_RecentTx tx) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border:
            Border(bottom: BorderSide(color: AppTheme.borderLight, width: 0.8)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: tx.isIncome
                  ? const Color(0xFFE8FFF0)
                  : const Color(0xFFFFF0F0),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              tx.isIncome
                  ? Icons.arrow_downward_rounded
                  : Icons.arrow_upward_rounded,
              size: 16,
              color: tx.isIncome
                  ? const Color(0xFF00C853)
                  : const Color(0xFFFF1744),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tx.description,
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary),
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(tx.category,
                          style: const TextStyle(
                              fontSize: 10,
                              color: AppTheme.textMuted,
                              fontWeight: FontWeight.w500)),
                    ),
                    const SizedBox(width: 6),
                    Text(tx.date,
                        style: const TextStyle(
                            fontSize: 10, color: AppTheme.textMuted)),
                  ],
                ),
              ],
            ),
          ),
          Text(
            '${tx.isIncome ? '+' : '-'} ${_currencyFmt.format(tx.amount)}',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: tx.isIncome
                  ? const Color(0xFF00C853)
                  : const Color(0xFFFF1744),
            ),
          ),
        ],
      ),
    );
  }

  // ── Category Breakdown (Pie) ──────────────────────────────────────────────
  Widget _buildCategoryBreakdown() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(
            title: 'Sumber Pendapatan',
            subtitle: 'Berdasarkan kategori',
            icon: Icons.pie_chart_rounded,
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 160,
            child: PieChart(
              PieChartData(
                sectionsSpace: 3,
                centerSpaceRadius: 40,
                sections: _categoryData.map((cat) {
                  return PieChartSectionData(
                    color: cat.color,
                    value: cat.percentage,
                    title: '${cat.percentage}%',
                    radius: 45,
                    titleStyle: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ..._categoryData.map((cat) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                            color: cat.color,
                            borderRadius: BorderRadius.circular(3))),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(cat.label,
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                              fontWeight: FontWeight.w500)),
                    ),
                    Text('${cat.percentage}%',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: cat.color)),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

// ── Data Models ──────────────────────────────────────────────────────────────
class _FinanceSummary {
  final String label;
  final double value;
  final double change;
  final bool isPositive;
  final Color color;
  final IconData icon;
  final Color bgColor;

  const _FinanceSummary({
    required this.label,
    required this.value,
    required this.change,
    required this.isPositive,
    required this.color,
    required this.icon,
    required this.bgColor,
  });
}

class _CategoryData {
  final String label;
  final double percentage;
  final Color color;

  const _CategoryData(this.label, this.percentage, this.color);
}

class _RecentTx {
  final String description;
  final String category;
  final double amount;
  final bool isIncome;
  final String date;

  const _RecentTx(
      this.description, this.category, this.amount, this.isIncome, this.date);
}
