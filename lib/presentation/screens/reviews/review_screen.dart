// Lokasi: flutter_app/lib/presentation/screens/reviews/review_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/network/api_service.dart';

// ════════════════════════════════════════════════════════════════════════════
// MODEL
// ════════════════════════════════════════════════════════════════════════════
class _Review {
  final int id, rating;
  final String product, customer, comment, date, status, avatar;
  final bool isVerified;
  const _Review({
    required this.id,
    required this.rating,
    required this.product,
    required this.customer,
    required this.comment,
    required this.date,
    required this.status,
    required this.avatar,
    this.isVerified = false,
  });
}

final _reviews = [
  const _Review(
      id: 1,
      rating: 5,
      product: 'iPhone 15 Pro Max',
      customer: 'Budi Santoso',
      avatar: '👨',
      comment:
          'Produk original, pengiriman super cepat! Packaging aman dan rapi. Recommended banget buat yang mau beli iPhone 15 Pro Max.',
      date: '06 Mar 2026',
      status: 'published',
      isVerified: true),
  const _Review(
      id: 2,
      rating: 4,
      product: 'MacBook Air M2',
      customer: 'Siti Rahayu',
      avatar: '👩',
      comment:
          'Laptop kencang banget, baterai awet seharian. Minus-nya agak lama prosesnya tapi worth it.',
      date: '05 Mar 2026',
      status: 'published',
      isVerified: true),
  const _Review(
      id: 3,
      rating: 2,
      product: 'Sony WH-1000XM5',
      customer: 'Ahmad Fauzi',
      avatar: '🧑',
      comment:
          'Kualitas suara oke tapi ada masalah di koneksi Bluetooth yang sering putus. Minta tukar.',
      date: '04 Mar 2026',
      status: 'pending',
      isVerified: false),
  const _Review(
      id: 4,
      rating: 5,
      product: 'Apple Watch S9',
      customer: 'Dewi Kusuma',
      avatar: '👩',
      comment:
          'Jam tangan pintar terbaik yang pernah saya pakai! Fitur health tracking sangat akurat.',
      date: '04 Mar 2026',
      status: 'published',
      isVerified: true),
  const _Review(
      id: 5,
      rating: 1,
      product: 'PlayStation 5',
      customer: 'Rizki Pratama',
      avatar: '👦',
      comment:
          'Barang tidak sesuai foto, bukan PS5 asli. Minta refund segera!!!',
      date: '03 Mar 2026',
      status: 'flagged',
      isVerified: false),
  const _Review(
      id: 6,
      rating: 4,
      product: 'Canon EOS R50',
      customer: 'Lina Marlina',
      avatar: '👩',
      comment:
          'Kamera bagus untuk pemula, hasil foto tajam. Baterai sedikit boros tapi overall puas.',
      date: '02 Mar 2026',
      status: 'published',
      isVerified: true),
  const _Review(
      id: 7,
      rating: 5,
      product: 'Kemeja Batik Tulis',
      customer: 'Hendra W.',
      avatar: '👨',
      comment:
          'Motif batiknya cantik banget, bahan adem. Jadi pilihan utama untuk acara formal.',
      date: '01 Mar 2026',
      status: 'published',
      isVerified: true),
  const _Review(
      id: 8,
      rating: 3,
      product: 'Nike Air Max 270',
      customer: 'Putri A.',
      avatar: '👩',
      comment:
          'Sepatu nyaman dipakai lari, tapi ukurannya sedikit lebih besar dari biasanya.',
      date: '28 Feb 2026',
      status: 'pending',
      isVerified: false),
];

