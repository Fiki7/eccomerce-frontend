// lib/presentation/screens/reports/reports_screen.dart
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_theme.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});
  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _period = 'Bulan Ini';
  final _periods = ['Hari Ini', '7 Hari', 'Bulan Ini', '3 Bulan', 'Tahun Ini'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(children: [
            const Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text('Laporan & Analitik',
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary)),
                  Text('Ringkasan performa bisnis Anda',
                      style: TextStyle(
                          fontSize: 13, color: AppTheme.textSecondary)),
                ])),
            DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _period,
                items: _periods
                    .map((p) => DropdownMenuItem(
                        value: p,
                        child: Text(p, style: const TextStyle(fontSize: 13))))
                    .toList(),
                onChanged: (v) => setState(() => _period = v!),
                style:
                    const TextStyle(fontSize: 13, color: AppTheme.textPrimary),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.download_outlined, size: 16),
              label: const Text('Export'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.secondaryColor,
                  foregroundColor: Colors.white),
              onPressed: () => _showExportDialog(context),
            ),
          ]),
          const SizedBox(height: 20),

          // KPI Cards
          Row(children: [
            _KpiCard(
                title: 'Total Pendapatan',
                value: 'Rp 284,5M',
                change: '+12.5%',
                isUp: true,
                icon: Icons.monetization_on_outlined,
                color: const Color(0xFF4F46E5)),
            const SizedBox(width: 14),
            _KpiCard(
                title: 'Total Pesanan',
                value: '1.284',
                change: '+8.2%',
                isUp: true,
                icon: Icons.shopping_bag_outlined,
                color: const Color(0xFF10B981)),
            const SizedBox(width: 14),
            _KpiCard(
                title: 'Total Pelanggan',
                value: '4.892',
                change: '+5.1%',
                isUp: true,
                icon: Icons.people_outline,
                color: const Color(0xFF3B82F6)),
            const SizedBox(width: 14),
            _KpiCard(
                title: 'Avg Order Value',
                value: 'Rp 221K',
                change: '+3.8%',
                isUp: true,
                icon: Icons.trending_up,
                color: const Color(0xFFF59E0B)),
          ]),
          const SizedBox(height: 20),

          // Tabs
          Container(
            decoration: BoxDecoration(
                color: AppTheme.surfaceLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.borderLight)),
            child: TabBar(
              controller: _tabController,
              labelColor: AppTheme.secondaryColor,
              unselectedLabelColor: AppTheme.textSecondary,
              indicatorColor: AppTheme.secondaryColor,
              indicatorSize: TabBarIndicatorSize.tab,
              labelStyle:
                  const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              tabs: const [
                Tab(text: '📈 Penjualan'),
                Tab(text: '💼 Keuangan'),
                Tab(text: '📦 Inventori'),
                Tab(text: '👥 Pelanggan')
              ],
            ),
          ),
          const SizedBox(height: 16),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _SalesTab(period: _period),
                _FinanceTab(period: _period),
                const _InventoryTab(),
                _CustomerTab(period: _period)
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showExportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(children: [
          Icon(Icons.download_outlined, color: AppTheme.secondaryColor),
          SizedBox(width: 8),
          Text('Export Laporan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ]),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          _ExportTile(
              icon: Icons.picture_as_pdf,
              label: 'Export PDF',
              sub: 'Format laporan siap cetak',
              color: AppTheme.errorColor,
              onTap: () => Navigator.pop(ctx)),
          const SizedBox(height: 8),
          _ExportTile(
              icon: Icons.table_chart_outlined,
              label: 'Export Excel',
              sub: 'Spreadsheet dengan data mentah',
              color: AppTheme.successColor,
              onTap: () => Navigator.pop(ctx)),
          const SizedBox(height: 8),
          _ExportTile(
              icon: Icons.code,
              label: 'Export CSV',
              sub: 'Format CSV untuk analisis',
              color: AppTheme.infoColor,
              onTap: () => Navigator.pop(ctx)),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Batal'))
        ],
      ),
    );
  }
}

