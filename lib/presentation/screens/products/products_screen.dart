// Lokasi: flutter_app/lib/presentation/screens/products/products_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/providers/product_provider.dart';
import '../../../data/providers/auth_provider.dart';
import '../../../data/models/product_model.dart';

// ════════════════════════════════════════════════════════════════════════════
// MODEL
// ════════════════════════════════════════════════════════════════════════════
// ════════════════════════════════════════════════════════════════════════════
// SCREEN
// ════════════════════════════════════════════════════════════════════════════
class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});
  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  bool _isGridView = true;
  String _search = '';
  String _selectedCategory = 'Semua';
  String _selectedStatus = 'Semua';
  String _selectedStock = 'Semua';
  String _selectedSupplier = 'Semua';
  String _selectedSort = 'Terbaru';
  bool _featuredOnly = false;
  double _minPrice = 0;
  double _maxPrice = 30000000;
  bool _showAdvanced = false;

  final _searchCtrl = TextEditingController();
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadProducts());
    _searchCtrl.addListener(() {
      if (_searchCtrl.text.length != 1) _loadProducts();
    });
  }

  Future<void> _loadProducts() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await context.read<ProductProvider>().fetchProducts(
            search: _searchCtrl.text.isEmpty ? null : _searchCtrl.text,
            status:
                _selectedStatus == 'Semua' ? null : _statusMap[_selectedStatus],
          );
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  final _statusMap = {
    'Aktif': 'active',
    'Tidak Aktif': 'inactive',
    'Habis': 'out_of_stock'
  };

  List<String> get _categories => ['Semua'];
  List<String> get _suppliers => ['Semua'];

  final _statusOptions = ['Semua', 'Aktif', 'Tidak Aktif', 'Habis'];
  final _stockOptions = ['Semua', 'Tersedia', 'Stok Rendah (< 10)', 'Habis'];
  final _sortOptions = [
    'Terbaru',
    'Harga Tertinggi',
    'Harga Terendah',
    'Nama A-Z',
    'Nama Z-A',
    'Stok Terbanyak',
    'Stok Tersedikit'
  ];

  int get _activeFilterCount {
    int count = 0;
    if (_selectedCategory != 'Semua') count++;
    if (_selectedStatus != 'Semua') count++;
    if (_selectedStock != 'Semua') count++;
    if (_selectedSupplier != 'Semua') count++;
    if (_selectedSort != 'Terbaru') count++;
    if (_featuredOnly) count++;
    if (_minPrice > 0 || _maxPrice < 30000000) count++;
    return count;
  }

  List<ProductModel> get _filtered {
    var list = context.watch<ProductProvider>().products.where((p) {
      final q = _search.toLowerCase();
      final matchSearch = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          (p.categoryName ?? '').toLowerCase().contains(q) ||
          (p.attributes?['supplier_name']?.toString() ?? '')
              .toLowerCase()
              .contains(q);
      final matchCat = _selectedCategory == 'Semua' ||
          (p.categoryName ?? '') == _selectedCategory;
      final matchStatus = _selectedStatus == 'Semua' ||
          (_selectedStatus == 'Aktif' && p.status == 'active') ||
          (_selectedStatus == 'Tidak Aktif' && p.status == 'inactive') ||
          (_selectedStatus == 'Habis' && p.status == 'out_of_stock');
      final matchStock = _selectedStock == 'Semua' ||
          (_selectedStock == 'Tersedia' && p.stock > 10) ||
          (_selectedStock == 'Stok Rendah (< 10)' &&
              p.stock > 0 &&
              p.stock <= 10) ||
          (_selectedStock == 'Habis' && p.stock == 0);
      final matchSup = _selectedSupplier == 'Semua' ||
          (p.attributes?['supplier_name']?.toString() ?? '') ==
              _selectedSupplier;
      final matchPrice = p.price >= _minPrice && p.price <= _maxPrice;
      final matchFeat = !_featuredOnly || p.isFeatured;
      return matchSearch &&
          matchCat &&
          matchStatus &&
          matchStock &&
          matchSup &&
          matchPrice &&
          matchFeat;
    }).toList();

    switch (_selectedSort) {
      case 'Harga Tertinggi':
        list.sort((a, b) => b.price.compareTo(a.price));
      case 'Harga Terendah':
        list.sort((a, b) => a.price.compareTo(b.price));
      case 'Nama A-Z':
        list.sort((a, b) => a.name.compareTo(b.name));
      case 'Nama Z-A':
        list.sort((a, b) => b.name.compareTo(a.name));
      case 'Stok Terbanyak':
        list.sort((a, b) => b.stock.compareTo(a.stock));
      case 'Stok Tersedikit':
        list.sort((a, b) => a.stock.compareTo(b.stock));
    }
    return list;
  }

  void _resetFilters() => setState(() {
        _search = '';
        _selectedCategory = 'Semua';
        _selectedStatus = 'Semua';
        _selectedStock = 'Semua';
        _selectedSupplier = 'Semua';
        _selectedSort = 'Terbaru';
        _featuredOnly = false;
        _minPrice = 0;
        _maxPrice = 30000000;
        _searchCtrl.clear();
      });

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(filtered.length),
        _buildMainFilterBar(),
        if (_showAdvanced) _buildAdvancedFilters(),
        _buildActiveChips(),
        Expanded(
          child: filtered.isEmpty
              ? _buildEmptyState()
              : _isGridView
                  ? _GridView(products: filtered)
                  : _ListView(products: filtered),
        ),
      ],
    );
  }

  Widget _buildHeader(int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Manajemen Produk',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary)),
                Text(
                    '$count dari ${context.watch<ProductProvider>().products.length} produk',
                    style: const TextStyle(
                        fontSize: 13, color: AppTheme.textSecondary)),
              ],
            ),
          ),
          OutlinedButton.icon(
            icon: const Icon(Icons.category_outlined, size: 16),
            label: const Text('Kategori'),
            onPressed: () {},
          ),
          const SizedBox(width: 10),
          ElevatedButton.icon(
            icon: const Icon(Icons.add, size: 16),
            label: const Text('Tambah Produk'),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.secondaryColor,
                foregroundColor: Colors.white),
            onPressed: () => _showAddDialog(context),
          ),
        ],
      ),
    );
  }

  Widget _buildMainFilterBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
      child: Row(
        children: [
          // Search
          Expanded(
            flex: 3,
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Cari nama, kategori, supplier...',
                hintStyle: const TextStyle(fontSize: 12),
                prefixIcon: const Icon(Icons.search_rounded,
                    size: 18, color: AppTheme.textMuted),
                suffixIcon: _search.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded,
                            size: 15, color: AppTheme.textMuted),
                        onPressed: () => setState(() {
                          _search = '';
                          _searchCtrl.clear();
                        }),
                      )
                    : null,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppTheme.borderLight)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppTheme.borderLight)),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              ),
              style: const TextStyle(fontSize: 13),
              onChanged: (v) => setState(() => _search = v),
            ),
          ),
          const SizedBox(width: 10),
          _dropdown('Kategori', _selectedCategory, _categories,
              (v) => setState(() => _selectedCategory = v!)),
          const SizedBox(width: 10),
          _dropdown('Urutkan', _selectedSort, _sortOptions,
              (v) => setState(() => _selectedSort = v!),
              icon: Icons.sort_rounded),
          const SizedBox(width: 10),
          // Filter lanjutan
          Stack(
            clipBehavior: Clip.none,
            children: [
              OutlinedButton.icon(
                onPressed: () => setState(() => _showAdvanced = !_showAdvanced),
                icon: Icon(
                    _showAdvanced
                        ? Icons.filter_list_off_rounded
                        : Icons.filter_list_rounded,
                    size: 16),
                label: const Text('Filter', style: TextStyle(fontSize: 12)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _showAdvanced
                      ? AppTheme.secondaryColor
                      : AppTheme.textSecondary,
                  side: BorderSide(
                      color: _showAdvanced
                          ? AppTheme.secondaryColor
                          : AppTheme.borderLight),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
              if (_activeFilterCount > 0)
                Positioned(
                  top: -4,
                  right: -4,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: const BoxDecoration(
                        color: AppTheme.errorColor, shape: BoxShape.circle),
                    child: Center(
                      child: Text('$_activeFilterCount',
                          style: const TextStyle(
                              fontSize: 9,
                              color: Colors.white,
                              fontWeight: FontWeight.w800)),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 10),
          // View toggle
          Container(
            decoration: BoxDecoration(
                border: Border.all(color: AppTheme.borderLight),
                borderRadius: BorderRadius.circular(8)),
            child: Row(
              children: [
                _ViewToggleBtn(
                    icon: Icons.view_list_rounded,
                    active: !_isGridView,
                    onTap: () => setState(() => _isGridView = false)),
                _ViewToggleBtn(
                    icon: Icons.grid_view_rounded,
                    active: _isGridView,
                    onTap: () => setState(() => _isGridView = true)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdvancedFilters() {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 10, 24, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.tune_rounded,
                  size: 15, color: AppTheme.secondaryColor),
              const SizedBox(width: 6),
              const Text('Filter Lanjutan',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary)),
              const Spacer(),
              if (_activeFilterCount > 0)
                TextButton.icon(
                  onPressed: _resetFilters,
                  icon: const Icon(Icons.refresh_rounded, size: 13),
                  label: const Text('Reset', style: TextStyle(fontSize: 11)),
                  style: TextButton.styleFrom(
                      foregroundColor: AppTheme.errorColor),
                ),
            ],
          ),
          const SizedBox(height: 14),
          // Row 1 — Status, Stok, Supplier, Featured
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                  child: _filterSection(
                      'Status Produk',
                      _chipGroup(_statusOptions, _selectedStatus,
                          (v) => setState(() => _selectedStatus = v),
                          colors: {
                            'Aktif': AppTheme.successColor,
                            'Tidak Aktif': AppTheme.textMuted,
                            'Habis': AppTheme.errorColor
                          }))),
              const SizedBox(width: 16),
              Expanded(
                  child: _filterSection(
                      'Kondisi Stok',
                      _chipGroup(_stockOptions, _selectedStock,
                          (v) => setState(() => _selectedStock = v),
                          colors: {
                            'Tersedia': AppTheme.successColor,
                            'Stok Rendah (< 10)': AppTheme.warningColor,
                            'Habis': AppTheme.errorColor
                          }))),
              const SizedBox(width: 16),
              Expanded(
                  child: _filterSection(
                      'Supplier',
                      _dropdown('Supplier', _selectedSupplier, _suppliers,
                          (v) => setState(() => _selectedSupplier = v!)))),
              const SizedBox(width: 16),
              Expanded(
                  child: _filterSection(
                      'Produk Unggulan',
                      Row(
                        children: [
                          Switch(
                            value: _featuredOnly,
                            onChanged: (v) => setState(() => _featuredOnly = v),
                            activeColor: AppTheme.secondaryColor,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                          const SizedBox(width: 6),
                          Text(
                              _featuredOnly ? 'Hanya Unggulan' : 'Semua Produk',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: _featuredOnly
                                      ? AppTheme.secondaryColor
                                      : AppTheme.textMuted,
                                  fontWeight: FontWeight.w500)),
                        ],
                      ))),
            ],
          ),
          const SizedBox(height: 14),
          // Row 2 — Range harga
          _filterSection(
            'Range Harga',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Rp ${_formatPrice(_minPrice)}',
                        style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.secondaryColor)),
                    Text('Rp ${_formatPrice(_maxPrice)}',
                        style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.secondaryColor)),
                  ],
                ),
                RangeSlider(
                  values: RangeValues(_minPrice, _maxPrice),
                  min: 0,
                  max: 30000000,
                  divisions: 60,
                  activeColor: AppTheme.secondaryColor,
                  inactiveColor: AppTheme.borderLight,
                  onChanged: (v) => setState(() {
                    _minPrice = v.start;
                    _maxPrice = v.end;
                  }),
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [0, 100000, 500000, 1000000, 5000000, 10000000]
                      .map((price) {
                    final isActive = _minPrice == price.toDouble();
                    return GestureDetector(
                      onTap: () => setState(() => _minPrice = price.toDouble()),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isActive
                              ? AppTheme.secondaryColor.withOpacity(0.1)
                              : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(
                              color: isActive
                                  ? AppTheme.secondaryColor
                                  : Colors.transparent),
                        ),
                        child: Text(
                          price == 0
                              ? 'Semua'
                              : '≥ ${_formatPriceShort(price.toDouble())}',
                          style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: isActive
                                  ? AppTheme.secondaryColor
                                  : AppTheme.textMuted),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveChips() {
    final chips = <_Chip>[];
    if (_selectedCategory != 'Semua')
      chips.add(_Chip(_selectedCategory,
          () => setState(() => _selectedCategory = 'Semua')));
    if (_selectedStatus != 'Semua')
      chips.add(_Chip(
          _selectedStatus, () => setState(() => _selectedStatus = 'Semua')));
    if (_selectedStock != 'Semua')
      chips.add(_Chip(
          _selectedStock, () => setState(() => _selectedStock = 'Semua')));
    if (_selectedSupplier != 'Semua')
      chips.add(_Chip(_selectedSupplier,
          () => setState(() => _selectedSupplier = 'Semua')));
    if (_selectedSort != 'Terbaru')
      chips.add(_Chip(
          '↕ $_selectedSort', () => setState(() => _selectedSort = 'Terbaru')));
    if (_featuredOnly)
      chips.add(
          _Chip('⭐ Unggulan', () => setState(() => _featuredOnly = false)));
    if (_minPrice > 0 || _maxPrice < 30000000)
      chips.add(_Chip(
          'Rp ${_formatPriceShort(_minPrice)}–${_formatPriceShort(_maxPrice)}',
          () => setState(() {
                _minPrice = 0;
                _maxPrice = 30000000;
              })));

    if (chips.isEmpty) return const SizedBox(height: 10);

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
      child: Row(
        children: [
          const Text('Filter aktif:',
              style: TextStyle(
                  fontSize: 11,
                  color: AppTheme.textMuted,
                  fontWeight: FontWeight.w500)),
          const SizedBox(width: 8),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ...chips.map((c) => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.secondaryColor.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color:
                                    AppTheme.secondaryColor.withOpacity(0.3)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(c.label,
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: AppTheme.secondaryColor,
                                      fontWeight: FontWeight.w600)),
                              const SizedBox(width: 4),
                              GestureDetector(
                                  onTap: c.onRemove,
                                  child: const Icon(Icons.close_rounded,
                                      size: 12,
                                      color: AppTheme.secondaryColor)),
                            ],
                          ),
                        ),
                      )),
                  TextButton(
                    onPressed: _resetFilters,
                    style: TextButton.styleFrom(
                        foregroundColor: AppTheme.errorColor,
                        padding: const EdgeInsets.symmetric(horizontal: 8)),
                    child: const Text('Hapus Semua',
                        style: TextStyle(fontSize: 11)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off_rounded,
              size: 64, color: AppTheme.textMuted),
          const SizedBox(height: 16),
          const Text('Produk tidak ditemukan',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary)),
          const SizedBox(height: 8),
          const Text('Coba ubah filter atau kata kunci pencarian',
              style: TextStyle(fontSize: 13, color: AppTheme.textMuted)),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _resetFilters,
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: const Text('Reset Filter'),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.secondaryColor,
                foregroundColor: Colors.white),
          ),
        ],
      ),
    );
  }

  // ── Helper builders ───────────────────────────────────────────────────────
  Widget _dropdown(String hint, String value, List<String> items,
      ValueChanged<String?> onChange,
      {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
          border: Border.all(color: AppTheme.borderLight),
          borderRadius: BorderRadius.circular(8),
          color: Colors.white),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          icon: Icon(icon ?? Icons.keyboard_arrow_down_rounded,
              size: 16, color: AppTheme.textSecondary),
          style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w500),
          items: items
              .map((v) => DropdownMenuItem(value: v, child: Text(v)))
              .toList(),
          onChanged: onChange,
        ),
      ),
    );
  }

  Widget _filterSection(String label, Widget child) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textMuted)),
          const SizedBox(height: 6),
          child,
        ],
      );

  Widget _chipGroup(
      List<String> opts, String selected, ValueChanged<String> onSelect,
      {Map<String, Color>? colors}) {
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: opts.map((opt) {
        final isActive = selected == opt;
        final color = colors?[opt] ?? AppTheme.secondaryColor;
        return GestureDetector(
          onTap: () => onSelect(opt),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color:
                  isActive ? color.withOpacity(0.12) : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: isActive ? color : Colors.transparent, width: 1.5),
            ),
            child: Text(opt,
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isActive ? color : AppTheme.textSecondary)),
          ),
        );
      }).toList(),
    );
  }

  void _showAddDialog(BuildContext ctx) {
    showDialog(
      context: ctx,
      builder: (c) => AlertDialog(
        title: const Text('Tambah Produk Baru'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _DialogField(label: 'Nama Produk', hint: 'Masukkan nama produk'),
              const SizedBox(height: 12),
              _DialogField(label: 'SKU', hint: 'Kode unik produk'),
              const SizedBox(height: 12),
              _DialogField(
                  label: 'Harga',
                  hint: 'Rp 0',
                  keyboardType: TextInputType.number),
              const SizedBox(height: 12),
              _DialogField(
                  label: 'Stok', hint: '0', keyboardType: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.secondaryColor,
                foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(c),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// GRID & LIST VIEW
// ════════════════════════════════════════════════════════════════════════════
class _GridView extends StatelessWidget {
  final List<ProductModel> products;
  const _GridView({required this.products});
  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 260,
          mainAxisExtent: 240,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14),
      itemCount: products.length,
      itemBuilder: (_, i) => _ProductCard(product: products[i]),
    );
  }
}

class _ListView extends StatelessWidget {
  final List<ProductModel> products;
  const _ListView({required this.products});
  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      itemCount: products.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) => _ProductListTile(product: products[i]),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// PRODUCT CARD
// ════════════════════════════════════════════════════════════════════════════
class _ProductCard extends StatelessWidget {
  final ProductModel product;
  const _ProductCard({required this.product});

  Color get _stockColor => product.stock == 0
      ? AppTheme.errorColor
      : product.stock < 10
          ? AppTheme.warningColor
          : AppTheme.successColor;
  String get _stockLabel =>
      product.stock == 0 ? 'Habis' : 'Stok: ${product.stock}';
  Color get _statusDot => switch (product.status) {
        'active' => AppTheme.successColor,
        'inactive' => AppTheme.textMuted,
        'out_of_stock' => AppTheme.errorColor,
        _ => AppTheme.textMuted,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Container(
                height: 100,
                decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(14))),
                child: Center(
                    child: Text(product.emoji,
                        style: const TextStyle(fontSize: 44))),
              ),
              if (product.isFeatured)
                Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                          color: const Color(0xFFFFAB00),
                          borderRadius: BorderRadius.circular(5)),
                      child: const Text('⭐ Unggulan',
                          style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: Colors.white)),
                    )),
              Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                          color: _statusDot, shape: BoxShape.circle))),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w700),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                Text(product.categoryName ?? 'Tanpa Kategori',
                    style: const TextStyle(
                        fontSize: 11, color: AppTheme.textSecondary)),
                const SizedBox(height: 6),
                Text('Rp ${_formatPrice(product.price)}',
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.secondaryColor)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                          color: _stockColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20)),
                      child: Text(_stockLabel,
                          style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: _stockColor)),
                    ),
                    const Spacer(),
                    GestureDetector(
                        onTap: () {},
                        child: const Icon(Icons.edit_outlined,
                            size: 16, color: AppTheme.textSecondary)),
                    const SizedBox(width: 8),
                    GestureDetector(
                        onTap: () {},
                        child: const Icon(Icons.delete_outline,
                            size: 16, color: AppTheme.errorColor)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// PRODUCT LIST TILE
// ════════════════════════════════════════════════════════════════════════════
class _ProductListTile extends StatelessWidget {
  final ProductModel product;
  const _ProductListTile({required this.product});

  Color get _stockColor => product.stock == 0
      ? AppTheme.errorColor
      : product.stock < 10
          ? AppTheme.warningColor
          : AppTheme.successColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.borderLight)),
      child: Row(
        children: [
          Stack(
            children: [
              Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10)),
                  child: Center(
                      child: Text(product.emoji,
                          style: const TextStyle(fontSize: 26)))),
              if (product.isFeatured)
                const Positioned(
                    top: 0,
                    right: 0,
                    child: Text('⭐', style: TextStyle(fontSize: 10))),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w700)),
                Text(
                    '${product.categoryName ?? '-'} • ${product.attributes?["supplier_name"] ?? "-"}',
                    style: const TextStyle(
                        fontSize: 11, color: AppTheme.textSecondary)),
                Text('Rp ${_formatPrice(product.price)}',
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.secondaryColor)),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
                color: _stockColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8)),
            child: Text(product.stock == 0 ? 'Habis' : 'Stok: ${product.stock}',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _stockColor)),
          ),
          const SizedBox(width: 16),
          Row(
            children: [
              OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      minimumSize: Size.zero),
                  child: const Text('Edit', style: TextStyle(fontSize: 12))),
              const SizedBox(width: 6),
              OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      minimumSize: Size.zero,
                      foregroundColor: AppTheme.errorColor,
                      side: const BorderSide(color: AppTheme.errorColor)),
                  child: const Text('Hapus', style: TextStyle(fontSize: 12))),
            ],
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// HELPER WIDGETS & UTILS
// ════════════════════════════════════════════════════════════════════════════
class _ViewToggleBtn extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  const _ViewToggleBtn(
      {required this.icon, required this.active, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
            color: active ? AppTheme.secondaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(7)),
        child: Icon(icon,
            size: 18, color: active ? Colors.white : AppTheme.textSecondary),
      ),
    );
  }
}

class _DialogField extends StatelessWidget {
  final String label, hint;
  final TextInputType? keyboardType;
  const _DialogField(
      {required this.label, required this.hint, this.keyboardType});
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        TextField(
          keyboardType: keyboardType,
          decoration: InputDecoration(
              hintText: hint,
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
        ),
      ],
    );
  }
}

class _Chip {
  final String label;
  final VoidCallback onRemove;
  const _Chip(this.label, this.onRemove);
}

String _formatPrice(double price) {
  final str = price.toInt().toString();
  final buf = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    if (i > 0 && (str.length - i) % 3 == 0) buf.write('.');
    buf.write(str[i]);
  }
  return buf.toString();
}

String _formatPriceShort(double price) {
  if (price >= 1000000)
    return '${(price / 1000000).toStringAsFixed(price % 1000000 == 0 ? 0 : 1)}jt';
  if (price >= 1000) return '${(price / 1000).toStringAsFixed(0)}rb';
  return price == 0 ? '0' : price.toInt().toString();
}
