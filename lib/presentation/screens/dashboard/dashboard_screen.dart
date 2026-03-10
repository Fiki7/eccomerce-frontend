// lib/presentation/screens/dashboard/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/providers/auth_provider.dart';
import '../../../data/models/user_model.dart';
import '../../widgets/common/stat_card.dart';
import '../../widgets/common/section_title.dart';
import '../../../core/animations/app_animations.dart';
import 'package:flutter_animate/flutter_animate.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedPeriod = 0;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    final role = user?.role ?? UserRole.user;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcomeHeader(user),
            const SizedBox(height: 24),
            _buildPeriodSelector(),
            const SizedBox(height: 20),
            _buildStatCards(role),
            const SizedBox(height: 28),
            if (role != UserRole.user) ...[
              _buildChartsRow(),
              const SizedBox(height: 28),
            ],
            _buildBottomRow(role),
            const SizedBox(height: 28),
            if (role == UserRole.superAdmin) ...[
              _buildSystemStatus(),
              const SizedBox(height: 28),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader(UserModel? user) {
    final hour = DateTime.now().hour;
    String greeting;
    if (hour < 12)
      greeting = 'Selamat Pagi';
    else if (hour < 17)
      greeting = 'Selamat Siang';
    else
      greeting = 'Selamat Malam';

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$greeting, ${user?.name.split(' ').first ?? 'User'}! 👋',
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Berikut ringkasan aktivitas bisnis Anda hari ini',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
              ),
            ],
          ),
        ),
        TextButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.download_rounded, size: 16),
          label: const Text('Export Laporan'),
          style: TextButton.styleFrom(
            backgroundColor: AppTheme.secondaryColor.withOpacity(0.1),
            foregroundColor: AppTheme.secondaryColor,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ],
    );
  }

  Widget _buildPeriodSelector() {
    final periods = ['Hari Ini', '7 Hari', '30 Hari', '3 Bulan', 'Tahun Ini'];
    return Row(
      children: List.generate(periods.length, (i) {
        final isSelected = _selectedPeriod == i;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: InkWell(
            onTap: () => setState(() => _selectedPeriod = i),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color:
                    isSelected ? AppTheme.secondaryColor : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected
                      ? AppTheme.secondaryColor
                      : AppTheme.borderLight,
                ),
              ),
              child: Text(
                periods[i],
                style: TextStyle(
                  color: isSelected ? Colors.white : AppTheme.textSecondary,
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildStatCards(UserRole role) {
    final cards = _getStatCards(role);
    final isDesktop = MediaQuery.of(context).size.width >= 1024;
    final isTablet = MediaQuery.of(context).size.width >= 768;

    final crossAxisCount = isDesktop
        ? 4
        : isTablet
            ? 2
            : 2;

    return GridView.count(
      crossAxisCount: crossAxisCount,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: isDesktop ? 1.6 : 1.4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: cards,
    );
  }

  List<Widget> _getStatCards(UserRole role) {
    final baseCards = [
      StatCard(
        title: 'Total Pesanan',
        value: '1,284',
        change: '+12.5%',
        isPositive: true,
        icon: Icons.shopping_cart_rounded,
        gradient: AppTheme.primaryGradient,
        subtitle: 'vs bulan lalu',
      ).cardEntrance(delay: 0.ms),
      StatCard(
        title: 'Total Pendapatan',
        value: 'Rp 284,5M',
        change: '+8.2%',
        isPositive: true,
        icon: Icons.account_balance_wallet_rounded,
        gradient: AppTheme.successGradient,
        subtitle: 'vs bulan lalu',
      ).cardEntrance(delay: 80.ms),
      StatCard(
        title: 'Total Pelanggan',
        value: '4,892',
        change: '+5.1%',
        isPositive: true,
        icon: Icons.people_rounded,
        gradient: AppTheme.infoGradient,
        subtitle: 'pelanggan aktif',
      ).cardEntrance(delay: 160.ms),
      StatCard(
        title: 'Produk Terjual',
        value: '8,471',
        change: '-2.3%',
        isPositive: false,
        icon: Icons.inventory_2_rounded,
        gradient: AppTheme.warningGradient,
        subtitle: 'unit terjual',
      ).cardEntrance(delay: 240.ms),
    ];

    if (role == UserRole.superAdmin) {
      baseCards.addAll([
        StatCard(
          title: 'Total Admin',
          value: '12',
          change: '+2',
          isPositive: true,
          icon: Icons.admin_panel_settings_rounded,
          color: AppTheme.superAdminColor,
          subtitle: 'admin aktif',
        ).cardEntrance(delay: 320.ms),
        StatCard(
          title: 'Tiket Support',
          value: '23',
          change: '-5',
          isPositive: true,
          icon: Icons.support_agent_rounded,
          color: AppTheme.infoColor,
          subtitle: 'belum diselesaikan',
        ).cardEntrance(delay: 320.ms),
      ]);
    }

    return baseCards;
  }

  Widget _buildChartsRow() {
    final isDesktop = MediaQuery.of(context).size.width >= 1024;

    return isDesktop
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: _buildRevenueChart()),
              const SizedBox(width: 16),
              Expanded(flex: 2, child: _buildDonutChart()),
            ],
          )
        : Column(
            children: [
              _buildRevenueChart(),
              const SizedBox(height: 16),
              _buildDonutChart(),
            ],
          );
  }

  Widget _buildRevenueChart() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Grafik Pendapatan',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600)),
                      SizedBox(height: 2),
                      Text('Tren pendapatan 6 bulan terakhir',
                          style: TextStyle(
                              fontSize: 12, color: AppTheme.textMuted)),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.successColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    '+18.2%',
                    style: TextStyle(
                        color: AppTheme.successColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 1,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: AppTheme.borderLight,
                      strokeWidth: 1,
                    ),
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) => Text(
                          '${value.toInt()}M',
                          style: const TextStyle(
                              fontSize: 10, color: AppTheme.textMuted),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const months = [
                            'Jul',
                            'Ags',
                            'Sep',
                            'Okt',
                            'Nov',
                            'Des'
                          ];
                          if (value.toInt() >= 0 &&
                              value.toInt() < months.length) {
                            return Text(
                              months[value.toInt()],
                              style: const TextStyle(
                                  fontSize: 10, color: AppTheme.textMuted),
                            );
                          }
                          return const SizedBox();
                        },
                      ),
                    ),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: const [
                        FlSpot(0, 3.2),
                        FlSpot(1, 4.1),
                        FlSpot(2, 3.8),
                        FlSpot(3, 5.2),
                        FlSpot(4, 4.8),
                        FlSpot(5, 6.4),
                      ],
                      isCurved: true,
                      color: AppTheme.secondaryColor,
                      barWidth: 2.5,
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppTheme.secondaryColor.withOpacity(0.1),
                      ),
                      dotData: FlDotData(
                        getDotPainter: (spot, _, __, ___) => FlDotCirclePainter(
                          radius: 4,
                          color: AppTheme.secondaryColor,
                          strokeWidth: 2,
                          strokeColor: Colors.white,
                        ),
                      ),
                    ),
                    LineChartBarData(
                      spots: const [
                        FlSpot(0, 2.1),
                        FlSpot(1, 2.8),
                        FlSpot(2, 2.5),
                        FlSpot(3, 3.4),
                        FlSpot(4, 3.1),
                        FlSpot(5, 4.2),
                      ],
                      isCurved: true,
                      color: AppTheme.accentColor,
                      barWidth: 2,
                      dashArray: [4, 4],
                      belowBarData: BarAreaData(show: false),
                      dotData: const FlDotData(show: false),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLegend(AppTheme.secondaryColor, 'Pendapatan'),
                const SizedBox(width: 20),
                _buildLegend(AppTheme.accentColor, 'Target', isDashed: true),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend(Color color, String label, {bool isDashed = false}) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 3,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(label,
            style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
      ],
    );
  }

  Widget _buildDonutChart() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Kategori Penjualan',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            const Text('Distribusi per kategori',
                style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
            const SizedBox(height: 20),
            SizedBox(
              height: 180,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 3,
                  centerSpaceRadius: 50,
                  sections: [
                    PieChartSectionData(
                      value: 35,
                      color: AppTheme.secondaryColor,
                      title: '35%',
                      radius: 50,
                      titleStyle: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600),
                    ),
                    PieChartSectionData(
                      value: 25,
                      color: AppTheme.successColor,
                      title: '25%',
                      radius: 50,
                      titleStyle: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600),
                    ),
                    PieChartSectionData(
                      value: 20,
                      color: AppTheme.warningColor,
                      title: '20%',
                      radius: 50,
                      titleStyle: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600),
                    ),
                    PieChartSectionData(
                      value: 20,
                      color: AppTheme.accentColor,
                      title: '20%',
                      radius: 50,
                      titleStyle: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ...[
              _buildCategoryRow(
                  AppTheme.secondaryColor, 'Elektronik', '35%', 'Rp 99.6M'),
              _buildCategoryRow(
                  AppTheme.successColor, 'Fashion', '25%', 'Rp 71.1M'),
              _buildCategoryRow(
                  AppTheme.warningColor, 'Makanan', '20%', 'Rp 56.9M'),
              _buildCategoryRow(
                  AppTheme.accentColor, 'Lainnya', '20%', 'Rp 56.9M'),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryRow(
      Color color, String category, String percent, String amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Text(category, style: const TextStyle(fontSize: 12)),
          const Spacer(),
          Text(percent,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary)),
          const SizedBox(width: 12),
          Text(amount,
              style:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildBottomRow(UserRole role) {
    final isDesktop = MediaQuery.of(context).size.width >= 1024;

    return isDesktop
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildRecentOrders()),
              const SizedBox(width: 16),
              Expanded(child: _buildTopProducts()),
            ],
          )
        : Column(
            children: [
              _buildRecentOrders(),
              const SizedBox(height: 16),
              _buildTopProducts(),
            ],
          );
  }

  Widget _buildRecentOrders() {
    final orders = [
      {
        'id': '#ORD-001',
        'customer': 'Budi Santoso',
        'amount': 'Rp 1.2M',
        'status': 'Selesai',
        'color': AppTheme.successColor
      },
      {
        'id': '#ORD-002',
        'customer': 'Siti Rahayu',
        'amount': 'Rp 850K',
        'status': 'Proses',
        'color': AppTheme.warningColor
      },
      {
        'id': '#ORD-003',
        'customer': 'Ahmad Fauzi',
        'amount': 'Rp 2.1M',
        'status': 'Dikirim',
        'color': AppTheme.infoColor
      },
      {
        'id': '#ORD-004',
        'customer': 'Dewi Kusuma',
        'amount': 'Rp 650K',
        'status': 'Batal',
        'color': AppTheme.errorColor
      },
      {
        'id': '#ORD-005',
        'customer': 'Rizki Pratama',
        'amount': 'Rp 3.4M',
        'status': 'Selesai',
        'color': AppTheme.successColor
      },
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Pesanan Terbaru',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                TextButton(onPressed: () {}, child: const Text('Lihat Semua')),
              ],
            ),
            const SizedBox(height: 12),
            ...orders.map((o) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: (o['color'] as Color).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.receipt_long_rounded,
                            color: o['color'] as Color, size: 18),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(o['id'] as String,
                                style: const TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w600)),
                            Text(o['customer'] as String,
                                style: const TextStyle(
                                    fontSize: 12, color: AppTheme.textMuted)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(o['amount'] as String,
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w700)),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: (o['color'] as Color).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              o['status'] as String,
                              style: TextStyle(
                                color: o['color'] as Color,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildTopProducts() {
    final products = [
      {
        'name': 'iPhone 15 Pro Max',
        'sold': '284 unit',
        'revenue': 'Rp 85.2M',
        'percent': 0.85
      },
      {
        'name': 'MacBook Air M2',
        'sold': '156 unit',
        'revenue': 'Rp 62.4M',
        'percent': 0.62
      },
      {
        'name': 'Samsung Galaxy S24',
        'sold': '198 unit',
        'revenue': 'Rp 49.5M',
        'percent': 0.50
      },
      {
        'name': 'Sony WH-1000XM5',
        'sold': '312 unit',
        'revenue': 'Rp 37.4M',
        'percent': 0.37
      },
      {
        'name': 'iPad Pro 2024',
        'sold': '89 unit',
        'revenue': 'Rp 31.2M',
        'percent': 0.31
      },
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Produk Terlaris',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                TextButton(onPressed: () {}, child: const Text('Lihat Semua')),
              ],
            ),
            const SizedBox(height: 12),
            ...List.generate(products.length, (i) {
              final p = products[i];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppTheme.bgLight,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppTheme.borderLight),
                      ),
                      child: Center(
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textMuted),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p['name'] as String,
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 4),
                          LinearProgressIndicator(
                            value: p['percent'] as double,
                            backgroundColor: AppTheme.borderLight,
                            valueColor: AlwaysStoppedAnimation<Color>(
                                AppTheme.secondaryColor),
                            borderRadius: BorderRadius.circular(4),
                            minHeight: 4,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(p['revenue'] as String,
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w700)),
                        Text(p['sold'] as String,
                            style: const TextStyle(
                                fontSize: 11, color: AppTheme.textMuted)),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildSystemStatus() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Status Sistem',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                    child: _buildSystemItem('Server', '99.9%',
                        AppTheme.successColor, Icons.dns_rounded)),
                Expanded(
                    child: _buildSystemItem('Database', '98.5%',
                        AppTheme.successColor, Icons.storage_rounded)),
                Expanded(
                    child: _buildSystemItem('API', '99.1%',
                        AppTheme.successColor, Icons.api_rounded)),
                Expanded(
                    child: _buildSystemItem('Cache', '85.2%',
                        AppTheme.warningColor, Icons.cached_rounded)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSystemItem(
      String name, String value, Color color, IconData icon) {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(height: 8),
        Text(value,
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w700, color: color)),
        Text(name,
            style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
      ],
    );
  }
}
