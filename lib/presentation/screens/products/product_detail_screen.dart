// Lokasi: flutter_app/lib/presentation/screens/products/product_detail_screen.dart

import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/product_model.dart';
import '../../../data/providers/product_provider.dart';
import '../../../core/network/api_service.dart';
import 'package:provider/provider.dart';

class ProductDetailScreen extends StatefulWidget {
  final int productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  ProductModel? _product;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadProduct());
  }

  Future<void> _loadProduct() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final api = ApiService();
      final data =
          await api.get('/products/${widget.productId}', queryParameters: {});
      setState(() {
        _product = ProductModel.fromJson(data['data'] ?? data);
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        title: Text(_product?.name ?? 'Detail Produk'),
        backgroundColor: AppTheme.surfaceLight,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
        actions: [
          if (_product != null) ...[
            IconButton(
                icon: const Icon(Icons.edit_outlined), onPressed: _editProduct),
            IconButton(
              icon:
                  const Icon(Icons.delete_outline, color: AppTheme.errorColor),
              onPressed: _deleteProduct,
            ),
            const SizedBox(width: 8),
          ]
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _buildError()
              : _buildBody(),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: AppTheme.errorColor),
          const SizedBox(height: 12),
          Text('Gagal memuat produk',
              style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(_error ?? '',
              style:
                  const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
          const SizedBox(height: 16),
          ElevatedButton(
              onPressed: _loadProduct, child: const Text('Coba Lagi')),
        ],
      ),
    );
  }

  Widget _buildBody() {
    final p = _product!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ProductHeader(product: p),
          const SizedBox(height: 20),
          _ProductInfo(product: p),
          const SizedBox(height: 20),
          _StockSection(product: p),
          const SizedBox(height: 20),
          _StockHistory(productId: widget.productId),
        ],
      ),
    );
  }

  void _editProduct() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fitur edit produk segera hadir')),
    );
  }

  void _deleteProduct() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: Text('Yakin ingin menghapus "${_product?.name}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            style:
                ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                final api = ApiService();
                await api.delete('/products/${widget.productId}');
                if (mounted) {
                  context.read<ProductProvider>().fetchProducts();
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Produk berhasil dihapus'),
                        backgroundColor: AppTheme.successColor),
                  );
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text('Gagal hapus: $e'),
                      backgroundColor: AppTheme.errorColor),
                );
              }
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// HEADER — Emoji, Nama, Kategori, Harga, Stok
// ─────────────────────────────────────────────
class _ProductHeader extends StatelessWidget {
  final ProductModel product;
  const _ProductHeader({required this.product});

  @override
  Widget build(BuildContext context) {
    final stockColor = product.isOutOfStock
        ? AppTheme.errorColor
        : product.isLowStock
            ? AppTheme.warningColor
            : AppTheme.successColor;
    final stockLabel = product.isOutOfStock
        ? 'Habis'
        : product.isLowStock
            ? 'Stok Rendah'
            : 'Normal';

    return Container(
      padding: const EdgeInsets.all(24),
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
      child: Row(
        children: [
          // Gambar / Emoji produk
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
                color: AppTheme.bgLight,
                borderRadius: BorderRadius.circular(16)),
            child: product.images.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(product.images.first,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Center(
                            child: Text(product.emoji,
                                style: const TextStyle(fontSize: 48)))),
                  )
                : Center(
                    child: Text(product.emoji,
                        style: const TextStyle(fontSize: 48))),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name,
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary)),
                const SizedBox(height: 4),
                // ✅ Kategori dari categoryName (ProductModel)
                Text(
                  product.categoryName ?? 'Tanpa Kategori',
                  style: const TextStyle(
                      fontSize: 13, color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 8),
                Text('Rp ${_fmt(product.price)}',
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.secondaryColor)),
                if (product.comparePrice != null &&
                    product.comparePrice! > product.price) ...[
                  const SizedBox(height: 2),
                  Row(children: [
                    Text('Rp ${_fmt(product.comparePrice!)}',
                        style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                            decoration: TextDecoration.lineThrough)),
                    const SizedBox(width: 6),
                    if (product.discountPercent != null)
                      _Chip(
                          label: '-${product.discountPercent}%',
                          color: AppTheme.errorColor),
                  ]),
                ],
                const SizedBox(height: 8),
                Row(children: [
                  _Chip(label: 'Stok: ${product.stock}', color: stockColor),
                  const SizedBox(width: 8),
                  _Chip(label: stockLabel, color: stockColor),
                  const SizedBox(width: 8),
                  _Chip(
                    label: product.statusLabel,
                    color: product.isActive
                        ? AppTheme.successColor
                        : AppTheme.textSecondary,
                  ),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// INFO — Detail lengkap produk
// ─────────────────────────────────────────────
class _ProductInfo extends StatelessWidget {
  final ProductModel product;
  const _ProductInfo({required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Text('Informasi Produk',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          ),
          const Divider(height: 1),
          _InfoRow('Nama Produk', product.name),
          _InfoRow('SKU', product.sku ?? '-'),
          // ✅ Source kategori dari categoryName bukan class lama
          _InfoRow('Kategori', product.categoryName ?? 'Tanpa Kategori'),
          _InfoRow('Harga Jual', 'Rp ${_fmt(product.price)}'),
          if (product.comparePrice != null)
            _InfoRow('Harga Coret', 'Rp ${_fmt(product.comparePrice!)}'),
          if (product.costPrice != null)
            _InfoRow('Harga Modal', 'Rp ${_fmt(product.costPrice!)}'),
          _InfoRow('Stok Tersedia', '${product.stock} unit'),
          _InfoRow('Stok Minimum', '${product.minStock} unit'),
          _InfoRow(
              'Berat',
              product.attributes?['weight'] != null
                  ? '${product.attributes!['weight']} gram'
                  : '-'),
          _InfoRow('Status', product.statusLabel),
          _InfoRow('Unggulan', product.isFeatured ? 'Ya' : 'Tidak',
              isLast: true),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// STOK SECTION — Ringkasan stok
// ─────────────────────────────────────────────
class _StockSection extends StatelessWidget {
  final ProductModel product;
  const _StockSection({required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Status Stok',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          Row(children: [
            _StockCard(
                'Stok Saat Ini',
                '${product.stock}',
                Icons.inventory_2_outlined,
                product.isOutOfStock
                    ? AppTheme.errorColor
                    : product.isLowStock
                        ? AppTheme.warningColor
                        : AppTheme.successColor),
            const SizedBox(width: 12),
            _StockCard('Stok Minimum', '${product.minStock}',
                Icons.warning_amber_outlined, AppTheme.warningColor),
            const SizedBox(width: 12),
            _StockCard(
                'Perlu Restock',
                product.isLowStock || product.isOutOfStock ? 'Ya' : 'Tidak',
                Icons.refresh_outlined,
                product.isLowStock || product.isOutOfStock
                    ? AppTheme.errorColor
                    : AppTheme.successColor),
          ]),
        ],
      ),
    );
  }
}

class _StockCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _StockCard(this.label, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 8),
            Text(value,
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w800, color: color)),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(
                    fontSize: 10, color: AppTheme.textSecondary)),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// RIWAYAT STOK — dari API inventory logs
