import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/network/api_service.dart';
import '../../../core/animations/app_animations.dart';

class _Shipment {
  final String orderId,
      customer,
      resi,
      courier,
      service,
      origin,
      destination,
      status,
      estimasi,
      lastUpdate;
  final double weight;
  const _Shipment({
    required this.orderId,
    required this.customer,
    required this.resi,
    required this.courier,
    required this.service,
    required this.origin,
    required this.destination,
    required this.status,
    required this.estimasi,
    required this.lastUpdate,
    required this.weight,
  });
}

class _TrackEvent {
  final String time, location, description;
  final bool isLatest;
  const _TrackEvent(
      {required this.time,
      required this.location,
      required this.description,
      this.isLatest = false});
}

class _CourierRate {
  final String name, logo, service, duration;
  final int price;
  final bool isRecommended;
  const _CourierRate(
      {required this.name,
      required this.logo,
      required this.service,
      required this.duration,
      required this.price,
      this.isRecommended = false});
}

final _shipments = [
  const _Shipment(
      orderId: '#ORD-2026-020',
      customer: 'Budi Santoso',
      resi: 'JNE123456789ID',
      courier: 'JNE',
      service: 'REG',
      origin: 'Jakarta',
      destination: 'Bandung',
      status: 'on_delivery',
      estimasi: '07 Mar 2026',
      lastUpdate: '06 Mar 2026 10:30',
      weight: 1.2),
  const _Shipment(
      orderId: '#ORD-2026-019',
      customer: 'Siti Rahayu',
      resi: 'JXT987654321',
      courier: 'J&T',
      service: 'EZ',
      origin: 'Jakarta',
      destination: 'Surabaya',
      status: 'in_warehouse',
      estimasi: '08 Mar 2026',
      lastUpdate: '06 Mar 2026 08:15',
      weight: 2.5),
  const _Shipment(
      orderId: '#ORD-2026-018',
      customer: 'Ahmad Fauzi',
      resi: 'SCEP112233445',
      courier: 'SiCepat',
      service: 'BEST',
      origin: 'Jakarta',
      destination: 'Medan',
      status: 'delivered',
      estimasi: '05 Mar 2026',
      lastUpdate: '05 Mar 2026 14:20',
      weight: 0.8),
  const _Shipment(
      orderId: '#ORD-2026-017',
      customer: 'Dewi Kusuma',
      resi: '',
      courier: '-',
      service: '-',
      origin: 'Jakarta',
      destination: 'Yogyakarta',
      status: 'pending',
      estimasi: '-',
      lastUpdate: '-',
      weight: 3.0),
  const _Shipment(
      orderId: '#ORD-2026-016',
      customer: 'Rizki Pratama',
      resi: 'ANTR556677889',
      courier: 'Anteraja',
      service: 'Same Day',
      origin: 'Jakarta',
      destination: 'Depok',
      status: 'delivered',
      estimasi: '04 Mar 2026',
      lastUpdate: '04 Mar 2026 18:45',
      weight: 0.5),
];

final _trackEvents = [
  const _TrackEvent(
      time: '06 Mar 2026, 10:30',
      location: 'Jakarta Selatan',
      description: 'Paket sedang dalam pengiriman menuju tujuan akhir',
      isLatest: true),
  const _TrackEvent(
      time: '06 Mar 2026, 07:00',
      location: 'Hub JNE Jakarta',
      description: 'Paket telah dikirim dari gudang ke kurir pengantar'),
  const _TrackEvent(
      time: '05 Mar 2026, 22:15',
      location: 'Hub JNE Jakarta',
      description: 'Paket tiba di gudang Jakarta dan sedang diproses'),
  const _TrackEvent(
      time: '05 Mar 2026, 15:30',
      location: 'Seller / Toko',
      description: 'Paket telah diserahkan kepada kurir JNE'),
  const _TrackEvent(
      time: '05 Mar 2026, 10:00',
      location: 'Seller / Toko',
      description: 'Pesanan dikemas dan siap dikirim'),
];