// ── Tab Penjualan ─────────────────────────────────────────────────────────────
class _SalesTab extends StatelessWidget {
  final String period;
  const _SalesTab({required this.period});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              flex: 3,
              child: _ChartCard(
                title: 'Tren Pendapatan',
                subtitle: period,
                child: SizedBox(
                    height: 200,
                    child: LineChart(LineChartData(
                      gridData: FlGridData(
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (_) => FlLine(
                              color: AppTheme.borderLight, strokeWidth: 1)),
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 40,
                                getTitlesWidget: (v, _) => Text('${v.toInt()}M',
                                    style: const TextStyle(
                                        fontSize: 9,
                                        color: AppTheme.textSecondary)))),
                        bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (v, _) {
                                  const l = [
                                    'Jan',
                                    'Feb',
                                    'Mar',
                                    'Apr',
                                    'Mei',
                                    'Jun',
                                    'Jul'
                                  ];
                                  return Text(
                                      v.toInt() < l.length ? l[v.toInt()] : '',
                                      style: const TextStyle(
                                          fontSize: 9,
                                          color: AppTheme.textSecondary));
                                })),
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                      ),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                            spots: const [
                              FlSpot(0, 28),
                              FlSpot(1, 34),
                              FlSpot(2, 31),
                              FlSpot(3, 42),
                              FlSpot(4, 38),
                              FlSpot(5, 47),
                              FlSpot(6, 52)
                            ],
                            isCurved: true,
                            color: const Color(0xFF4F46E5),
                            barWidth: 3,
                            belowBarData: BarAreaData(
                                show: true,
                                color:
                                    const Color(0xFF4F46E5).withOpacity(0.08)),
                            dotData: const FlDotData(show: false)),
                        LineChartBarData(
                            spots: const [
                              FlSpot(0, 18),
                              FlSpot(1, 22),
                              FlSpot(2, 19),
                              FlSpot(3, 28),
                              FlSpot(4, 24),
                              FlSpot(5, 31),
                              FlSpot(6, 35)
                            ],
                            isCurved: true,
                            color: const Color(0xFF10B981),
                            barWidth: 2,
                            dashArray: [4, 4],
                            dotData: const FlDotData(show: false)),
                      ],
                    ))),
                legend: const [
                  _LegendItem(color: Color(0xFF4F46E5), label: 'Pendapatan'),
                  _LegendItem(color: Color(0xFF10B981), label: 'Net Profit')
                ],
              )),
          const SizedBox(width: 14),
          Expanded(
              flex: 2,
              child: _ChartCard(
                title: 'Pesanan per Kategori',
                subtitle: period,
                child: SizedBox(
                    height: 200,
                    child: PieChart(PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 48,
                      sections: [
                        PieChartSectionData(
                            value: 35,
                            color: const Color(0xFF4F46E5),
                            title: '35%',
                            radius: 44,
                            titleStyle: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.white)),
                        PieChartSectionData(
                            value: 25,
                            color: const Color(0xFF10B981),
                            title: '25%',
                            radius: 44,
                            titleStyle: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.white)),
                        PieChartSectionData(
                            value: 20,
                            color: const Color(0xFFF59E0B),
                            title: '20%',
                            radius: 44,
                            titleStyle: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.white)),
                        PieChartSectionData(
                            value: 20,
                            color: const Color(0xFF8B5CF6),
                            title: '20%',
                            radius: 44,
                            titleStyle: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.white)),
                      ],
                    ))),
                legend: const [
                  _LegendItem(color: Color(0xFF4F46E5), label: 'Elektronik'),
                  _LegendItem(color: Color(0xFF10B981), label: 'Fashion'),
                  _LegendItem(color: Color(0xFFF59E0B), label: 'Kuliner'),
                  _LegendItem(color: Color(0xFF8B5CF6), label: 'Lainnya')
                ],
              )),
        ]),
        const SizedBox(height: 14),
        _DataTable(
          title: '🏆 Produk Terlaris',
          headers: const ['#', 'Produk', 'Terjual', 'Pendapatan', 'Growth'],
          rows: const [
            ['1', 'iPhone 15 Pro Max', '284 unit', 'Rp 85,2M', '+18%'],
            ['2', 'MacBook Air M2', '156 unit', 'Rp 62,4M', '+12%'],
            ['3', 'Samsung Galaxy S24', '198 unit', 'Rp 49,5M', '+7%'],
            ['4', 'Sony WH-1000XM5', '312 unit', 'Rp 37,4M', '+22%'],
            ['5', 'iPad Pro 2024', '89 unit', 'Rp 31,2M', '-3%'],
          ],
          badgeCol: 4,
        ),
      ]),
    );
  }
}

