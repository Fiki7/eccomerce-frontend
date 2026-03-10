// // lib/presentation/screens/customers/customer_detail_screen.dart
// import 'package:flutter/material.dart';
// import '../../../core/theme/app_theme.dart';

// // ════════════════════════════════════════════════════════════════════════════
// // MODELS
// // ════════════════════════════════════════════════════════════════════════════
// class _CustomerDetail {
//   final int id;
//   final String name,
//       email,
//       phone,
//       address,
//       segment,
//       joinDate,
//       lastOrder,
//       avatar;
//   final double totalSpending;
//   final int totalOrders, completedOrders;
//   final bool isActive;
//   const _CustomerDetail({
//     required this.id,
//     required this.name,
//     required this.email,
//     required this.phone,
//     required this.address,
//     required this.segment,
//     required this.joinDate,
//     required this.lastOrder,
//     required this.avatar,
//     required this.totalSpending,
//     required this.totalOrders,
//     required this.completedOrders,
//     required this.isActive,
//   });
// }

// class _OrderHistory {
//   final String id, date, status, paymentMethod;
//   final double total;
//   final int items;
//   const _OrderHistory(
//       {required this.id,
//       required this.date,
//       required this.status,
//       required this.paymentMethod,
//       required this.total,
//       required this.items});
// }

// final _sampleCustomer = const _CustomerDetail(
//   id: 1,
//   name: 'Budi Santoso',
//   email: 'budi.santoso@email.com',
//   phone: '08123456789',
//   address: 'Jl. Sudirman No. 45, Jakarta Pusat, DKI Jakarta 10220',
//   segment: 'VIP',
//   joinDate: '15 Jan 2024',
//   lastOrder: '05 Mar 2026',
//   avatar: '👨',
//   totalSpending: 12450000,
//   totalOrders: 18,
//   completedOrders: 16,
//   isActive: true,
// );

// final _orderHistory = [
//   const _OrderHistory(
//       id: '#ORD-2026-018',
//       date: '05 Mar 2026',
//       status: 'delivered',
//       paymentMethod: 'Transfer BCA',
//       total: 2450000,
//       items: 2),
//   const _OrderHistory(
//       id: '#ORD-2026-015',
//       date: '18 Feb 2026',
//       status: 'delivered',
//       paymentMethod: 'GoPay',
//       total: 899000,
//       items: 1),
//   const _OrderHistory(
//       id: '#ORD-2026-012',
//       date: '02 Feb 2026',
//       status: 'delivered',
//       paymentMethod: 'VA BNI',
//       total: 3200000,
//       items: 3),
//   const _OrderHistory(
//       id: '#ORD-2026-009',
//       date: '15 Jan 2026',
//       status: 'cancelled',
//       paymentMethod: 'QRIS',
//       total: 450000,
//       items: 1),
//   const _OrderHistory(
//       id: '#ORD-2025-089',
//       date: '28 Dec 2025',
//       status: 'delivered',
//       paymentMethod: 'Transfer BCA',
//       total: 1850000,
//       items: 2),
//   const _OrderHistory(
//       id: '#ORD-2025-075',
//       date: '10 Dec 2025',
//       status: 'delivered',
//       paymentMethod: 'OVO',
//       total: 950000,
//       items: 1),
// ];

// // ════════════════════════════════════════════════════════════════════════════
// // SCREEN
// // ════════════════════════════════════════════════════════════════════════════
// class CustomerDetailScreen extends StatelessWidget {
//   final int customerId;
//   const CustomerDetailScreen({super.key, required this.customerId});

