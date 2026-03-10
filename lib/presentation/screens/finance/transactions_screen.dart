// Lokasi: flutter_app/lib/presentation/screens/finance/transactions_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/providers/finance_provider.dart';
import '../../../data/models/transaction_model.dart';
import '../../widgets/common/section_title.dart';
import '../../../core/animations/app_animations.dart';
import 'package:flutter_animate/flutter_animate.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});
  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final _currencyFmt =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
  final _searchCtrl = TextEditingController();
  final _types = ['Semua', 'Pemasukan', 'Pengeluaran', 'Refund'];
  String _selectedType = 'Semua';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FinanceProvider>().fetchAll();
    });
  }

  String? _typeParam(String label) => const {
        'Pemasukan': 'income',
        'Pengeluaran': 'expense',
        'Refund': 'refund',
      }[label];

  @override
  Widget build(BuildContext context) {
    return Animate(
      effects: const [
        FadeEffect(duration: Duration(milliseconds: 350)),
        SlideEffect(
            begin: Offset(0, 0.03),
            end: Offset.zero,
            duration: Duration(milliseconds: 350))
      ],
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        body: Consumer<FinanceProvider>(
          builder: (ctx, prov, _) {
            return Column(
              children: [
                _buildHeader(prov),
                Expanded(
                  child: prov.loading && prov.transactions.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : prov.error != null && prov.transactions.isEmpty
                          ? _buildError(prov)
                          : SingleChildScrollView(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                children: [
                                  _buildStatRow(prov),
                                  const SizedBox(height: 20),
                                  _buildTableCard(prov),
                                  const SizedBox(height: 20),
                                ],
                              ),
                            ),
                ),
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showAddDialog(),
          backgroundColor: AppTheme.secondaryColor,
          icon: const Icon(Icons.add_rounded, color: Colors.white),
          label: const Text('Tambah Transaksi',
              style:
                  TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }

  Widget _buildError(FinanceProvider prov) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline,
                size: 48, color: AppTheme.errorColor),
            const SizedBox(height: 12),
            Text(prov.error ?? 'Terjadi kesalahan',
                style: const TextStyle(color: AppTheme.textMuted)),
            const SizedBox(height: 12),
            ElevatedButton(
                onPressed: () => prov.fetchAll(),
                child: const Text('Coba Lagi')),
          ],
        ),
      );

  Widget _buildHeader(FinanceProvider prov) => Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        color: Colors.white,
        child: Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Daftar Transaksi',
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary)),
                  SizedBox(height: 4),
                  Text('Riwayat seluruh transaksi keuangan',
                      style:
                          TextStyle(fontSize: 13, color: AppTheme.textMuted)),
                ],
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => prov.fetchAll(),
              icon: const Icon(Icons.refresh_rounded, size: 15),
              label: const Text('Refresh'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.textSecondary,
                side: BorderSide(color: AppTheme.borderLight),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                textStyle: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
      );

  Widget _buildStatRow(FinanceProvider prov) {
    final stats = [
      _Stat('Total Pemasukan', prov.totalIncome, const Color(0xFF00C853),
          const Color(0xFFE8FFF0), Icons.arrow_downward_rounded),
      _Stat('Total Pengeluaran', prov.totalExpense, const Color(0xFFFF1744),
          const Color(0xFFFFF0F0), Icons.arrow_upward_rounded),
      _Stat('Saldo Bersih', prov.netProfit, AppTheme.secondaryColor,
          const Color(0xFFEEF2FF), Icons.account_balance_wallet_rounded),
    ];
    return Row(
      children: stats
          .asMap()
          .entries
          .map((e) => Expanded(
                child: Container(
                  margin:
                      EdgeInsets.only(right: e.key < stats.length - 1 ? 12 : 0),
                  padding: const EdgeInsets.all(16),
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
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                            color: e.value.bgColor,
                            borderRadius: BorderRadius.circular(10)),
                        child:
                            Icon(e.value.icon, color: e.value.color, size: 18),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_currencyFmt.format(e.value.value),
                                style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: e.value.color)),
                            Text(e.value.label,
                                style: const TextStyle(
                                    fontSize: 11, color: AppTheme.textMuted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ))
          .toList(),
    );
  }

  Widget _buildTableCard(FinanceProvider prov) {
    final items = prov.transactions;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                SectionTitle(
                    title: 'Riwayat Transaksi',
                    subtitle: '${items.length} transaksi'),
                const Spacer(),
                ..._types.map((t) => Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: ChoiceChip(
                        label: Text(t,
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: _selectedType == t
                                    ? Colors.white
                                    : AppTheme.textSecondary)),
                        selected: _selectedType == t,
                        onSelected: (_) {
                          setState(() => _selectedType = t);
                          prov.setFilter(type: _typeParam(t));
                        },
                        selectedColor: AppTheme.secondaryColor,
                        backgroundColor: const Color(0xFFF1F5F9),
                        side: BorderSide.none,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        visualDensity: VisualDensity.compact,
                      ),
                    )),
              ],
            ),
          ),
          // Table header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: Color(0xFFF8FAFC),
              border: Border(
                  top: BorderSide(color: AppTheme.borderLight),
                  bottom: BorderSide(color: AppTheme.borderLight)),
            ),
            child: const Row(
              children: [
                Expanded(flex: 2, child: _TH('No. Transaksi')),
                Expanded(flex: 3, child: _TH('Deskripsi')),
                Expanded(flex: 2, child: _TH('Kategori')),
                Expanded(flex: 2, child: _TH('Tanggal')),
                Expanded(flex: 2, child: _TH('Jumlah')),
                Expanded(flex: 1, child: _TH('Tipe')),
              ],
            ),
          ),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(
                  child: Text('Belum ada transaksi',
                      style: TextStyle(color: AppTheme.textMuted))),
            )
          else
            ...items.asMap().entries.map((e) => _buildRow(e.value, e.key)),
          if (prov.hasMore)
            TextButton(
              onPressed: () => prov.fetchTransactions(loadMore: true),
              child: const Text('Muat Lebih Banyak'),
            ),
        ],
      ),
    );
  }

  Widget _buildRow(TransactionModel tx, int idx) {
    final isEven = idx % 2 == 0;
    final color =
        tx.isIncome ? const Color(0xFF00C853) : const Color(0xFFFF1744);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isEven ? Colors.white : const Color(0xFFFAFBFC),
        border: const Border(
            bottom: BorderSide(color: Color(0xFFF1F5F9), width: 0.8)),
      ),
      child: Row(
        children: [
          Expanded(
              flex: 2,
              child: Text(tx.transactionNumber,
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.secondaryColor))),
          Expanded(
              flex: 3,
              child: Text(tx.description ?? '-',
                  style: const TextStyle(
                      fontSize: 12, color: AppTheme.textPrimary),
                  overflow: TextOverflow.ellipsis)),
          Expanded(
              flex: 2,
              child: Text(tx.category ?? '-',
                  style: const TextStyle(
                      fontSize: 11, color: AppTheme.textSecondary))),
          Expanded(
              flex: 2,
              child: Text(tx.transactionDate,
                  style: const TextStyle(
                      fontSize: 11, color: AppTheme.textSecondary))),
          Expanded(
              flex: 2,
              child: Text(
                '${tx.isIncome ? '+' : '-'} ${_currencyFmt.format(tx.amount)}',
                style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w700, color: color),
              )),
          Expanded(
              flex: 1,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                    color: tx.isIncome
                        ? const Color(0xFFE8FFF0)
                        : const Color(0xFFFFF0F0),
                    borderRadius: BorderRadius.circular(5)),
                child: Text(tx.typeLabel,
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: color)),
              )),
        ],
      ),
    );
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Transaksi',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: const SizedBox(
            width: 400,
            child: Text('Form tambah transaksi akan tersedia segera.',
                style: TextStyle(color: AppTheme.textMuted))),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Tutup')),
        ],
      ),
    );
  }
}

class _TH extends StatelessWidget {
  final String text;
  const _TH(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppTheme.textMuted));
}

class _Stat {
  final String label;
  final double value;
  final Color color, bgColor;
  final IconData icon;
  const _Stat(this.label, this.value, this.color, this.bgColor, this.icon);
}