// ── Tab Keuangan ──────────────────────────────────────────────────────────────
class _FinanceTab extends StatelessWidget {
  final String period;
  const _FinanceTab({required this.period});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              flex: 3,
              child: _ChartCard(
                title: 'Pendapatan vs Pengeluaran',
                subtitle: period,
                child: SizedBox(
                    height: 200,
                    child: BarChart(BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: 60,
                      barTouchData: BarTouchData(enabled: false),
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 36,
                                getTitlesWidget: (v, _) => Text('${v.toInt()}M',
                                    style: const TextStyle(
                                        fontSize: 9,
                                        color: AppTheme.textSecondary)))),
                        bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (v, _) {
                                  const l = [
                                    'Jan',
                                    'Feb',
                                    'Mar',
                                    'Apr',
                                    'Mei',
                                    'Jun'
                                  ];
                                  return Text(
                                      v.toInt() < l.length ? l[v.toInt()] : '',
                                      style: const TextStyle(
                                          fontSize: 9,
                                          color: AppTheme.textSecondary));
                                })),
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                      ),
                      gridData: FlGridData(
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (_) => FlLine(
                              color: AppTheme.borderLight, strokeWidth: 1)),
                      borderData: FlBorderData(show: false),
                      barGroups: [
                        for (int i = 0; i < 6; i++)
                          BarChartGroupData(x: i, barRods: [
                            BarChartRodData(
                                toY: [28, 34, 31, 42, 38, 47][i].toDouble(),
                                color: const Color(0xFF4F46E5),
                                width: 10,
                                borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(4))),
                            BarChartRodData(
                                toY: [18, 22, 17, 28, 21, 30][i].toDouble(),
                                color: AppTheme.errorColor.withOpacity(0.7),
                                width: 10,
                                borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(4))),
                          ])
                      ],
                    ))),
                legend: const [
                  _LegendItem(color: Color(0xFF4F46E5), label: 'Pendapatan'),
                  _LegendItem(color: AppTheme.errorColor, label: 'Pengeluaran')
                ],
              )),
          const SizedBox(width: 14),
          Expanded(
              flex: 2,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                    color: AppTheme.surfaceLight,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.borderLight)),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Ringkasan Keuangan',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w700)),
                      const Divider(height: 20),
                      _FRow('Total Pendapatan', 'Rp 284,5M',
                          AppTheme.successColor),
                      _FRow('Total Pengeluaran', 'Rp 148,2M',
                          AppTheme.errorColor),
                      const Divider(height: 20),
                      _FRow('Gross Profit', 'Rp 136,3M', AppTheme.successColor,
                          bold: true),
                      _FRow('Pajak (11%)', 'Rp 15,0M', AppTheme.warningColor),
                      _FRow(
                          'Biaya Operasional', 'Rp 76,1M', AppTheme.errorColor),
                      const Divider(height: 20),
                      _FRow('Net Profit', 'Rp 45,2M', AppTheme.secondaryColor,
                          bold: true),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                            color: AppTheme.successColor.withOpacity(0.07),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: AppTheme.successColor.withOpacity(0.2))),
                        child: const Row(children: [
                          Icon(Icons.trending_up,
                              color: AppTheme.successColor, size: 16),
                          SizedBox(width: 8),
                          Text('Margin bersih: 15.9%',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.successColor)),
                        ]),
                      ),
                    ]),
              )),
        ]),
        const SizedBox(height: 14),
        _DataTable(
          title: '💳 Transaksi Terbaru',
          headers: const [
            'No',
            'Tanggal',
            'Deskripsi',
            'Kategori',
            'Jumlah',
            'Tipe'
          ],
          rows: const [
            [
              '001',
              '07 Mar 2026',
              'Penjualan Order #1284',
              'Penjualan',
              'Rp 2,4M',
              'Masuk'
            ],
            [
              '002',
              '07 Mar 2026',
              'Biaya Pengiriman JNE',
              'Operasional',
              'Rp 125K',
              'Keluar'
            ],
            [
              '003',
              '06 Mar 2026',
              'Refund Order #1271',
              'Refund',
              'Rp 450K',
              'Keluar'
            ],
            [
              '004',
              '06 Mar 2026',
              'Penjualan Order #1280',
              'Penjualan',
              'Rp 1,8M',
              'Masuk'
            ],
            [
              '005',
              '05 Mar 2026',
              'Pembelian Stok',
              'Inventori',
              'Rp 12,3M',
              'Keluar'
            ],
          ],
          badgeCol: 5,
        ),
      ]),
    );
  }
}

