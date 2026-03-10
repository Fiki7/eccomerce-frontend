// lib/presentation/screens/inventory/inventory_screen.dart
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

// ════════════════════════════════════════════════════════════════════════════
// MODEL
// ════════════════════════════════════════════════════════════════════════════
class _InventoryItem {
  final int id;
  final String name, category, supplier, sku, emoji;
  final int stock, minStock, maxStock;
  final double buyPrice, sellPrice;
  final String status;
  const _InventoryItem({
    required this.id,
    required this.name,
    required this.category,
    required this.supplier,
    required this.sku,
    required this.emoji,
    required this.stock,
    required this.minStock,
    required this.maxStock,
    required this.buyPrice,
    required this.sellPrice,
    required this.status,
  });
  String get stockStatus => stock == 0
      ? 'Habis'
      : stock <= minStock
          ? 'Rendah'
          : 'Normal';
  Color get stockColor => stock == 0
      ? AppTheme.errorColor
      : stock <= minStock
          ? AppTheme.warningColor
          : AppTheme.successColor;
}

class _StockLog {
  final String product, type, note, date, user;
  final int qty, before, after;
  const _StockLog(
      {required this.product,
      required this.type,
      required this.note,
      required this.date,
      required this.user,
      required this.qty,
      required this.before,
      required this.after});
}

final _items = [
  const _InventoryItem(
      id: 1,
      name: 'iPhone 15 Pro Max',
      category: 'Elektronik',
      supplier: 'PT Global Tech',
      sku: 'IPHN15PM',
      emoji: '📱',
      stock: 45,
      minStock: 10,
      maxStock: 100,
      buyPrice: 22000000,
      sellPrice: 24999000,
      status: 'active'),
  const _InventoryItem(
      id: 2,
      name: 'MacBook Air M2',
      category: 'Elektronik',
      supplier: 'PT Global Tech',
      sku: 'MBA-M2',
      emoji: '💻',
      stock: 12,
      minStock: 5,
      maxStock: 50,
      buyPrice: 16000000,
      sellPrice: 18499000,
      status: 'active'),
  const _InventoryItem(
      id: 3,
      name: 'Samsung Galaxy S24',
      category: 'Elektronik',
      supplier: 'PT Global Tech',
      sku: 'SGS24',
      emoji: '📱',
      stock: 28,
      minStock: 10,
      maxStock: 80,
      buyPrice: 13000000,
      sellPrice: 14999000,
      status: 'active'),
  const _InventoryItem(
      id: 4,
      name: 'Sony WH-1000XM5',
      category: 'Audio',
      supplier: 'PT Global Tech',
      sku: 'SWXM5',
      emoji: '🎧',
      stock: 0,
      minStock: 5,
      maxStock: 30,
      buyPrice: 4000000,
      sellPrice: 4999000,
      status: 'active'),
  const _InventoryItem(
      id: 5,
      name: 'Apple Watch S9',
      category: 'Wearable',
      supplier: 'PT Global Tech',
      sku: 'AWS9',
      emoji: '⌚',
      stock: 67,
      minStock: 10,
      maxStock: 100,
      buyPrice: 7000000,
      sellPrice: 8499000,
      status: 'active'),
  const _InventoryItem(
      id: 6,
      name: 'Canon EOS R50',
      category: 'Kamera',
      supplier: 'CV Sumber Jaya',
      sku: 'CEOSR50',
      emoji: '📷',
      stock: 15,
      minStock: 5,
      maxStock: 40,
      buyPrice: 11000000,
      sellPrice: 12999000,
      status: 'active'),
  const _InventoryItem(
      id: 7,
      name: 'LG UltraWide 34"',
      category: 'Monitor',
      supplier: 'CV Sumber Jaya',
      sku: 'LGUW34',
      emoji: '🖥️',
      stock: 8,
      minStock: 10,
      maxStock: 30,
      buyPrice: 8500000,
      sellPrice: 9799000,
      status: 'active'),
  const _InventoryItem(
      id: 8,
      name: 'PlayStation 5',
      category: 'Gaming',
      supplier: 'PT Maju Bersama',
      sku: 'PS5',
      emoji: '🎮',
      stock: 22,
      minStock: 5,
      maxStock: 50,
      buyPrice: 7500000,
      sellPrice: 8999000,
      status: 'active'),
  const _InventoryItem(
      id: 9,
      name: 'Kemeja Batik Tulis',
      category: 'Fashion',
      supplier: 'CV Fashion Nusantara',
      sku: 'KBATIK',
      emoji: '👔',
      stock: 80,
      minStock: 20,
      maxStock: 200,
      buyPrice: 200000,
      sellPrice: 349000,
      status: 'active'),
  const _InventoryItem(
      id: 10,
      name: 'Nike Air Max 270',
      category: 'Olahraga',
      supplier: 'PT Maju Bersama',
      sku: 'NAM270',
      emoji: '👟',
      stock: 3,
      minStock: 10,
      maxStock: 60,
      buyPrice: 1200000,
      sellPrice: 1499000,
      status: 'active'),
  const _InventoryItem(
      id: 11,
      name: 'Whey Protein ON Gold',
      category: 'Kesehatan',
      supplier: 'PT Maju Bersama',
      sku: 'WPONG',
      emoji: '💪',
      stock: 0,
      minStock: 10,
      maxStock: 50,
      buyPrice: 380000,
      sellPrice: 459000,
      status: 'active'),
  const _InventoryItem(
      id: 12,
      name: 'Smart TV Samsung 55"',
      category: 'Elektronik',
      supplier: 'PT Global Tech',
      sku: 'STV55',
      emoji: '📺',
      stock: 0,
      minStock: 3,
      maxStock: 20,
      buyPrice: 7500000,
      sellPrice: 8999000,
      status: 'inactive'),
];