final _courierRates = [
  const _CourierRate(
      name: 'SiCepat',
      logo: '⚡',
      service: 'BEST',
      duration: '1-2 hari',
      price: 15000,
      isRecommended: true),
  const _CourierRate(
      name: 'J&T',
      logo: '📦',
      service: 'EZ',
      duration: '2-3 hari',
      price: 18000),
  const _CourierRate(
      name: 'JNE',
      logo: '🚚',
      service: 'REG',
      duration: '2-3 hari',
      price: 20000),
  const _CourierRate(
      name: 'Anteraja',
      logo: '🏎️',
      service: 'Same Day',
      duration: 'Hari ini',
      price: 35000),
  const _CourierRate(
      name: 'Pos Indonesia',
      logo: '🏣',
      service: 'Paket Kilat',
      duration: '3-4 hari',
      price: 12000),
  const _CourierRate(
      name: 'Ninja Xpress',
      logo: '🥷',
      service: 'Standard',
      duration: '3-5 hari',
      price: 14000),
];

class ShippingScreen extends StatefulWidget {
  const ShippingScreen({super.key});
  @override
  State<ShippingScreen> createState() => _ShippingScreenState();
}

class _ShippingScreenState extends State<ShippingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  String _filter = 'Semua';

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  List<_Shipment> get _filtered => _shipments.where((s) {
        if (_filter == 'Semua') return true;
        if (_filter == 'Menunggu') return s.status == 'pending';
        if (_filter == 'Dalam Proses')
          return s.status == 'in_warehouse' || s.status == 'on_delivery';
        if (_filter == 'Terkirim') return s.status == 'delivered';
        return true;
      }).toList();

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
              _buildShipmentTab(),
              _buildRatesTab(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: const [
          Text(
            'Pengiriman',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          Icon(
            Icons.local_shipping_rounded,
            size: 28,
            color: AppTheme.secondaryColor,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards() {
    final onDelivery =
        _shipments.where((s) => s.status == 'on_delivery').length;
    final delivered = _shipments.where((s) => s.status == 'delivered').length;
    final pending = _shipments.where((s) => s.status == 'pending').length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
      child: Row(
        children: [
          _summaryCard('Dalam Pengiriman', onDelivery.toString(),
              Icons.local_shipping_rounded, AppTheme.primaryColor),
          const SizedBox(width: 10),
          _summaryCard('Terkirim', delivered.toString(),
              Icons.check_circle_rounded, AppTheme.successColor),
          const SizedBox(width: 10),
          _summaryCard('Menunggu', pending.toString(),
              Icons.hourglass_empty_rounded, AppTheme.warningColor),
        ],
      ),
    );
  }

  Widget _summaryCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: Border.all(color: AppTheme.borderLight),
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 14, 24, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: TabBar(
        controller: _tab,
        indicator: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: AppTheme.secondaryColor),
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: Colors.white,
        unselectedLabelColor: AppTheme.textSecondary,
        labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        dividerColor: Colors.transparent,
        padding: const EdgeInsets.all(4),
        tabs: const [
          Tab(text: 'Daftar Pengiriman'),
          Tab(text: 'Cek Ongkir'),
        ],
      ),
    );
  }

  Widget _buildShipmentTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _filter,
                  items: const [
                    DropdownMenuItem(value: 'Semua', child: Text('Semua')),
                    DropdownMenuItem(
                        value: 'Menunggu', child: Text('Menunggu')),
                    DropdownMenuItem(
                        value: 'Dalam Proses', child: Text('Dalam Proses')),
                    DropdownMenuItem(
                        value: 'Terkirim', child: Text('Terkirim')),
                  ],
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    isDense: true,
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                  onChanged: (v) {
                    if (v != null) {
                      setState(() {
                        _filter = v;
                      });
                    }
                  },
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                onPressed: _showTrackingDialog,
                icon: const Icon(Icons.search, size: 18),
                label: const Text('Lacak'),
                style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12)),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 20),
            itemCount: _filtered.length,
            itemBuilder: (_, index) {
              return _buildShipmentCard(_filtered[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildShipmentCard(_Shipment s) {
    final statusData = _statusData(s.status);
    final color = statusData['color'] as Color;
    final label = statusData['label'] as String;
    final icon = statusData['icon'] as IconData;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 10),
              Text(
                s.orderId,
                style:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  label,
                  style: TextStyle(color: color, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Resi: ${s.resi.isEmpty ? '-' : s.resi}',
            style: const TextStyle(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 6),
          Text(
            'Tujuan: ${s.destination}',
            style: const TextStyle(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                s.courier == '-'
                    ? 'Kurir: -'
                    : 'Kurir: ${s.courier} / ${s.service}',
                style: const TextStyle(color: AppTheme.textSecondary),
              ),
              const Spacer(),
              Text(
                'Estimasi: ${s.estimasi}',
                style: const TextStyle(color: AppTheme.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ElevatedButton(
                onPressed: () => _showTrackingDetail(s),
                child: const Text('Detail'),
                style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 10)),
              ),
              const SizedBox(width: 10),
              OutlinedButton(
                onPressed: () => _showAssignCourierDialog(s),
                child: const Text('Atur Kurir'),
                style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 10)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRatesTab() {
    final originCtrl = TextEditingController(text: 'Jakarta Selatan');
    final destCtrl = TextEditingController(text: 'Bandung');
    final weightCtrl = TextEditingController(text: '1.5');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Cek Ongkir',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          TextField(
            controller: originCtrl,
            decoration: const InputDecoration(
              labelText: 'Asal',
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: destCtrl,
            decoration: const InputDecoration(
              labelText: 'Tujuan',
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: weightCtrl,
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Berat (kg)',
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              HapticFeedback.lightImpact();
              FocusScope.of(context).unfocus();
            },
            child: const Text('Cek'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            ),
          ),
          const SizedBox(height: 18),
          ..._courierRates.map((rate) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.borderLight),
              ),
              child: Row(
                children: [
                  Text(rate.logo, style: const TextStyle(fontSize: 20)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          rate.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${rate.service} • ${rate.duration}',
                          style: const TextStyle(
                              color: AppTheme.textSecondary, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    'Rp ${_fmt(rate.price.toDouble())}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  void _showTrackingDialog() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Lacak Resi Pengiriman'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            labelText: 'Masukkan nomor resi',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Lacak'),
          ),
        ],
      ),
    );
  }

  void _showTrackingDetail(_Shipment s) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Detail Pengiriman ${s.orderId}'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var ev in _trackEvents)
                ListTile(
                  dense: true,
                  title: Text(ev.description),
                  subtitle: Text('${ev.time} • ${ev.location}'),
                  leading: Icon(
                    ev.isLatest ? Icons.check_circle : Icons.circle,
                    color: ev.isLatest
                        ? AppTheme.secondaryColor
                        : AppTheme.textSecondary,
                    size: 18,
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showAssignCourierDialog(_Shipment s) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Atur Kurir untuk ${s.orderId}'),
        content: const Text('Fitur ini masih dalam pengembangan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _statusData(String status) {
    return switch (status) {
      'pending' => {
          'color': AppTheme.warningColor,
          'label': 'Menunggu',
          'icon': Icons.hourglass_empty_rounded
        },
      'in_warehouse' => {
          'color': AppTheme.primaryColor,
          'label': 'Di Gudang',
          'icon': Icons.store_rounded
        },
      'on_delivery' => {
          'color': AppTheme.secondaryColor,
          'label': 'Dalam Pengiriman',
          'icon': Icons.local_shipping_rounded
        },
      'delivered' => {
          'color': AppTheme.successColor,
          'label': 'Terkirim',
          'icon': Icons.check_circle_rounded
        },
      _ => {
          'color': AppTheme.textSecondary,
          'label': 'Unknown',
          'icon': Icons.help_outline_rounded
        }
    };
  }
}

String _fmt(double v) {
  final s = v.toInt().toString();
  final b = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return b.toString();
}
