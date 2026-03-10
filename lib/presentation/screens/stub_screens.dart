// lib/presentation/screens/products/products_screen.dart
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});
  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final _products = [
    {'id': 1, 'name': 'iPhone 15 Pro Max', 'category': 'Elektronik', 'price': 'Rp 24.999.000', 'stock': 45, 'status': 'active', 'image': '📱'},
    {'id': 2, 'name': 'MacBook Air M2', 'category': 'Elektronik', 'price': 'Rp 18.499.000', 'stock': 12, 'status': 'active', 'image': '💻'},
    {'id': 3, 'name': 'Samsung Galaxy S24', 'category': 'Elektronik', 'price': 'Rp 14.999.000', 'stock': 28, 'status': 'active', 'image': '📱'},
    {'id': 4, 'name': 'Sony WH-1000XM5', 'category': 'Audio', 'price': 'Rp 4.999.000', 'stock': 0, 'status': 'out_of_stock', 'image': '🎧'},
    {'id': 5, 'name': 'iPad Pro 2024', 'category': 'Elektronik', 'price': 'Rp 16.499.000', 'stock': 8, 'status': 'active', 'image': '📱'},
    {'id': 6, 'name': 'Kemeja Batik Premium', 'category': 'Fashion', 'price': 'Rp 299.000', 'stock': 150, 'status': 'active', 'image': '👔'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Manajemen Produk', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                  Text('Kelola produk dan inventori Anda', style: TextStyle(color: AppTheme.textSecondary)),
                ])),
                ElevatedButton.icon(onPressed: () {}, icon: const Icon(Icons.add_rounded, size: 16), label: const Text('Tambah Produk')),
              ],
            ),
            const SizedBox(height: 20),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: MediaQuery.of(context).size.width >= 1024 ? 4 : MediaQuery.of(context).size.width >= 768 ? 3 : 2,
                crossAxisSpacing: 16, mainAxisSpacing: 16, childAspectRatio: 0.8,
              ),
              itemCount: _products.length,
              itemBuilder: (ctx, i) {
                final p = _products[i];
                final isOutOfStock = p['status'] == 'out_of_stock';
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity, height: 100,
                          decoration: BoxDecoration(color: AppTheme.bgLight, borderRadius: BorderRadius.circular(10)),
                          child: Center(child: Text(p['image'] as String, style: const TextStyle(fontSize: 48))),
                        ),
                        const SizedBox(height: 12),
                        Text(p['name'] as String, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600), maxLines: 2, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 4),
                        Text(p['category'] as String, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                        const Spacer(),
                        Text(p['price'] as String, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.secondaryColor)),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: isOutOfStock ? AppTheme.errorColor.withOpacity(0.1) : AppTheme.successColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                isOutOfStock ? 'Habis' : 'Stok: ${p['stock']}',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: isOutOfStock ? AppTheme.errorColor : AppTheme.successColor),
                              ),
                            ),
                            const Spacer(),
                            IconButton(onPressed: () {}, icon: const Icon(Icons.edit_rounded, size: 16), padding: EdgeInsets.zero, constraints: const BoxConstraints()),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// lib/presentation/screens/products/product_detail_screen.dart
class ProductDetailScreen extends StatelessWidget {
  final int productId;
  const ProductDetailScreen({super.key, required this.productId});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Text('Detail Produk #$productId', style: const TextStyle(fontSize: 20))),
    );
  }
}

// lib/presentation/screens/users/user_detail_screen.dart
class UserDetailScreen extends StatelessWidget {
  final int userId;
  const UserDetailScreen({super.key, required this.userId});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Text('Detail Pengguna #$userId', style: const TextStyle(fontSize: 20))),
    );
  }
}

