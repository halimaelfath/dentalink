class BannerModel {
  final int Id; 
  final String title;
  final String description; // Bisa null jika di list, ada isinya jika detail
  final String imageUrl;
  final String date;

  BannerModel({
    required this.Id,
    required this.title, 
    this.description = '',
    required this.imageUrl,
    required this.date,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      Id: int.parse(json['id'].toString()), 
      title: json['title'] ?? 'No Title',
      description: json['description'] ?? '', // description hanya ada di detail
      imageUrl: json['image_url'] ?? '',
      date: json['created_at'] ?? '-',
    );
  }
}