//   @override
//   Widget build(BuildContext context) {
//     final c = _sampleCustomer;
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8FAFC),
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         elevation: 0,
//         leading: IconButton(
//           icon:
//               const Icon(Icons.arrow_back_rounded, color: AppTheme.textPrimary),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: const Text('Detail Customer',
//             style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.w700,
//                 color: AppTheme.textPrimary)),
//         actions: [
//           OutlinedButton.icon(
//             icon: const Icon(Icons.email_outlined, size: 15),
//             label: const Text('Kirim Email', style: TextStyle(fontSize: 12)),
//             onPressed: () {},
//           ),
//           const SizedBox(width: 8),
//           ElevatedButton.icon(
//             icon: const Icon(Icons.edit_rounded, size: 15),
//             label: const Text('Edit', style: TextStyle(fontSize: 12)),
//             style: ElevatedButton.styleFrom(
//                 backgroundColor: AppTheme.secondaryColor,
//                 foregroundColor: Colors.white),
//             onPressed: () {},
//           ),
//           const SizedBox(width: 16),
//         ],
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(24),
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Left column
//             SizedBox(
//               width: 300,
//               child: Column(
//                 children: [
//                   _buildProfileCard(c),
//                   const SizedBox(height: 16),
//                   _buildSegmentCard(c),
//                   const SizedBox(height: 16),
//                   _buildContactCard(c),
//                 ],
//               ),
//             ),
//             const SizedBox(width: 20),
//             // Right column
//             Expanded(
//               child: Column(
//                 children: [
//                   _buildStatsRow(c),
//                   const SizedBox(height: 16),
//                   _buildSpendingChart(c),
//                   const SizedBox(height: 16),
//                   _buildOrderHistory(),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ── Profile Card ──────────────────────────────────────────────────────────
//   Widget _buildProfileCard(_CustomerDetail c) {
//     final segColor = c.segment == 'VIP'
//         ? const Color(0xFFFFAB00)
//         : c.segment == 'Regular'
//             ? AppTheme.secondaryColor
//             : AppTheme.successColor;

//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: AppTheme.borderLight),
//       ),
//       child: Column(
//         children: [
//           Stack(
//             alignment: Alignment.center,
//             children: [
//               Container(
//                 width: 80,
//                 height: 80,
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     colors: [
//                       AppTheme.secondaryColor,
//                       AppTheme.secondaryColor.withOpacity(0.6)
//                     ],
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                   ),
//                   shape: BoxShape.circle,
//                 ),
//                 child: Center(
//                     child:
//                         Text(c.avatar, style: const TextStyle(fontSize: 36))),
//               ),
//               Positioned(
//                 bottom: 0,
//                 right: 0,
//                 child: Container(
//                   width: 22,
//                   height: 22,
//                   decoration: BoxDecoration(
//                     color:
//                         c.isActive ? AppTheme.successColor : AppTheme.textMuted,
//                     shape: BoxShape.circle,
//                     border: Border.all(color: Colors.white, width: 2),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           Text(c.name,
//               style: const TextStyle(
//                   fontSize: 17,
//                   fontWeight: FontWeight.w800,
//                   color: AppTheme.textPrimary)),
//           const SizedBox(height: 4),
//           Text(c.email,
//               style:
//                   const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
//           const SizedBox(height: 8),
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
//             decoration: BoxDecoration(
//               color: segColor.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(20),
//               border: Border.all(color: segColor.withOpacity(0.4)),
//             ),
//             child: Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Icon(_segIcon(c.segment), size: 13, color: segColor),
//                 const SizedBox(width: 4),
//                 Text(c.segment,
//                     style: TextStyle(
//                         fontSize: 12,
//                         fontWeight: FontWeight.w700,
//                         color: segColor)),
//               ],
//             ),
//           ),
//           const SizedBox(height: 12),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceAround,
//             children: [
//               _miniStat('Bergabung', c.joinDate.split(' ').last),
//               Container(width: 1, height: 30, color: AppTheme.borderLight),
//               _miniStat('Order Terakhir', c.lastOrder.split(' ').first),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   // ── Segment Card ──────────────────────────────────────────────────────────
//   Widget _buildSegmentCard(_CustomerDetail c) {
//     final segments = [
//       ['Baru', c.totalOrders < 3, AppTheme.infoColor],
//       [
//         'Regular',
//         c.totalOrders >= 3 && c.totalSpending < 5000000,
//         AppTheme.secondaryColor
//       ],
//       ['Loyal', c.totalOrders >= 10, AppTheme.successColor],
//       ['VIP', c.totalSpending >= 10000000, const Color(0xFFFFAB00)],
//     ];

