// Lokasi: flutter_app/lib/data/models/banner_model.dart

class BannerModel {
  final int id;
  final String title;
  final String? description;
  final String image;
  final String? link;
  final String position;
  final String target;
  final bool isActive;
  final int sortOrder;
  final String? startDate;
  final String? endDate;
  final String createdAt;

  const BannerModel({
    required this.id,
    required this.title,
    this.description,
    required this.image,
    this.link,
    required this.position,
    required this.target,
    required this.isActive,
    required this.sortOrder,
    this.startDate,
    this.endDate,
    required this.createdAt,
  });

  factory BannerModel.fromJson(Map<String, dynamic> j) => BannerModel(
        id: j['id'],
        title: j['title'] ?? '',
        description: j['description'],
        image: j['image'] ?? '',
        link: j['link'],
        position: j['position'] ?? 'hero',
        target: j['target'] ?? 'all',
        isActive: j['is_active'] == true || j['is_active'] == 1,
        sortOrder: j['sort_order'] ?? 0,
        startDate: j['start_date'],
        endDate: j['end_date'],
        createdAt: j['created_at'] ?? '',
      );
}