// ─────────────────────────────────────────────
class _StockHistory extends StatefulWidget {
  final int productId;
  const _StockHistory({required this.productId});

  @override
  State<_StockHistory> createState() => _StockHistoryState();
}

class _StockHistoryState extends State<_StockHistory> {
  List<Map<String, dynamic>> _logs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    try {
      final api = ApiService();
      final data = await api
          .get('/inventory/${widget.productId}/logs', queryParameters: {});
      final list = data['data'] as List? ?? [];
      setState(() {
        _logs = list.cast<Map<String, dynamic>>();
        _loading = false;
      });
    } catch (_) {
      // fallback ke dummy jika API belum siap
      setState(() {
        _logs = [
          {
            'type': 'in',
            'quantity_change': 20,
            'notes': 'Restock dari supplier',
            'created_at': '05 Mar 2026'
          },
          {
            'type': 'out',
            'quantity_change': -5,
            'notes': 'Penjualan online',
            'created_at': '04 Mar 2026'
          },
          {
            'type': 'in',
            'quantity_change': 50,
            'notes': 'Restock awal bulan',
            'created_at': '01 Mar 2026'
          },
        ];
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Text('Riwayat Stok',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          ),
          const Divider(height: 1),
          if (_loading)
            const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator()))
          else if (_logs.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                  child: Text('Belum ada riwayat stok',
                      style: TextStyle(color: AppTheme.textSecondary))),
            )
          else
            ..._logs.map((log) {
              final isIn = log['type'] == 'in';
              final color = isIn ? AppTheme.successColor : AppTheme.errorColor;
              final change = log['quantity_change'] ?? 0;
              return ListTile(
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10)),
                  child: Icon(isIn ? Icons.arrow_downward : Icons.arrow_upward,
                      size: 18, color: color),
                ),
                title: Text(
                  '${isIn ? 'Masuk' : 'Keluar'} — ${isIn ? '+' : ''}$change unit',
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600),
                ),
                subtitle: Text(log['notes'] ?? '-',
                    style: const TextStyle(
                        fontSize: 11, color: AppTheme.textSecondary)),
                trailing: Text(
                  log['created_at']?.toString().substring(0, 10) ?? '',
                  style: const TextStyle(
                      fontSize: 11, color: AppTheme.textSecondary),
                ),
              );
            }),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// SHARED WIDGETS
// ─────────────────────────────────────────────
class _InfoRow extends StatelessWidget {
  final String label, value;
  final bool isLast;
  const _InfoRow(this.label, this.value, {this.isLast = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(bottom: BorderSide(color: AppTheme.borderLight)),
      ),
      child: Row(children: [
        SizedBox(
            width: 140,
            child: Text(label,
                style: const TextStyle(
                    fontSize: 12, color: AppTheme.textSecondary))),
        Expanded(
            child: Text(value,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600))),
      ]),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  const _Chip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 11, fontWeight: FontWeight.w700, color: color)),
    );
  }
}

String _fmt(double price) {
  final str = price.toStringAsFixed(0);
  final buf = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    if (i > 0 && (str.length - i) % 3 == 0) buf.write('.');
    buf.write(str[i]);
  }
  return buf.toString();
}