//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: AppTheme.borderLight),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text('Segmentasi',
//               style: TextStyle(
//                   fontSize: 13,
//                   fontWeight: FontWeight.w700,
//                   color: AppTheme.textPrimary)),
//           const SizedBox(height: 12),
//           ...segments.map((s) {
//             final isCurrentSeg = s[0] == c.segment;
//             final color = s[2] as Color;
//             return Padding(
//               padding: const EdgeInsets.only(bottom: 8),
//               child: Row(
//                 children: [
//                   Container(
//                     width: 8,
//                     height: 8,
//                     decoration:
//                         BoxDecoration(color: color, shape: BoxShape.circle),
//                   ),
//                   const SizedBox(width: 8),
//                   Text(s[0] as String,
//                       style: TextStyle(
//                           fontSize: 12,
//                           fontWeight:
//                               isCurrentSeg ? FontWeight.w700 : FontWeight.w400,
//                           color:
//                               isCurrentSeg ? color : AppTheme.textSecondary)),
//                   const Spacer(),
//                   if (isCurrentSeg)
//                     Container(
//                       padding: const EdgeInsets.symmetric(
//                           horizontal: 6, vertical: 2),
//                       decoration: BoxDecoration(
//                           color: color.withOpacity(0.1),
//                           borderRadius: BorderRadius.circular(4)),
//                       child: Text('Saat ini',
//                           style: TextStyle(
//                               fontSize: 10,
//                               fontWeight: FontWeight.w700,
//                               color: color)),
//                     ),
//                 ],
//               ),
//             );
//           }),
//         ],
//       ),
//     );
//   }

//   // ── Contact Card ──────────────────────────────────────────────────────────
//   Widget _buildContactCard(_CustomerDetail c) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: AppTheme.borderLight),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text('Informasi Kontak',
//               style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
//           const SizedBox(height: 12),
//           _contactRow(Icons.phone_rounded, c.phone),
//           const SizedBox(height: 8),
//           _contactRow(Icons.location_on_rounded, c.address),
//         ],
//       ),
//     );
//   }

//   // ── Stats Row ─────────────────────────────────────────────────────────────
//   Widget _buildStatsRow(_CustomerDetail c) {
//     return Row(
//       children: [
//         _statCard('Total Spending', _formatRp(c.totalSpending),
//             Icons.account_balance_wallet_rounded, AppTheme.successColor),
//         const SizedBox(width: 12),
//         _statCard('Total Order', '${c.totalOrders}×',
//             Icons.shopping_bag_rounded, AppTheme.secondaryColor),
//         const SizedBox(width: 12),
//         _statCard('Order Selesai', '${c.completedOrders}×',
//             Icons.check_circle_rounded, AppTheme.infoColor),
//         const SizedBox(width: 12),
//         _statCard('Avg. per Order', _formatRp(c.totalSpending / c.totalOrders),
//             Icons.bar_chart_rounded, AppTheme.warningColor),
//       ],
//     );
//   }

//   Widget _statCard(String label, String value, IconData icon, Color color) {
//     return Expanded(
//       child: Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: AppTheme.borderLight),
//         ),
//         child: Row(
//           children: [
//             Container(
//                 width: 40,
//                 height: 40,
//                 decoration: BoxDecoration(
//                     color: color.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(10)),
//                 child: Icon(icon, color: color, size: 20)),
//             const SizedBox(width: 10),
//             Expanded(
//                 child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(label,
//                     style: const TextStyle(
//                         fontSize: 11, color: AppTheme.textSecondary)),
//                 Text(value,
//                     style: TextStyle(
//                         fontSize: 15,
//                         fontWeight: FontWeight.w800,
//                         color: color)),
//               ],
//             )),
//           ],
//         ),
//       ),
//     );
//   }