final _logs = [
  const _StockLog(
      product: 'iPhone 15 Pro Max',
      type: 'in',
      qty: 20,
      before: 25,
      after: 45,
      note: 'Restock dari supplier',
      date: '06 Mar 2026',
      user: 'Admin Budi'),
  const _StockLog(
      product: 'MacBook Air M2',
      type: 'out',
      qty: 3,
      before: 15,
      after: 12,
      note: 'Terjual order #ORD-001',
      date: '06 Mar 2026',
      user: 'Sistem'),
  const _StockLog(
      product: 'Sony WH-1000XM5',
      type: 'out',
      qty: 2,
      before: 2,
      after: 0,
      note: 'Terjual order #ORD-003',
      date: '05 Mar 2026',
      user: 'Sistem'),
  const _StockLog(
      product: 'LG UltraWide 34"',
      type: 'adj',
      qty: -2,
      before: 10,
      after: 8,
      note: 'Koreksi stok fisik',
      date: '05 Mar 2026',
      user: 'Admin Sari'),
  const _StockLog(
      product: 'Nike Air Max 270',
      type: 'in',
      qty: 10,
      before: 0,
      after: 10,
      note: 'Restock mendesak',
      date: '04 Mar 2026',
      user: 'Admin Budi'),
  const _StockLog(
      product: 'Canon EOS R50',
      type: 'out',
      qty: 1,
      before: 16,
      after: 15,
      note: 'Terjual order #ORD-006',
      date: '04 Mar 2026',
      user: 'Sistem'),
  const _StockLog(
      product: 'Samsung Galaxy S24',
      type: 'in',
      qty: 15,
      before: 13,
      after: 28,
      note: 'Restock bulanan',
      date: '03 Mar 2026',
      user: 'Admin Budi'),
  const _StockLog(
      product: 'PlayStation 5',
      type: 'out',
      qty: 3,
      before: 25,
      after: 22,
      note: 'Terjual batch order',
      date: '02 Mar 2026',
      user: 'Sistem'),
];

