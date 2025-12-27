import 'package:dentalink/core/constants/api_constants.dart';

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
      if (json['tags'] is List) {
        parsedTags = List<String>.from(json['tags']);
      } else if (json['tags'] is String) {
        // Handle jika string (opsional)
      }
    }

    // Handle Image URL biar pintar kayak BannerModel
    String rawUrl = json['image_url'] ?? json['image'] ?? '';
    String finalUrl = '';

    if (rawUrl.isNotEmpty) {
      // 1. Jika sudah mengandung /storage/, percaya saja.
      if (rawUrl.contains('/storage/')) {
        finalUrl = rawUrl;
      }
      // 2. Jika full URL tapi tidak ada /storage/, kita coba perbaiki
      else if (rawUrl.startsWith('http')) {
        if (rawUrl.contains('/articles/')) {
          finalUrl = rawUrl.replaceFirst('/articles/', '/storage/articles/');
        } else {
          finalUrl = rawUrl;
        }
      }
      // 3. Jika relative path
      else {
        String rootUrl = '${ApiConstants.baseUrl}'.replaceFirst(
          RegExp(r'/api/?$'),
          '',
        );

        if (rawUrl.startsWith('/')) rawUrl = rawUrl.substring(1);

        if (rawUrl.startsWith('storage/')) {
          finalUrl = '$rootUrl/$rawUrl';
        } else {
          finalUrl = '$rootUrl/storage/$rawUrl';
        }
      }

      // FIX FINAL: Ganti localhost/127.0.0.1 dengan Host dari Config (Real IP)
      if (finalUrl.contains('localhost') || finalUrl.contains('127.0.0.1')) {
        final Uri baseUri = Uri.parse(ApiConstants.baseUrl);
        final String realHost = baseUri.host;
        finalUrl = finalUrl
            .replaceAll('localhost', realHost)
            .replaceAll('127.0.0.1', realHost);
      }
    }

    return ArticleModel(
      id: json['id'],
      title: json['title'] ?? 'Tanpa Judul',
      imageUrl: finalUrl,
      author: json['author'] ?? 'Dokter Dentalink',
      date: json['published_at'] ?? '-',
      tags: parsedTags,
      content: json['content'] ?? '',
      isSaved: json['is_saved'] ?? false,
    );
  }
}