// ── Tab Inventori ─────────────────────────────────────────────────────────────
class _InventoryTab extends StatelessWidget {
  const _InventoryTab();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(children: [
        Row(children: [
          _InvKpi('Total SKU', '1.284', Icons.inventory_2_outlined,
              const Color(0xFF4F46E5)),
          const SizedBox(width: 14),
          _InvKpi('Stok Aman', '1.198', Icons.check_circle_outline,
              AppTheme.successColor),
          const SizedBox(width: 14),
          _InvKpi('Stok Rendah', '23', Icons.warning_amber_outlined,
              AppTheme.warningColor),
          const SizedBox(width: 14),
          _InvKpi(
              'Habis', '63', Icons.remove_circle_outline, AppTheme.errorColor),
        ]),
        const SizedBox(height: 14),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              flex: 3,
              child: _ChartCard(
                title: 'Pergerakan Stok (7 Hari)',
                subtitle: 'Masuk vs Keluar',
                child: SizedBox(
                    height: 200,
                    child: LineChart(LineChartData(
                      gridData: FlGridData(
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (_) => FlLine(
                              color: AppTheme.borderLight, strokeWidth: 1)),
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 36,
                                getTitlesWidget: (v, _) => Text('${v.toInt()}',
                                    style: const TextStyle(
                                        fontSize: 9,
                                        color: AppTheme.textSecondary)))),
                        bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (v, _) {
                                  const d = [
                                    'Sen',
                                    'Sel',
                                    'Rab',
                                    'Kam',
                                    'Jum',
                                    'Sab',
                                    'Min'
                                  ];
                                  return Text(
                                      v.toInt() < d.length ? d[v.toInt()] : '',
                                      style: const TextStyle(
                                          fontSize: 9,
                                          color: AppTheme.textSecondary));
                                })),
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                      ),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                            spots: const [
                              FlSpot(0, 45),
                              FlSpot(1, 62),
                              FlSpot(2, 38),
                              FlSpot(3, 74),
                              FlSpot(4, 55),
                              FlSpot(5, 30),
                              FlSpot(6, 48)
                            ],
                            isCurved: true,
                            color: AppTheme.successColor,
                            barWidth: 2,
                            belowBarData: BarAreaData(
                                show: true,
                                color: AppTheme.successColor.withOpacity(0.08)),
                            dotData: const FlDotData(show: false)),
                        LineChartBarData(
                            spots: const [
                              FlSpot(0, 32),
                              FlSpot(1, 48),
                              FlSpot(2, 28),
                              FlSpot(3, 56),
                              FlSpot(4, 44),
                              FlSpot(5, 22),
                              FlSpot(6, 38)
                            ],
                            isCurved: true,
                            color: AppTheme.errorColor,
                            barWidth: 2,
                            dotData: const FlDotData(show: false)),
                      ],
                    ))),
                legend: const [
                  _LegendItem(
                      color: AppTheme.successColor, label: 'Stok Masuk'),
                  _LegendItem(color: AppTheme.errorColor, label: 'Stok Keluar')
                ],
              )),
          const SizedBox(width: 14),
          Expanded(
              flex: 2,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                    color: AppTheme.surfaceLight,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.borderLight)),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('⚠️ Peringatan Stok Rendah',
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 14),
                      ...[
                        ('iPhone 15 Pro', 3, 10),
                        ('AirPods Pro', 5, 10),
                        ('Samsung S24+', 7, 15),
                        ('MacBook M3', 2, 10),
                        ('iPad Air', 8, 15)
                      ].map(
                        (p) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(children: [
                                    Expanded(
                                        child: Text(p.$1,
                                            style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600))),
                                    Text('${p.$2} unit',
                                        style: const TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.errorColor,
                                            fontWeight: FontWeight.w700)),
                                  ]),
                                  const SizedBox(height: 4),
                                  LinearProgressIndicator(
                                      value: p.$2 / p.$3,
                                      backgroundColor: AppTheme.borderLight,
                                      color: p.$2 <= 3
                                          ? AppTheme.errorColor
                                          : AppTheme.warningColor,
                                      borderRadius: BorderRadius.circular(4),
                                      minHeight: 5),
                                ])),
                      ),
                    ]),
              )),
        ]),
      ]),
    );
  }
}

