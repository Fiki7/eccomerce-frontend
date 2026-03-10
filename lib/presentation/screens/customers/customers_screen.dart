// Lokasi: flutter_app/lib/presentation/screens/customers/customers_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/providers/customer_provider.dart';
import '../../../data/models/customer_model.dart';
import '../../../data/providers/auth_provider.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});
  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final _searchCtrl = TextEditingController();
  String _filter = 'Semua';
  bool _loading = true;

  final _filters = ['Semua', 'Aktif', 'Non-Aktif', 'VIP', 'Baru'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    _searchCtrl.addListener(() {
      if (_searchCtrl.text.length != 1) _load();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      context.read<CustomerProvider>().setFilter(
            search: _searchCtrl.text.isEmpty ? null : _searchCtrl.text,
          );
    } catch (_) {}
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CustomerProvider>();
    final customers = provider.customers;
    final isAdmin = context.watch<AuthProvider>().isAdmin;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Header
        Row(children: [
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const Text('Manajemen Pelanggan',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary)),
                Text('${customers.length} pelanggan terdaftar',
                    style: const TextStyle(
                        fontSize: 13, color: AppTheme.textSecondary)),
              ])),
          if (isAdmin)
            ElevatedButton.icon(
              icon: const Icon(Icons.person_add_outlined, size: 16),
              label: const Text('Tambah Pelanggan'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.secondaryColor,
                  foregroundColor: Colors.white),
              onPressed: () => _showAddCustomerDialog(context),
            ),
        ]),
        const SizedBox(height: 20),

        // Stats Row
        Row(children: [
          _StatCard('Total Pelanggan', '${customers.length}',
              Icons.people_outline, const Color(0xFF4F46E5)),
          const SizedBox(width: 12),
          _StatCard('Aktif', '${customers.where((c) => c.isActive).length}',
              Icons.check_circle_outline, AppTheme.successColor),
          const SizedBox(width: 12),
          _StatCard('Baru Bulan Ini', '${(customers.length * 0.12).toInt()}',
              Icons.person_add_outlined, const Color(0xFF3B82F6)),
          const SizedBox(width: 12),
          _StatCard(
              'VIP (>5M)',
              '${customers.where((c) => c.totalSpent > 5000000).length}',
              Icons.star_outline,
              const Color(0xFFEAB308)),
        ]),
        const SizedBox(height: 20),

        // Search + Filter
        Row(children: [
          Expanded(
              child: TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: 'Cari nama, email, telepon...',
              prefixIcon: const Icon(Icons.search, size: 18),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppTheme.borderLight)),
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              filled: true,
              fillColor: AppTheme.surfaceLight,
            ),
          )),
          const SizedBox(width: 12),
          ..._filters.map((f) => Padding(
                padding: const EdgeInsets.only(right: 6),
                child: FilterChip(
                  label: Text(f,
                      style: TextStyle(
                          fontSize: 12,
                          color: _filter == f
                              ? Colors.white
                              : AppTheme.textSecondary)),
                  selected: _filter == f,
                  onSelected: (_) => setState(() {
                    _filter = f;
                    _load();
                  }),
                  selectedColor: AppTheme.secondaryColor,
                  backgroundColor: AppTheme.surfaceLight,
                  side: BorderSide(
                      color: _filter == f
                          ? AppTheme.secondaryColor
                          : AppTheme.borderLight),
                  showCheckmark: false,
                ),
              )),
          IconButton(
              icon: const Icon(Icons.refresh_outlined, size: 18),
              onPressed: _load,
              tooltip: 'Refresh'),
        ]),
        const SizedBox(height: 16),

        // Table
        Container(
          decoration: BoxDecoration(
              color: AppTheme.surfaceLight,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.borderLight)),
          child: _loading
              ? const Padding(
                  padding: EdgeInsets.all(48),
                  child: Center(child: CircularProgressIndicator()))
              : customers.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(48),
                      child: Center(
                          child: Column(children: [
                        Icon(Icons.people_outline,
                            size: 48, color: AppTheme.textSecondary),
                        SizedBox(height: 12),
                        Text('Belum ada pelanggan',
                            style: TextStyle(color: AppTheme.textSecondary)),
                      ])))
                  : Column(children: [
                      // Table Header
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                        decoration: const BoxDecoration(
                          color: AppTheme.bgLight,
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(14)),
                        ),
                        child: const Row(children: [
                          Expanded(
                              flex: 3,
                              child: Text('Pelanggan',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textSecondary))),
                          Expanded(
                              flex: 2,
                              child: Text('Kontak',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textSecondary))),
                          Expanded(
                              flex: 1,
                              child: Text('Pesanan',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textSecondary))),
                          Expanded(
                              flex: 2,
                              child: Text('Total Belanja',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textSecondary))),
                          Expanded(
                              flex: 1,
                              child: Text('Status',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textSecondary))),
                          SizedBox(
                              width: 80,
                              child: Text('Aksi',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textSecondary))),
                        ]),
                      ),
                      // Rows
                      ...customers.take(20).map((c) => _CustomerRow(
                            customer: c,
                            isAdmin: isAdmin,
                            onTap: () => Navigator.pushNamed(
                                context, '/customers/${c.id}'),
                            onDelete: isAdmin
                                ? () => _confirmDelete(context, c)
                                : null,
                          )),
                    ]),
        ),

        // Load More
        if (!_loading && context.watch<CustomerProvider>().hasMore)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Center(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.expand_more, size: 16),
                label: const Text('Muat Lebih Banyak'),
                onPressed: () => context
                    .read<CustomerProvider>()
                    .fetchCustomers(loadMore: true),
              ),
            ),
          ),
      ]),
    );
  }

  void _showAddCustomerDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: const Text('Tambah Pelanggan',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              content: Column(mainAxisSize: MainAxisSize.min, children: [
                _FormField('Nama Lengkap', nameCtrl),
                const SizedBox(height: 12),
                _FormField('Email', emailCtrl,
                    keyboard: TextInputType.emailAddress),
                const SizedBox(height: 12),
                _FormField('Nomor Telepon', phoneCtrl,
                    keyboard: TextInputType.phone),
              ]),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Batal')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.secondaryColor,
                      foregroundColor: Colors.white),
                  onPressed: () async {
                    Navigator.pop(ctx);
                    try {
                      await context.read<CustomerProvider>().createCustomer({
                        'name': nameCtrl.text,
                        'email': emailCtrl.text,
                        'phone': phoneCtrl.text,
                      });
                      _load();
                    } catch (_) {}
                  },
                  child: const Text('Simpan'),
                ),
              ],
            ));
  }

  void _confirmDelete(BuildContext context, CustomerModel c) {
    showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
              title: const Text('Hapus Pelanggan?'),
              content: Text('Yakin ingin menghapus ${c.name}?'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Batal')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.errorColor,
                      foregroundColor: Colors.white),
                  onPressed: () async {
                    Navigator.pop(ctx);
                    try {
                      await context
                          .read<CustomerProvider>()
                          .deleteCustomer(c.id);
                      _load();
                    } catch (_) {}
                  },
                  child: const Text('Hapus'),
                ),
              ],
            ));
  }
}