// lib/presentation/screens/orders/orders_screen.dart
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final orders = [
      {'id': '#ORD-2024-001', 'customer': 'Budi Santoso', 'date': '01 Jan 2024', 'amount': 'Rp 2.499.000', 'items': 3, 'status': 'Selesai', 'statusColor': AppTheme.successColor},
      {'id': '#ORD-2024-002', 'customer': 'Siti Rahayu', 'date': '02 Jan 2024', 'amount': 'Rp 849.000', 'items': 1, 'status': 'Dikirim', 'statusColor': AppTheme.infoColor},
      {'id': '#ORD-2024-003', 'customer': 'Ahmad Fauzi', 'date': '03 Jan 2024', 'amount': 'Rp 4.999.000', 'items': 2, 'status': 'Proses', 'statusColor': AppTheme.warningColor},
      {'id': '#ORD-2024-004', 'customer': 'Dewi Kusuma', 'date': '04 Jan 2024', 'amount': 'Rp 299.000', 'items': 1, 'status': 'Dibatalkan', 'statusColor': AppTheme.errorColor},
    ];
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Manajemen Pesanan', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                Text('Pantau dan kelola semua pesanan', style: TextStyle(color: AppTheme.textSecondary)),
              ])),
            ]),
            const SizedBox(height: 20),
            Card(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(color: AppTheme.bgLight, borderRadius: BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16))),
                    child: const Row(
                      children: [
                        Expanded(flex: 2, child: Text('ID PESANAN', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.textMuted, letterSpacing: 0.5))),
                        Expanded(flex: 2, child: Text('PELANGGAN', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.textMuted, letterSpacing: 0.5))),
                        Expanded(child: Text('TANGGAL', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.textMuted, letterSpacing: 0.5))),
                        Expanded(child: Text('TOTAL', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.textMuted, letterSpacing: 0.5))),
                        Expanded(child: Text('STATUS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.textMuted, letterSpacing: 0.5))),
                        Expanded(child: Text('AKSI', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.textMuted, letterSpacing: 0.5))),
                      ],
                    ),
                  ),
                  ...orders.map((o) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppTheme.borderLight))),
                    child: Row(
                      children: [
                        Expanded(flex: 2, child: Text(o['id'] as String, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.secondaryColor))),
                        Expanded(flex: 2, child: Text(o['customer'] as String, style: const TextStyle(fontSize: 13))),
                        Expanded(child: Text(o['date'] as String, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted))),
                        Expanded(child: Text(o['amount'] as String, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700))),
                        Expanded(child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: (o['statusColor'] as Color).withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                          child: Text(o['status'] as String, style: TextStyle(color: o['statusColor'] as Color, fontSize: 11, fontWeight: FontWeight.w600)),
                        )),
                        Expanded(child: TextButton(onPressed: () {}, child: const Text('Detail'))),
                      ],
                    ),
                  )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// lib/presentation/screens/orders/order_detail_screen.dart
class OrderDetailScreen extends StatelessWidget {
  final int orderId;
  const OrderDetailScreen({super.key, required this.orderId});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Text('Detail Pesanan #$orderId', style: const TextStyle(fontSize: 20))),
    );
  }
}

// lib/presentation/screens/reports/reports_screen.dart
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Laporan & Analitik', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Text('Analisis mendalam performa bisnis Anda', style: TextStyle(color: AppTheme.textSecondary)),
            const SizedBox(height: 24),
            GridView.count(
              shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2, crossAxisSpacing: 16, mainAxisSpacing: 16, childAspectRatio: 2,
              children: [
                _buildReportCard('Laporan Penjualan', 'Analisis tren dan performa penjualan', Icons.trending_up_rounded, AppTheme.secondaryColor),
                _buildReportCard('Laporan Keuangan', 'Ringkasan arus kas dan keuntungan', Icons.account_balance_rounded, AppTheme.successColor),
                _buildReportCard('Laporan Inventori', 'Status stok dan pergerakan barang', Icons.inventory_2_rounded, AppTheme.warningColor),
                _buildReportCard('Laporan Pengguna', 'Aktivitas dan pertumbuhan pengguna', Icons.people_rounded, AppTheme.infoColor),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportCard(String title, String desc, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(width: 48, height: 48, decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color, size: 24)),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(desc, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
            ])),
            const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppTheme.textMuted),
          ],
        ),
      ),
    );
  }
}

