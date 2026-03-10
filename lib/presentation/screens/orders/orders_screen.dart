// lib/presentation/screens/orders/orders_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/providers/order_provider.dart';
import '../../../data/models/order_model.dart';
import '../../../core/animations/app_animations.dart';
import 'package:flutter_animate/flutter_animate.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});
  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _tabs = [
    'Semua',
    'Pending',
    'Diproses',
    'Dikirim',
    'Selesai',
    'Dibatalkan'
  ];
  final _tabStatus = [
    null,
    'pending',
    'processing',
    'shipped',
    'delivered',
    'cancelled'
  ];
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(_onTabChanged);
    _scrollCtrl.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderProvider>().fetchOrders();
    });
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    context
        .read<OrderProvider>()
        .setFilter(status: _tabStatus[_tabController.index]);
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 200) {
      context.read<OrderProvider>().fetchOrders(loadMore: true);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollCtrl.dispose();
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
      child: Consumer<OrderProvider>(
        builder: (context, provider, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(provider),
              _buildSummaryBar(provider.summary),
              _buildTabBar(),
              Expanded(child: _buildBody(provider)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(OrderProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Manajemen Order',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary)),
                Text('${provider.orders.length} order ditampilkan',
                    style: const TextStyle(
                        fontSize: 13, color: AppTheme.textSecondary)),
              ],
            ),
          ),
          if (provider.state == LoadState.loading)
            const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: AppTheme.secondaryColor)),
          const SizedBox(width: 12),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => provider.fetchOrders(),
            tooltip: 'Refresh',
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryBar(Map<String, dynamic> summary) {
    if (summary.isEmpty) return const SizedBox(height: 12);
    final items = [
      ('Total', summary['total']?.toString() ?? '0', AppTheme.secondaryColor),
      ('Pending', summary['pending']?.toString() ?? '0', AppTheme.warningColor),
      (
        'Diproses',
        summary['processing']?.toString() ?? '0',
        AppTheme.secondaryColor
      ),
      (
        'Dikirim',
        summary['shipped']?.toString() ?? '0',
        const Color(0xFF0288D1)
      ),
      (
        'Selesai',
        summary['delivered']?.toString() ?? '0',
        AppTheme.successColor
      ),
      ('Batal', summary['cancelled']?.toString() ?? '0', AppTheme.errorColor),
    ];
    return Container(
      height: 64,
      margin: const EdgeInsets.fromLTRB(24, 12, 24, 0),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final (label, count, color) = items[i];
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withOpacity(0.2)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(count,
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: color)),
                Text(label,
                    style: TextStyle(
                        fontSize: 10,
                        color: color,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 12, 24, 0),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(10),
      ),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        labelColor: Colors.white,
        unselectedLabelColor: AppTheme.textSecondary,
        indicator: BoxDecoration(
            color: AppTheme.secondaryColor,
            borderRadius: BorderRadius.circular(8)),
        labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        unselectedLabelStyle:
            const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        tabs: _tabs.map((t) => Tab(text: t)).toList(),
        padding: const EdgeInsets.all(4),
        dividerColor: Colors.transparent,
      ),
    );
  }

  Widget _buildBody(OrderProvider provider) {
    if (provider.state == LoadState.loading && provider.orders.isEmpty) {
      return const Center(
          child: CircularProgressIndicator(color: AppTheme.secondaryColor));
    }
    if (provider.state == LoadState.error && provider.orders.isEmpty) {
      return _buildError(provider);
    }
    if (provider.orders.isEmpty) {
      return _buildEmpty();
    }
    return ListView.builder(
      controller: _scrollCtrl,
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      itemCount: provider.orders.length + (provider.hasMore ? 1 : 0),
      itemBuilder: (_, i) {
        if (i == provider.orders.length) {
          return const Center(
              child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(strokeWidth: 2)));
        }
        return _OrderCard(
          order: provider.orders[i],
          onUpdateStatus: (id, status) async {
            final ok =
                await provider.updateStatus(id, status); // <-- tanpa .animate()
            if (ok && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('Status diperbarui ke "$status"'),
                backgroundColor: AppTheme.successColor,
              ));
            }
          },
        );
      },
    );
  }

  Widget _buildError(OrderProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.cloud_off_rounded,
              size: 56, color: AppTheme.textMuted),
          const SizedBox(height: 12),
          const Text('Gagal memuat data',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(provider.error ?? '',
              style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
              textAlign: TextAlign.center),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => provider.fetchOrders(),
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: const Text('Coba Lagi'),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.secondaryColor,
                foregroundColor: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() => const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long_outlined,
                size: 56, color: AppTheme.textMuted),
            SizedBox(height: 12),
            Text('Belum ada order',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary)),
            SizedBox(height: 6),
            Text('Order akan muncul di sini',
                style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
          ],
        ),
      );
}