// ── Widgets ───────────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _StatCard(this.label, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) => Expanded(
          child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: color.withOpacity(0.07),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.2))),
        child: Row(children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value,
                style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w800, color: color)),
            Text(label,
                style: const TextStyle(
                    fontSize: 11, color: AppTheme.textSecondary)),
          ]),
        ]),
      ));
}

class _CustomerRow extends StatelessWidget {
  final CustomerModel customer;
  final bool isAdmin;
  final VoidCallback onTap;
  final VoidCallback? onDelete;
  const _CustomerRow(
      {required this.customer,
      required this.isAdmin,
      required this.onTap,
      this.onDelete});

  String _formatRupiah(double v) {
    if (v >= 1000000) return 'Rp ${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return 'Rp ${(v / 1000).toStringAsFixed(0)}K';
    return 'Rp ${v.toStringAsFixed(0)}';
  }

  Color get _segmentColor {
    if (customer.totalSpent > 5000000) return const Color(0xFFEAB308);
    if (customer.totalSpent > 1000000) return AppTheme.secondaryColor;
    return AppTheme.successColor;
  }

  String get _segmentLabel {
    if (customer.totalSpent > 5000000) return 'VIP';
    if (customer.totalSpent > 1000000) return 'Loyal';
    return 'Regular';
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppTheme.borderLight))),
        child: Row(children: [
          Expanded(
              flex: 3,
              child: Row(children: [
                CircleAvatar(
                    radius: 18,
                    backgroundColor: AppTheme.secondaryColor.withOpacity(0.1),
                    child: Text(customer.name[0].toUpperCase(),
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.secondaryColor,
                            fontSize: 14))),
                const SizedBox(width: 10),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(customer.name,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600)),
                      Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                              color: _segmentColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10)),
                          child: Text(_segmentLabel,
                              style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: _segmentColor))),
                    ])),
              ])),
          Expanded(
              flex: 2,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(customer.email,
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.textSecondary),
                        overflow: TextOverflow.ellipsis),
                    if (customer.phone != null)
                      Text(customer.phone!,
                          style: const TextStyle(
                              fontSize: 11, color: AppTheme.textSecondary)),
                  ])),
          Expanded(
              flex: 1,
              child: Text('${customer.orderCount} pesanan',
                  style: const TextStyle(fontSize: 12))),
          Expanded(
              flex: 2,
              child: Text(_formatRupiah(customer.totalSpent),
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.successColor))),
          Expanded(
              flex: 1,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: (customer.isActive
                          ? AppTheme.successColor
                          : AppTheme.errorColor)
                      .withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(customer.isActive ? 'Aktif' : 'Non-Aktif',
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: customer.isActive
                            ? AppTheme.successColor
                            : AppTheme.errorColor)),
              )),
          SizedBox(
              width: 80,
              child: Row(children: [
                IconButton(
                    icon: const Icon(Icons.visibility_outlined,
                        size: 16, color: AppTheme.secondaryColor),
                    onPressed: onTap,
                    tooltip: 'Detail'),
                if (onDelete != null)
                  IconButton(
                      icon: const Icon(Icons.delete_outline,
                          size: 16, color: AppTheme.errorColor),
                      onPressed: onDelete,
                      tooltip: 'Hapus'),
              ])),
        ]),
      ),
    );
  }
}

class _FormField extends StatelessWidget {
  final String label;
  final TextEditingController ctrl;
  final TextInputType keyboard;
  const _FormField(this.label, this.ctrl, {this.keyboard = TextInputType.text});

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary)),
        const SizedBox(height: 4),
        TextField(
            controller: ctrl,
            keyboardType: keyboard,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppTheme.borderLight)),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            )),
      ]);
}