// ════════════════════════════════════════════════════════════════════════════
// SCREEN
// ════════════════════════════════════════════════════════════════════════════
class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});
  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  String _search = '';
  String _filterStatus = 'Semua';

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  List<_InventoryItem> get _filtered => _items.where((i) {
        final q = _search.toLowerCase();
        final matchQ = q.isEmpty ||
            i.name.toLowerCase().contains(q) ||
            i.sku.toLowerCase().contains(q) ||
            i.category.toLowerCase().contains(q);
        final matchF = _filterStatus == 'Semua' ||
            (_filterStatus == 'Normal' && i.stockStatus == 'Normal') ||
            (_filterStatus == 'Rendah' && i.stockStatus == 'Rendah') ||
            (_filterStatus == 'Habis' && i.stockStatus == 'Habis');
        return matchQ && matchF;
      }).toList();

  int get _totalNilai =>
      _items.fold(0, (s, i) => s + (i.stock * i.buyPrice).toInt());
  int get _lowStock => _items.where((i) => i.stockStatus == 'Rendah').length;
  int get _outStock => _items.where((i) => i.stockStatus == 'Habis').length;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(),
        _buildSummaryCards(),
        _buildTabBar(),
        Expanded(
          child: TabBarView(
            controller: _tab,
            children: [
              _buildStockTab(),
              _buildAlertTab(),
              _buildLogTab(),
            ],
          ),
        ),
      ],
    );
  }

  // ── Header ────────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('Manajemen Inventori',
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary)),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.superAdminColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                            color: AppTheme.superAdminColor.withOpacity(0.3)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.lock_rounded,
                              size: 11, color: AppTheme.superAdminColor),
                          SizedBox(width: 4),
                          Text('Super Admin',
                              style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.superAdminColor)),
                        ],
                      ),
                    ),
                  ],
                ),
                const Text('Kelola stok, mutasi, dan alert inventori',
                    style:
                        TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
              ],
            ),
          ),
          OutlinedButton.icon(
            icon: const Icon(Icons.download_rounded, size: 16),
            label: const Text('Export'),
            onPressed: () {},
          ),
          const SizedBox(width: 10),
          ElevatedButton.icon(
            icon: const Icon(Icons.add_rounded, size: 16),
            label: const Text('Tambah Stok'),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.secondaryColor,
                foregroundColor: Colors.white),
            onPressed: () => _showAdjustDialog(),
          ),
        ],
      ),
    );
  }

  // ── Summary Cards ─────────────────────────────────────────────────────────
  Widget _buildSummaryCards() {
    final cards = [
      _SummaryData('Total SKU', '${_items.length} produk',
          Icons.inventory_2_rounded, AppTheme.secondaryColor),
      _SummaryData('Nilai Inventori', _formatRp(_totalNilai.toDouble()),
          Icons.account_balance_wallet_rounded, AppTheme.successColor),
      _SummaryData('Stok Rendah', '$_lowStock produk',
          Icons.warning_amber_rounded, AppTheme.warningColor),
      _SummaryData('Stok Habis', '$_outStock produk',
          Icons.remove_shopping_cart_rounded, AppTheme.errorColor),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Row(
        children: cards
            .map((c) => Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                        right: cards.indexOf(c) < cards.length - 1 ? 12 : 0),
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
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                                color: c.color.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10)),
                            child: Icon(c.icon, color: c.color, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                              child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(c.label,
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: AppTheme.textSecondary)),
                              Text(c.value,
                                  style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: c.color)),
                            ],
                          )),
                        ],
                      ),
                    ),
                  ),
                ))
            .toList(),
      ),
    );
  }

  // ── Tab Bar ───────────────────────────────────────────────────────────────
  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: TabBar(
        controller: _tab,
        indicator: BoxDecoration(
          color: AppTheme.secondaryColor,
          borderRadius: BorderRadius.circular(8),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: Colors.white,
        unselectedLabelColor: AppTheme.textSecondary,
        labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        dividerColor: Colors.transparent,
        padding: const EdgeInsets.all(4),
        tabs: [
          Tab(text: 'Stok Produk (${_items.length})'),
          Tab(text: 'Alert ($_lowStock rendah · $_outStock habis)'),
          const Tab(text: 'Riwayat Mutasi'),
        ],
      ),
    );
  }

  // ── Tab 1: Stok ───────────────────────────────────────────────────────────
  Widget _buildStockTab() {
    return Column(
      children: [
        // Filter bar
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Cari produk, SKU...',
                    hintStyle: const TextStyle(fontSize: 12),
                    prefixIcon: const Icon(Icons.search_rounded,
                        size: 17, color: AppTheme.textMuted),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide:
                            const BorderSide(color: AppTheme.borderLight)),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                  ),
                  style: const TextStyle(fontSize: 12),
                  onChanged: (v) => setState(() => _search = v),
                ),
              ),
              const SizedBox(width: 10),
              ...[
                ['Semua', null],
                ['Normal', AppTheme.successColor],
                ['Rendah', AppTheme.warningColor],
                ['Habis', AppTheme.errorColor]
              ].map((item) {
                final label = item[0] as String;
                final color = (item[1] as Color?) ?? AppTheme.secondaryColor;
                final isActive = _filterStatus == label;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: GestureDetector(
                    onTap: () => setState(() => _filterStatus = label),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: isActive
                            ? color.withOpacity(0.1)
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: isActive ? color : Colors.transparent),
                      ),
                      child: Text(label,
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color:
                                  isActive ? color : AppTheme.textSecondary)),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        // Table header
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
            border: Border.all(color: AppTheme.borderLight),
          ),
          child: const Row(
            children: [
              Expanded(
                  flex: 3,
                  child: Text('Produk',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textMuted))),
              Expanded(
                  flex: 2,
                  child: Text('Kategori / Supplier',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textMuted))),
              Expanded(
                  child: Text('Stok',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textMuted))),
              Expanded(
                  child: Text('Min / Max',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textMuted))),
              Expanded(
                  flex: 2,
                  child: Text('Nilai Stok',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textMuted))),
              Expanded(
                  child: Text('Status',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textMuted))),
              SizedBox(
                  width: 80,
                  child: Text('Aksi',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textMuted))),
            ],
          ),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius:
                  const BorderRadius.vertical(bottom: Radius.circular(10)),
              border: Border.all(color: AppTheme.borderLight),
            ),
            child: ListView.separated(
              itemCount: _filtered.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 0, color: Color(0xFFF1F5F9)),
              itemBuilder: (_, i) => _buildStockRow(_filtered[i]),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStockRow(_InventoryItem item) {
    final nilaiStok = item.stock * item.buyPrice;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          // Produk
          Expanded(
              flex: 3,
              child: Row(
                children: [
                  Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(8)),
                      child: Center(
                          child: Text(item.emoji,
                              style: const TextStyle(fontSize: 18)))),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name,
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w700),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      Text(item.sku,
                          style: const TextStyle(
                              fontSize: 10,
                              color: AppTheme.textMuted,
                              fontFamily: 'monospace')),
                    ],
                  )),
                ],
              )),
          // Kategori
          Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.category,
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w500)),
                  Text(item.supplier,
                      style: const TextStyle(
                          fontSize: 10, color: AppTheme.textMuted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ],
              )),
          // Stok
          Expanded(
              child: Text('${item.stock}',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: item.stockColor))),
          // Min/Max
          Expanded(
              child: Text('${item.minStock} / ${item.maxStock}',
                  style: const TextStyle(
                      fontSize: 11, color: AppTheme.textSecondary))),
          // Nilai
          Expanded(
              flex: 2,
              child: Text(_formatRp(nilaiStok),
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600))),
          // Status badge
          Expanded(
              child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: item.stockColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(item.stockStatus,
                style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: item.stockColor),
                textAlign: TextAlign.center),
          )),
          // Aksi
          SizedBox(
            width: 80,
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => _showAdjustDialog(item: item),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppTheme.secondaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(Icons.edit_rounded,
                        size: 14, color: AppTheme.secondaryColor),
                  ),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () => _showRestockDialog(item),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppTheme.successColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(Icons.add_rounded,
                        size: 14, color: AppTheme.successColor),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Tab 2: Alert ──────────────────────────────────────────────────────────
  Widget _buildAlertTab() {
    final lowItems = _items.where((i) => i.stockStatus == 'Rendah').toList();
    final outItems = _items.where((i) => i.stockStatus == 'Habis').toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (outItems.isNotEmpty) ...[
            _alertSection('🔴 Stok Habis — Butuh Restock Segera',
                AppTheme.errorColor, outItems),
            const SizedBox(height: 20),
          ],
          if (lowItems.isNotEmpty)
            _alertSection('🟡 Stok Rendah — Perlu Perhatian',
                AppTheme.warningColor, lowItems),
          if (outItems.isEmpty && lowItems.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(48),
                child: Column(
                  children: [
                    const Icon(Icons.check_circle_rounded,
                        size: 64, color: AppTheme.successColor),
                    const SizedBox(height: 16),
                    const Text('Semua stok aman!',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.successColor)),
                    const SizedBox(height: 8),
                    const Text('Tidak ada produk yang perlu restock saat ini.',
                        style:
                            TextStyle(fontSize: 13, color: AppTheme.textMuted)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _alertSection(String title, Color color, List<_InventoryItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: TextStyle(
                fontSize: 14, fontWeight: FontWeight.w700, color: color)),
        const SizedBox(height: 10),
        ...items.map((item) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: color.withOpacity(0.04),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: color.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Text(item.emoji, style: const TextStyle(fontSize: 24)),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w700)),
                      Text('${item.category} · ${item.supplier}',
                          style: const TextStyle(
                              fontSize: 11, color: AppTheme.textSecondary)),
                    ],
                  )),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Stok: ${item.stock}',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: color)),
                      Text('Min: ${item.minStock}',
                          style: const TextStyle(
                              fontSize: 11, color: AppTheme.textMuted)),
                    ],
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: () => _showRestockDialog(item),
                    icon: const Icon(Icons.add_rounded, size: 14),
                    label:
                        const Text('Restock', style: TextStyle(fontSize: 12)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  // ── Tab 3: Log ────────────────────────────────────────────────────────────
  Widget _buildLogTab() {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(24, 12, 24, 0),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
            border: Border.all(color: AppTheme.borderLight),
          ),
          child: const Row(
            children: [
              Expanded(
                  flex: 3,
                  child: Text('Produk',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textMuted))),
              Expanded(
                  child: Text('Tipe',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textMuted))),
              Expanded(
                  child: Text('Qty',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textMuted))),
              Expanded(
                  child: Text('Sebelum → Sesudah',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textMuted))),
              Expanded(
                  flex: 2,
                  child: Text('Keterangan',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textMuted))),
              Expanded(
                  child: Text('Tanggal',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textMuted))),
              Expanded(
                  child: Text('Oleh',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textMuted))),
            ],
          ),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius:
                  const BorderRadius.vertical(bottom: Radius.circular(10)),
              border: Border.all(color: AppTheme.borderLight),
            ),
            child: ListView.separated(
              itemCount: _logs.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 0, color: Color(0xFFF1F5F9)),
              itemBuilder: (_, i) {
                final log = _logs[i];
                final isIn = log.type == 'in';
                final isAdj = log.type == 'adj';
                final color = isIn
                    ? AppTheme.successColor
                    : isAdj
                        ? AppTheme.warningColor
                        : AppTheme.errorColor;
                final label = isIn
                    ? 'Masuk'
                    : isAdj
                        ? 'Koreksi'
                        : 'Keluar';
                return Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                          flex: 3,
                          child: Text(log.product,
                              style: const TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w600),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis)),
                      Expanded(
                          child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                            color: color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6)),
                        child: Text(label,
                            style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: color)),
                      )),
                      Expanded(
                          child: Text(
                              '${isIn ? '+' : isAdj ? '±' : '-'}${log.qty.abs()}',
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: color))),
                      Expanded(
                          child: Text('${log.before} → ${log.after}',
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary))),
                      Expanded(
                          flex: 2,
                          child: Text(log.note,
                              style: const TextStyle(
                                  fontSize: 11, color: AppTheme.textSecondary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis)),
                      Expanded(
                          child: Text(log.date,
                              style: const TextStyle(
                                  fontSize: 11, color: AppTheme.textMuted))),
                      Expanded(
                          child: Text(log.user,
                              style: const TextStyle(
                                  fontSize: 11, color: AppTheme.textMuted))),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  // ── Dialogs ───────────────────────────────────────────────────────────────
  void _showAdjustDialog({_InventoryItem? item}) {
    final ctrl = TextEditingController();
    final noteCtrl = TextEditingController();
    String type = 'in';
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
              item != null
                  ? 'Sesuaikan Stok — ${item.name}'
                  : 'Tambah / Kurangi Stok',
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    ['in', 'Stok Masuk', AppTheme.successColor],
                    ['out', 'Stok Keluar', AppTheme.errorColor],
                    ['adj', 'Koreksi', AppTheme.warningColor]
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
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isActive
                                      ? t[2] as Color
                                      : AppTheme.textSecondary)),
                        ),
                      ),
                    ));
                  }).toList(),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: ctrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Jumlah',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                    prefixText: type == 'in'
                        ? '+'
                        : type == 'out'
                            ? '-'
                            : '±',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteCtrl,
                  decoration: InputDecoration(
                    labelText: 'Keterangan',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.secondaryColor,
                  foregroundColor: Colors.white),
              onPressed: () => Navigator.pop(context),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  void _showRestockDialog(_InventoryItem item) {
    final ctrl = TextEditingController(text: '${item.maxStock - item.stock}');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Restock — ${item.name}'),
        content: SizedBox(
          width: 320,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: AppTheme.warningColor.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8)),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded,
                        color: AppTheme.warningColor, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(
                      'Stok saat ini: ${item.stock} · Min: ${item.minStock} · Max: ${item.maxStock}',
                      style: const TextStyle(
                          fontSize: 12, color: AppTheme.warningColor),
                    )),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: ctrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Jumlah Restock',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                  prefixText: '+',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.successColor,
                foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context),
            child: const Text('Restock Sekarang'),
          ),
        ],
      ),
    );
  }
}

class _SummaryData {
  final String label, value;
  final IconData icon;
  final Color color;
  const _SummaryData(this.label, this.value, this.icon, this.color);
}

String _formatRp(double v) {
  if (v >= 1000000000) return 'Rp ${(v / 1000000000).toStringAsFixed(1)}M';
  if (v >= 1000000) return 'Rp ${(v / 1000000).toStringAsFixed(1)}jt';
  final s = v.toInt().toString();
  final b = StringBuffer('Rp ');
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return b.toString();
}