//   // ── Spending Chart (simple visual) ────────────────────────────────────────
//   Widget _buildSpendingChart(_CustomerDetail c) {
//     final months = ['Sep', 'Okt', 'Nov', 'Des', 'Jan', 'Feb', 'Mar'];
//     final values = [0.3, 0.6, 0.4, 0.9, 0.5, 0.7, 1.0];
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: AppTheme.borderLight),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Row(
//             children: [
//               Text('Riwayat Belanja',
//                   style: TextStyle(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w700,
//                       color: AppTheme.textPrimary)),
//               Spacer(),
//               Text('7 bulan terakhir',
//                   style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
//             ],
//           ),
//           const SizedBox(height: 20),
//           SizedBox(
//             height: 80,
//             child: Row(
//               crossAxisAlignment: CrossAxisAlignment.end,
//               children: List.generate(months.length, (i) {
//                 return Expanded(
//                   child: Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 3),
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.end,
//                       children: [
//                         AnimatedContainer(
//                           duration: Duration(milliseconds: 300 + i * 50),
//                           height: 60 * values[i],
//                           decoration: BoxDecoration(
//                             color: i == months.length - 1
//                                 ? AppTheme.secondaryColor
//                                 : AppTheme.secondaryColor.withOpacity(0.3),
//                             borderRadius: BorderRadius.circular(4),
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         Text(months[i],
//                             style: const TextStyle(
//                                 fontSize: 9, color: AppTheme.textMuted)),
//                       ],
//                     ),
//                   ),
//                 );
//               }),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── Order History ─────────────────────────────────────────────────────────
//   Widget _buildOrderHistory() {
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: AppTheme.borderLight),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Row(
//             children: [
//               Text('Riwayat Pesanan',
//                   style: TextStyle(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w700,
//                       color: AppTheme.textPrimary)),
//               Spacer(),
//               Text('Lihat semua →',
//                   style: TextStyle(
//                       fontSize: 12,
//                       color: AppTheme.secondaryColor,
//                       fontWeight: FontWeight.w600)),
//             ],
//           ),
//           const SizedBox(height: 12),
//           ..._orderHistory.map((o) {
//             final statusColor = o.status == 'delivered'
//                 ? AppTheme.successColor
//                 : o.status == 'cancelled'
//                     ? AppTheme.errorColor
//                     : AppTheme.warningColor;
//             final statusLabel = o.status == 'delivered'
//                 ? 'Selesai'
//                 : o.status == 'cancelled'
//                     ? 'Dibatalkan'
//                     : 'Proses';
//             return Container(
//               margin: const EdgeInsets.only(bottom: 8),
//               padding: const EdgeInsets.all(12),
//               decoration: BoxDecoration(
//                 color: const Color(0xFFF8FAFC),
//                 borderRadius: BorderRadius.circular(10),
//                 border: Border.all(color: AppTheme.borderLight),
//               ),
//               child: Row(
//                 children: [
//                   Expanded(
//                       child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(o.id,
//                           style: const TextStyle(
//                               fontSize: 13, fontWeight: FontWeight.w700)),
//                       Text('${o.date} · ${o.items} item · ${o.paymentMethod}',
//                           style: const TextStyle(
//                               fontSize: 11, color: AppTheme.textMuted)),
//                     ],
//                   )),
//                   Text(_formatRp(o.total),
//                       style: const TextStyle(
//                           fontSize: 13,
//                           fontWeight: FontWeight.w700,
//                           color: AppTheme.secondaryColor)),
//                   const SizedBox(width: 12),
//                   Container(
//                     padding:
//                         const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
//                     decoration: BoxDecoration(
//                       color: statusColor.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(6),
//                     ),
//                     child: Text(statusLabel,
//                         style: TextStyle(
//                             fontSize: 11,
//                             fontWeight: FontWeight.w700,
//                             color: statusColor)),
//                   ),
//                 ],
//               ),
//             );
//           }),
//         ],
//       ),
//     );
//   }

//   Widget _contactRow(IconData icon, String text) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Icon(icon, size: 15, color: AppTheme.textMuted),
//         const SizedBox(width: 8),
//         Expanded(
//             child: Text(text,
//                 style: const TextStyle(
//                     fontSize: 12, color: AppTheme.textSecondary))),
//       ],
//     );
//   }

//   Widget _miniStat(String label, String value) {
//     return Column(
//       children: [
//         Text(label,
//             style: const TextStyle(fontSize: 10, color: AppTheme.textMuted)),
//         Text(value,
//             style: const TextStyle(
//                 fontSize: 12,
//                 fontWeight: FontWeight.w700,
//                 color: AppTheme.textPrimary)),
//       ],
//     );
//   }

//   IconData _segIcon(String seg) {
//     return switch (seg) {
//       'VIP' => Icons.star_rounded,
//       'Loyal' => Icons.favorite_rounded,
//       'Regular' => Icons.person_rounded,
//       _ => Icons.person_add_rounded,
//     };
//   }
// }

// String _formatRp(double v) {
//   if (v >= 1000000) return 'Rp ${(v / 1000000).toStringAsFixed(1)}jt';
//   if (v >= 1000) return 'Rp ${(v / 1000).toStringAsFixed(0)}rb';
//   final s = v.toInt().toString();
//   final b = StringBuffer('Rp ');
//   for (int i = 0; i < s.length; i++) {
//     if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
//     b.write(s[i]);
//   }
//   return b.toString();
// }
// Lokasi: flutter_app/lib/presentation/screens/customers/customer_detail_screen.dart

import 'package:flutter_animate/flutter_animate.dart';
// Lokasi: flutter_app/lib/presentation/screens/customers/customer_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/providers/customer_provider.dart';
import '../../../data/models/customer_model.dart';
import '../../../core/animations/app_animations.dart';

class CustomerDetailScreen extends StatefulWidget {
  final int customerId;
  const CustomerDetailScreen({super.key, required this.customerId});
  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  final _currencyFmt =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CustomerProvider>().fetchCustomerDetail(widget.customerId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CustomerProvider>(
      builder: (ctx, prov, _) {
        if (prov.state == LoadState.loading && prov.selected == null) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        if (prov.error != null && prov.selected == null) {
          return Scaffold(
            appBar: AppBar(
                title: const Text('Detail Pelanggan'),
                backgroundColor: AppTheme.surfaceLight,
                foregroundColor: AppTheme.textPrimary,
                elevation: 0),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline,
                      size: 48, color: AppTheme.errorColor),
                  const SizedBox(height: 12),
                  Text(prov.error ?? 'Gagal memuat',
                      style: const TextStyle(color: AppTheme.textMuted)),
                  const SizedBox(height: 12),
                  ElevatedButton(
                      onPressed: () =>
                          prov.fetchCustomerDetail(widget.customerId),
                      child: const Text('Coba Lagi')),
                ],
              ),
            ),
          );
        }

        final customer = prov.selected!;
        return Animate(
          effects: const [
            FadeEffect(duration: Duration(milliseconds: 350)),
            SlideEffect(
                begin: Offset(0, 0.03),
                end: Offset.zero,
                duration: Duration(milliseconds: 350))
          ],
          child: Scaffold(
            backgroundColor: AppTheme.bgLight,
            appBar: AppBar(
              title: Text(customer.name),
              backgroundColor: AppTheme.surfaceLight,
              foregroundColor: AppTheme.textPrimary,
              elevation: 0,
              actions: [
                IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () {},
                    tooltip: 'Edit'),
                const SizedBox(width: 8),
              ],
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ProfileCard(customer: customer, fmt: _currencyFmt),
                  const SizedBox(height: 20),
                  _InfoCard(customer: customer),
                  const SizedBox(height: 20),
                  _StatsCard(customer: customer, fmt: _currencyFmt),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ── Profile Card ──────────────────────────────────────────────────────────────
class _ProfileCard extends StatelessWidget {
  final CustomerModel customer;
  final NumberFormat fmt;
  const _ProfileCard({required this.customer, required this.fmt});
  @override
  Widget build(BuildContext context) {
    final segment = customer.segment ?? 'regular';
    final segColor = segment == 'vip'
        ? const Color(0xFF7C3AED)
        : segment == 'premium'
            ? AppTheme.secondaryColor
            : const Color(0xFF059669);
    final segBg = segment == 'vip'
        ? const Color(0xFFF5F3FF)
        : segment == 'premium'
            ? const Color(0xFFEEF2FF)
            : const Color(0xFFECFDF5);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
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
          CircleAvatar(
            radius: 36,
            backgroundColor: segColor.withOpacity(0.15),
            child: Text(
                customer.name.isNotEmpty ? customer.name[0].toUpperCase() : '?',
                style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: segColor)),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(customer.name,
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary)),
                const SizedBox(height: 4),
                Text(customer.email,
                    style: const TextStyle(
                        fontSize: 13, color: AppTheme.textSecondary)),
                const SizedBox(height: 10),
                Row(children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                        color: segBg, borderRadius: BorderRadius.circular(20)),
                    child: Text(segment.toUpperCase(),
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: segColor)),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: customer.isActive
                          ? const Color(0xFFE8FFF0)
                          : const Color(0xFFFFF0F0),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(customer.isActive ? 'Aktif' : 'Nonaktif',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: customer.isActive
                                ? const Color(0xFF00C853)
                                : AppTheme.errorColor)),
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

// ── Info Card ─────────────────────────────────────────────────────────────────
class _InfoCard extends StatelessWidget {
  final CustomerModel customer;
  const _InfoCard({required this.customer});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.borderLight)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Informasi Kontak',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary)),
            const Divider(height: 20),
            _Row(Icons.email_outlined, 'Email', customer.email),
            _Row(Icons.phone_outlined, 'Telepon', customer.phone ?? '-'),
            _Row(Icons.location_on_outlined, 'Kota', customer.city ?? '-'),
            _Row(Icons.calendar_today_outlined, 'Bergabung',
                customer.createdAt ?? '-'),
          ],
        ),
      );
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _Row(this.icon, this.label, this.value);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(icon, size: 16, color: AppTheme.textMuted),
            const SizedBox(width: 10),
            SizedBox(
                width: 90,
                child: Text(label,
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.textMuted))),
            Expanded(
                child: Text(value,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textPrimary))),
          ],
        ),
      );
}

// ── Stats Card ────────────────────────────────────────────────────────────────
class _StatsCard extends StatelessWidget {
  final CustomerModel customer;
  final NumberFormat fmt;
  const _StatsCard({required this.customer, required this.fmt});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.borderLight)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Statistik Pembelian',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary)),
            const Divider(height: 20),
            Row(
              children: [
                _StatBox('Total Order', '${customer.totalOrders ?? 0}',
                    Icons.shopping_bag_outlined, AppTheme.secondaryColor),
                const SizedBox(width: 12),
                _StatBox(
                    'Total Belanja',
                    fmt.format(customer.totalSpent ?? 0),
                    Icons.account_balance_wallet_outlined,
                    const Color(0xFF00C853)),
              ],
            ),
          ],
        ),
      );
}

class _StatBox extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _StatBox(this.label, this.value, this.icon, this.color);
  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12)),
          child: Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 10),
              Expanded(
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value,
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: color)),
                  Text(label,
                      style: const TextStyle(
                          fontSize: 11, color: AppTheme.textMuted)),
                ],
              )),
            ],
          ),
        ),
      );
}