// ── Tab Pelanggan ─────────────────────────────────────────────────────────────
class _CustomerTab extends StatelessWidget {
  final String period;
  const _CustomerTab({required this.period});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              flex: 3,
              child: _ChartCard(
                title: 'Pertumbuhan Pelanggan',
                subtitle: period,
                child: SizedBox(
                    height: 200,
                    child: LineChart(LineChartData(
                      gridData: FlGridData(
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (_) => FlLine(
                              color: AppTheme.borderLight, strokeWidth: 1)),
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 44,
                                getTitlesWidget: (v, _) => Text('${v.toInt()}',
                                    style: const TextStyle(
                                        fontSize: 9,
                                        color: AppTheme.textSecondary)))),
                        bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (v, _) {
                                  const l = [
                                    'Jan',
                                    'Feb',
                                    'Mar',
                                    'Apr',
                                    'Mei',
                                    'Jun',
                                    'Jul'
                                  ];
                                  return Text(
                                      v.toInt() < l.length ? l[v.toInt()] : '',
                                      style: const TextStyle(
                                          fontSize: 9,
                                          color: AppTheme.textSecondary));
                                })),
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                      ),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: const [
                            FlSpot(0, 380),
                            FlSpot(1, 520),
                            FlSpot(2, 490),
                            FlSpot(3, 680),
                            FlSpot(4, 610),
                            FlSpot(5, 740),
                            FlSpot(6, 820)
                          ],
                          isCurved: true,
                          color: const Color(0xFF3B82F6),
                          barWidth: 3,
                          belowBarData: BarAreaData(
                              show: true,
                              color: const Color(0xFF3B82F6).withOpacity(0.08)),
                          dotData: const FlDotData(show: false),
                        )
                      ],
                    ))),
                legend: const [
                  _LegendItem(color: Color(0xFF3B82F6), label: 'Pelanggan Baru')
                ],
              )),
          const SizedBox(width: 14),
          Expanded(
              flex: 2,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                    color: AppTheme.surfaceLight,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.borderLight)),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Segmentasi Pelanggan',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w700)),
                      const Divider(height: 20),
                      ...[
                        (
                          '🥇 VIP',
                          '124 pelanggan',
                          '> Rp 5M',
                          const Color(0xFFEAB308)
                        ),
                        (
                          '⭐ Loyal',
                          '487 pelanggan',
                          '> Rp 1M',
                          const Color(0xFF3B82F6)
                        ),
                        (
                          '🔄 Regular',
                          '1.284 pelanggan',
                          '> Rp 200K',
                          const Color(0xFF10B981)
                        ),
                        (
                          '🆕 Baru',
                          '2.997 pelanggan',
                          '< 30 hari',
                          const Color(0xFF8B5CF6)
                        )
                      ].map(
                        (s) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(children: [
                              Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                      color: s.$4, shape: BoxShape.circle)),
                              const SizedBox(width: 10),
                              Expanded(
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                    Text(s.$1,
                                        style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700)),
                                    Text(s.$3,
                                        style: const TextStyle(
                                            fontSize: 10,
                                            color: AppTheme.textSecondary)),
                                  ])),
                              Text(s.$2,
                                  style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600)),
                            ])),
                      ),
                    ]),
              )),
        ]),
        const SizedBox(height: 14),
        _DataTable(
          title: '👑 Pelanggan Terbaik',
          headers: const [
            '#',
            'Nama',
            'Email',
            'Total Pesanan',
            'Total Belanja',
            'Segmen'
          ],
          rows: const [
            [
              '1',
              'Budi Santoso',
              'budi@email.com',
              '47 pesanan',
              'Rp 28,4M',
              'VIP'
            ],
            [
              '2',
              'Siti Rahayu',
              'siti@email.com',
              '38 pesanan',
              'Rp 21,7M',
              'VIP'
            ],
            [
              '3',
              'Ahmad Fauzi',
              'ahmad@email.com',
              '31 pesanan',
              'Rp 18,2M',
              'VIP'
            ],
            [
              '4',
              'Dewi Lestari',
              'dewi@email.com',
              '29 pesanan',
              'Rp 15,6M',
              'Loyal'
            ],
            [
              '5',
              'Rudi Hartono',
              'rudi@email.com',
              '24 pesanan',
              'Rp 12,1M',
              'Loyal'
            ],
          ],
          badgeCol: 5,
        ),
      ]),
    );
  }
}