// lib/presentation/screens/settings/settings_screen.dart
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final sections = [
      {'title': 'Umum', 'items': [
        {'icon': Icons.language_rounded, 'label': 'Bahasa', 'value': 'Indonesia'},
        {'icon': Icons.dark_mode_rounded, 'label': 'Tema', 'value': 'Terang'},
        {'icon': Icons.notifications_rounded, 'label': 'Notifikasi', 'value': 'Aktif'},
      ]},
      {'title': 'Keamanan', 'items': [
        {'icon': Icons.lock_rounded, 'label': 'Ubah Password', 'value': ''},
        {'icon': Icons.phonelink_lock_rounded, 'label': '2FA', 'value': 'Tidak Aktif'},
        {'icon': Icons.history_rounded, 'label': 'Riwayat Login', 'value': ''},
      ]},
      {'title': 'Sistem', 'items': [
        {'icon': Icons.backup_rounded, 'label': 'Backup Otomatis', 'value': 'Aktif'},
        {'icon': Icons.update_rounded, 'label': 'Versi Aplikasi', 'value': 'v1.0.0'},
        {'icon': Icons.info_outline_rounded, 'label': 'Tentang', 'value': ''},
      ]},
    ];
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Pengaturan', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Text('Konfigurasi aplikasi sesuai kebutuhan', style: TextStyle(color: AppTheme.textSecondary)),
            const SizedBox(height: 24),
            ...sections.map((section) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(section['title'] as String, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textMuted, letterSpacing: 1))),
                Card(
                  child: Column(
                    children: (section['items'] as List).asMap().entries.map((e) {
                      final item = e.value as Map<String, dynamic>;
                      return ListTile(
                        leading: Icon(item['icon'] as IconData, color: AppTheme.secondaryColor, size: 20),
                        title: Text(item['label'] as String, style: const TextStyle(fontSize: 14)),
                        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                          if ((item['value'] as String).isNotEmpty) Text(item['value'] as String, style: const TextStyle(fontSize: 13, color: AppTheme.textMuted)),
                          const SizedBox(width: 4),
                          const Icon(Icons.chevron_right_rounded, size: 18, color: AppTheme.textMuted),
                        ]),
                        onTap: () {},
                      );
                    }).toList(),
                  ),
                ),
              ],
            )),
          ],
        ),
      ),
    );
  }
}

// lib/presentation/screens/profile/profile_screen.dart
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Profil Saya', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  children: [
                    CircleAvatar(radius: 50, backgroundColor: AppTheme.secondaryColor.withOpacity(0.1), child: const Text('B', style: TextStyle(fontSize: 40, fontWeight: FontWeight.w700, color: AppTheme.secondaryColor))),
                    const SizedBox(height: 16),
                    const Text('Budi Santoso', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    const Text('budi@example.com', style: TextStyle(color: AppTheme.textSecondary)),
                    const SizedBox(height: 8),
                    Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6), decoration: BoxDecoration(color: AppTheme.superAdminColor.withOpacity(0.1), borderRadius: BorderRadius.circular(20)), child: const Text('Super Admin', style: TextStyle(color: AppTheme.superAdminColor, fontWeight: FontWeight.w600))),
                    const SizedBox(height: 28),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                      _buildStat('284', 'Pesanan'),
                      _buildStat('12', 'Produk'),
                      _buildStat('98%', 'Akurasi'),
                    ]),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Informasi Pribadi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 20),
                    _buildField('Nama Lengkap', 'Budi Santoso'),
                    _buildField('Email', 'budi@example.com'),
                    _buildField('No. Telepon', '+62 812-3456-7890'),
                    _buildField('Bergabung', '01 Januari 2024'),
                    const SizedBox(height: 20),
                    SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () {}, child: const Text('Simpan Perubahan'))),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(String value, String label) {
    return Column(children: [
      Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
      Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
    ]);
  }

  Widget _buildField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textMuted)),
        const SizedBox(height: 6),
        TextFormField(initialValue: value, decoration: const InputDecoration()),
      ]),
    );
  }
}
