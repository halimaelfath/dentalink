class BannerModel {
  final int Id; 
  final String title;
  final String? description; 
  final String imageUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  BannerModel({
    required this.Id,
    required this.title, 
    this.description, 
    required this.imageUrl,
    this.createdAt,
    this.updatedAt,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      Id: int.parse(json['id'].toString()), 
      title: json['title'] ?? 'No Title',
      description: json['description'],
      imageUrl: json['image_url'] ?? '',
      createdAt: json['created_at'] != null 
          ? DateTime.tryParse(json['created_at']) 
          : null,
      updatedAt: json['updated_at'] != null 
          ? DateTime.tryParse(json['updated_at']) 
          : null,
    );
  }
}