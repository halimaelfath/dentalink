// Model untuk merepresentasikan data sebuah banner, sesuai dengan struktur database.
class BannerModel {
  final int bannerId;
  final String imagePath;
  final DateTime createdAt;
  final DateTime updatedAt;

  BannerModel({
    required this.bannerId,
    required this.imagePath,
    required this.createdAt,
    required this.updatedAt,
  });

  // Factory constructor untuk membuat instance BannerModel dari JSON.
  // Ini mengasumsikan nama field dari API adalah snake_case (banner_id, image_path, dll).
  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      bannerId: json['banner_id'] as int,
      imagePath: json['image_path'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
}