// ── Shared Widgets ────────────────────────────────────────────────────────────

class _KpiCard extends StatelessWidget {
  final String title, value, change;
  final bool isUp;
  final IconData icon;
  final Color color;
  const _KpiCard(
      {required this.title,
      required this.value,
      required this.change,
      required this.isUp,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: AppTheme.surfaceLight,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.borderLight),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)
            ]),
        child: Row(children: [
          Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 20)),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 11, color: AppTheme.textSecondary)),
                Text(value,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800)),
                Row(children: [
                  Icon(isUp ? Icons.arrow_upward : Icons.arrow_downward,
                      size: 10,
                      color:
                          isUp ? AppTheme.successColor : AppTheme.errorColor),
                  Text(change,
                      style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: isUp
                              ? AppTheme.successColor
                              : AppTheme.errorColor)),
                ]),
              ])),
        ]),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  final String title, subtitle;
  final Widget child;
  final List<_LegendItem> legend;
  const _ChartCard(
      {required this.title,
      required this.subtitle,
      required this.child,
      required this.legend});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: AppTheme.surfaceLight,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.borderLight)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
              child: Text(title,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w700))),
          Text(subtitle,
              style:
                  const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
        ]),
        const SizedBox(height: 16),
        child,
        const SizedBox(height: 12),
        Row(
            children: legend
                .map((l) => Padding(
                    padding: const EdgeInsets.only(right: 16), child: l))
                .toList()),
      ]),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 4),
      Text(label,
          style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
    ]);
  }
}

class _DataTable extends StatelessWidget {
  final String title;
  final List<String> headers;
  final List<List<String>> rows;
  final int badgeCol;
  const _DataTable(
      {required this.title,
      required this.headers,
      required this.rows,
      required this.badgeCol});

  Color _badgeColor(String val) {
    if (val.startsWith('+')) return AppTheme.successColor;
    if (val.startsWith('-')) return AppTheme.errorColor;
    if (val == 'Masuk') return AppTheme.successColor;
    if (val == 'Keluar') return AppTheme.errorColor;
    if (val == 'VIP') return const Color(0xFFEAB308);
    return AppTheme.secondaryColor;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: AppTheme.surfaceLight,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.borderLight)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        const SizedBox(height: 14),
        Table(
          border: TableBorder(
              horizontalInside: BorderSide(color: AppTheme.borderLight)),
          columnWidths: const {0: IntrinsicColumnWidth()},
          children: [
            TableRow(
              decoration: const BoxDecoration(color: AppTheme.bgLight),
              children: headers
                  .map((h) => Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        child: Text(h,
                            style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textSecondary)),
                      ))
                  .toList(),
            ),
            ...rows.map((row) => TableRow(
                    children: row.asMap().entries.map((e) {
                  if (e.key == badgeCol) {
                    final c = _badgeColor(e.value);
                    return Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                              color: c.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20)),
                          child: Text(e.value,
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: c)),
                        ));
                  }
                  return Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      child:
                          Text(e.value, style: const TextStyle(fontSize: 12)));
                }).toList())),
          ],
        ),
      ]),
    );
  }
}

class _FRow extends StatelessWidget {
  final String label, value;
  final Color color;
  final bool bold;
  const _FRow(this.label, this.value, this.color, {this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [
          Expanded(
              child: Text(label,
                  style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                      fontWeight: bold ? FontWeight.w700 : FontWeight.w400))),
          Text(value,
              style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w700, color: color)),
        ]));
  }
}

class _InvKpi extends StatelessWidget {
  final String title, value;
  final IconData icon;
  final Color color;
  const _InvKpi(this.title, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
        child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: color.withOpacity(0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.2))),
      child: Row(children: [
        Icon(icon, color: color, size: 26),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value,
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w800, color: color)),
          Text(title,
              style:
                  const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
        ]),
      ]),
    ));
  }
}

class _ExportTile extends StatelessWidget {
  final IconData icon;
  final String label, sub;
  final Color color;
  final VoidCallback onTap;
  const _ExportTile(
      {required this.icon,
      required this.label,
      required this.sub,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: color, size: 20)),
      title: Text(label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      subtitle: Text(sub,
          style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
      trailing: const Icon(Icons.chevron_right, size: 18),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      tileColor: AppTheme.bgLight,
    );
  }
}
