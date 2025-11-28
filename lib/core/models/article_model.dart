class ArticleModel {
  final int id;
  final String title;
  final String imageUrl;
  final String author;
  final String date;
  final List<String> tags;
  final String content; // Bisa null jika di list, ada isinya jika detail
  final bool isSaved;

  ArticleModel({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.author,
    required this.date,
    required this.tags,
    this.content = '',
    this.isSaved = false,
  });

  factory ArticleModel.fromJson(Map<String, dynamic> json) {
    // Handle tags karena kadang API kasih null
    List<String> parsedTags = [];
    if (json['tags'] != null) {
      // Jika tags dikirim sebagai string comma separated atau array
      if (json['tags'] is List) {
        parsedTags = List<String>.from(json['tags']);
      } else if (json['tags'] is String) {
      }
    }

    return ArticleModel(
      id: json['id'],
      title: json['title'] ?? 'Tanpa Judul',
      imageUrl: json['image_url'] ?? '',
      author: json['author'] ?? 'Dokter Dentalink',
      date: json['published_at'] ?? '-',
      tags: parsedTags,
      content: json['content'] ?? '', // Content hanya ada di detail
      isSaved: json['is_saved'] ?? false,
    );
  }
}