// ─── Order Card ──────────────────────────────────────────────────────────────
class _OrderCard extends StatelessWidget {
  final OrderModel order;
  final Future<void> Function(int id, String status) onUpdateStatus;
  const _OrderCard({required this.order, required this.onUpdateStatus});

  Color get _statusColor => switch (order.status) {
        'pending' => AppTheme.warningColor,
        'processing' => AppTheme.secondaryColor,
        'shipped' => const Color(0xFF0288D1),
        'delivered' => AppTheme.successColor,
        'cancelled' => AppTheme.errorColor,
        'refunded' => AppTheme.textMuted,
        _ => AppTheme.textMuted,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2))
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => Navigator.pushNamed(context, '/orders/${order.id}'),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Row 1: order number + status badge
                Row(
                  children: [
                    Text(order.orderNumber,
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary)),
                    const Spacer(),
                    _StatusBadge(label: order.statusLabel, color: _statusColor),
                    const SizedBox(width: 6),
                    _StatusBadge(
                      label: order.paymentLabel,
                      color: order.paymentStatus == 'paid'
                          ? AppTheme.successColor
                          : AppTheme.errorColor,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Row 2: customer + date
                Row(
                  children: [
                    const Icon(Icons.person_outline_rounded,
                        size: 14, color: AppTheme.textMuted),
                    const SizedBox(width: 4),
                    Text(order.customer?.name ?? 'Customer',
                        style: const TextStyle(
                            fontSize: 13, color: AppTheme.textSecondary)),
                    const Spacer(),
                    Text(
                        order.createdAt.length >= 10
                            ? order.createdAt.substring(0, 10)
                            : order.createdAt,
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.textMuted)),
                  ],
                ),
                const SizedBox(height: 8),
                const Divider(height: 1, color: AppTheme.borderLight),
                const SizedBox(height: 8),
                // Row 3: items + total + actions
                Row(
                  children: [
                    Text('${order.items.length} item',
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.textMuted)),
                    const Spacer(),
                    Text('Rp ${_fmt(order.totalAmount)}',
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary)),
                    const SizedBox(width: 12),
                    _QuickActions(order: order, onUpdate: onUpdateStatus),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  const _StatusBadge({required this.label, required this.color});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20)),
        child: Text(label,
            style: TextStyle(
                fontSize: 10, fontWeight: FontWeight.w700, color: color)),
      );
}

class _QuickActions extends StatelessWidget {
  final OrderModel order;
  final Future<void> Function(int, String) onUpdate;
  const _QuickActions({required this.order, required this.onUpdate});

  @override
  Widget build(BuildContext context) {
    final nextActions = <(String, String, Color)>[];
    switch (order.status) {
      case 'pending':
        nextActions.addAll([
          ('Proses', 'processing', AppTheme.secondaryColor),
          ('Batal', 'cancelled', AppTheme.errorColor)
        ]);
        break;
      case 'processing':
        nextActions.add(('Kirim', 'shipped', const Color(0xFF0288D1)));
        break;
      case 'shipped':
        nextActions.add(('Terima', 'delivered', AppTheme.successColor));
        break;
    }
    if (nextActions.isEmpty) return const SizedBox.shrink();
    return Row(
      children: nextActions.map((a) {
        final (label, status, color) = a;
        return Padding(
          padding: const EdgeInsets.only(left: 6),
          child: OutlinedButton(
            onPressed: () => onUpdate(order.id, status),
            style: OutlinedButton.styleFrom(
              foregroundColor: color,
              side: BorderSide(color: color),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              minimumSize: Size.zero,
            ),
            child: Text(label,
                style:
                    const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
          ),
        );
      }).toList(),
    );
  }
}

String _fmt(double price) {
  final str = price.toInt().toString();
  final buf = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    if (i > 0 && (str.length - i) % 3 == 0) buf.write('.');
    buf.write(str[i]);
  }
  return buf.toString();
}