// ════════════════════════════════════════════════════════════════════════════
// SCREEN
// ════════════════════════════════════════════════════════════════════════════
class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key});
  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  String _filter = 'Semua';
  bool _loading = true;
  List<Map<String, dynamic>> _apiReviews = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadReviews());
  }

  Future<void> _loadReviews() async {
    setState(() => _loading = true);
    try {
      final resp = await ApiService().getReviews(
        status: _filter == 'Semua' ? null : _filterMap[_filter],
      );
      final body = resp.data;
      final list =
          body['data'] is List ? body['data'] : (body['data']?['data'] ?? []);
      setState(() => _apiReviews = List<Map<String, dynamic>>.from(list));
    } catch (_) {}
    setState(() => _loading = false);
  }

  final _filterMap = {
    'Terbit': 'published',
    'Pending': 'pending',
    'Ditandai': 'flagged',
    'Ditolak': 'rejected'
  };
  String _ratingFilter = 'Semua';

  List<_Review> get _filtered => _reviews.where((r) {
        final matchStatus = _filter == 'Semua' ||
            (_filter == 'Diterbitkan' && r.status == 'published') ||
            (_filter == 'Pending' && r.status == 'pending') ||
            (_filter == 'Ditandai' && r.status == 'flagged');
        final matchRating = _ratingFilter == 'Semua' ||
            r.rating == int.tryParse(_ratingFilter.replaceAll('⭐', '').trim());
        return matchStatus && matchRating;
      }).toList();

  double get _avgRating =>
      _reviews.fold(0.0, (s, r) => s + r.rating) / _reviews.length;
  Map<int, int> get _ratingDist {
    final m = <int, int>{5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    for (final r in _reviews) m[r.rating] = (m[r.rating] ?? 0) + 1;
    return m;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 280, child: _buildSummaryCard()),
              const SizedBox(width: 16),
              Expanded(
                  child: Column(
                children: [
                  _buildFilterBar(),
                  const SizedBox(height: 12),
                  ..._filtered.map(_buildReviewCard),
                ],
              )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Review & Rating',
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary)),
              Text('Kelola ulasan produk dari pelanggan',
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
      ],
    );
  }

  Widget _buildSummaryCard() {
    final dist = _ratingDist;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        children: [
          // Overall score
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_avgRating.toStringAsFixed(1),
                          style: const TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.w900,
                              color: Colors.white)),
                      Row(
                        children: List.generate(
                            5,
                            (i) => Icon(
                                  i < _avgRating.round()
                                      ? Icons.star_rounded
                                      : Icons.star_outline_rounded,
                                  color: const Color(0xFFFFD700),
                                  size: 16,
                                )),
                      ),
                      const SizedBox(height: 4),
                      Text('dari ${_reviews.length} ulasan',
                          style: TextStyle(
                              fontSize: 11,
                              color: Colors.white.withOpacity(0.8))),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Distribution
          ...List.generate(5, (i) {
            final star = 5 - i;
            final count = dist[star] ?? 0;
            final pct = _reviews.isNotEmpty ? count / _reviews.length : 0.0;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Text('$star',
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w700)),
                  const Icon(Icons.star_rounded,
                      size: 13, color: Color(0xFFFFD700)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: pct,
                        backgroundColor: AppTheme.borderLight,
                        valueColor: AlwaysStoppedAnimation(star >= 4
                            ? AppTheme.successColor
                            : star == 3
                                ? AppTheme.warningColor
                                : AppTheme.errorColor),
                        minHeight: 8,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 20,
                    child: Text('$count',
                        style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textSecondary)),
                  ),
                ],
              ),
            );
          }),
          const Divider(height: 20),
          // Status summary
          ...[
            [
              'Diterbitkan',
              _reviews.where((r) => r.status == 'published').length,
              AppTheme.successColor
            ],
            [
              'Pending',
              _reviews.where((r) => r.status == 'pending').length,
              AppTheme.warningColor
            ],
            [
              'Ditandai',
              _reviews.where((r) => r.status == 'flagged').length,
              AppTheme.errorColor
            ],
          ].map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                            color: s[2] as Color, shape: BoxShape.circle)),
                    const SizedBox(width: 8),
                    Text(s[0] as String,
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.textSecondary)),
                    const Spacer(),
                    Text('${s[1]}',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: s[2] as Color)),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Column(
      children: [
        // Status filter
        Row(
          children: ['Semua', 'Diterbitkan', 'Pending', 'Ditandai'].map((f) {
            final isActive = _filter == f;
            final color = f == 'Ditandai'
                ? AppTheme.errorColor
                : f == 'Pending'
                    ? AppTheme.warningColor
                    : AppTheme.secondaryColor;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => setState(() => _filter = f),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isActive ? color : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: isActive ? color : AppTheme.borderLight),
                  ),
                  child: Text(f,
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isActive
                              ? Colors.white
                              : AppTheme.textSecondary)),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        // Rating filter
        Row(
          children: ['Semua', '5⭐', '4⭐', '3⭐', '2⭐', '1⭐'].map((f) {
            final isActive = _ratingFilter == f;
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: GestureDetector(
                onTap: () => setState(() => _ratingFilter = f),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: isActive
                        ? const Color(0xFFFFD700).withOpacity(0.15)
                        : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                        color: isActive
                            ? const Color(0xFFFFD700)
                            : Colors.transparent),
                  ),
                  child: Text(f,
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isActive
                              ? const Color(0xFFE65100)
                              : AppTheme.textSecondary)),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildReviewCard(_Review r) {
    final statusColor = r.status == 'published'
        ? AppTheme.successColor
        : r.status == 'pending'
            ? AppTheme.warningColor
            : AppTheme.errorColor;
    final statusLabel = r.status == 'published'
        ? 'Diterbitkan'
        : r.status == 'pending'
            ? 'Pending'
            : '⚑ Ditandai';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: r.status == 'flagged'
            ? AppTheme.errorColor.withOpacity(0.02)
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: r.status == 'flagged'
              ? AppTheme.errorColor.withOpacity(0.3)
              : AppTheme.borderLight,
          width: r.status == 'flagged' ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Avatar
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppTheme.secondaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                    child:
                        Text(r.avatar, style: const TextStyle(fontSize: 20))),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(r.customer,
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w700)),
                        if (r.isVerified) ...[
                          const SizedBox(width: 4),
                          const Icon(Icons.verified_rounded,
                              size: 13, color: AppTheme.secondaryColor),
                          const Text(' Terverifikasi',
                              style: TextStyle(
                                  fontSize: 10,
                                  color: AppTheme.secondaryColor,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ],
                    ),
                    Text(r.product,
                        style: const TextStyle(
                            fontSize: 11, color: AppTheme.textMuted)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    children: List.generate(
                        5,
                        (i) => Icon(
                              i < r.rating
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              color: const Color(0xFFFFD700),
                              size: 14,
                            )),
                  ),
                  Text(r.date,
                      style: const TextStyle(
                          fontSize: 10, color: AppTheme.textMuted)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(r.comment,
              style: const TextStyle(
                  fontSize: 12, color: AppTheme.textSecondary, height: 1.5)),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(5)),
                child: Text(statusLabel,
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: statusColor)),
              ),
              const Spacer(),
              if (r.status == 'pending') ...[
                TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(
                      foregroundColor: AppTheme.successColor,
                      padding: const EdgeInsets.symmetric(horizontal: 10)),
                  child:
                      const Text('Terbitkan', style: TextStyle(fontSize: 12)),
                ),
                TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(
                      foregroundColor: AppTheme.errorColor,
                      padding: const EdgeInsets.symmetric(horizontal: 10)),
                  child: const Text('Tolak', style: TextStyle(fontSize: 12)),
                ),
              ],
              if (r.status == 'flagged')
                TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(
                      foregroundColor: AppTheme.errorColor,
                      padding: const EdgeInsets.symmetric(horizontal: 10)),
                  child: const Text('Hapus Review',
                      style: TextStyle(fontSize: 12)),
                ),
              if (r.status == 'published')
                TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(
                      foregroundColor: AppTheme.secondaryColor,
                      padding: const EdgeInsets.symmetric(horizontal: 10)),
                  child: const Text('Balas', style: TextStyle(fontSize: 12)),
                ),
              GestureDetector(
                onTap: () {},
                child: const Icon(Icons.more_vert_rounded,
                    size: 18, color: AppTheme.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
