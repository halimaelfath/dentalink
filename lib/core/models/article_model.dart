import 'package:dentalink/core/constants/api_constants.dart';

class ArticleModel {
  final int id;
  final String title;
  final String imageUrl;
  final String author;
  final String authorImageUrl;
  final String date;
  final List<String> tags;
  final String content;
  final bool isSaved;

  ArticleModel({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.author,
    required this.authorImageUrl,
    required this.date,
    required this.tags,
    this.content = '',
    this.isSaved = false,
  });

  // Helper untuk memperbaiki URL (Localhost fix & Storage path)
  static String _fixUrl(String? rawUrl) {
    if (rawUrl == null || rawUrl.isEmpty) return '';

    String finalUrl = '';

    // Jika sudah mengandung /storage/
    if (rawUrl.contains('/storage/')) {
      finalUrl = rawUrl;
    }
    // Jika full URL tapi tidak ada /storage/
    else if (rawUrl.startsWith('http')) {
      // Logic khusus artikel jika pathnya aneh
      if (rawUrl.contains('/articles/')) {
        finalUrl = rawUrl.replaceFirst('/articles/', '/storage/articles/');
      } else {
        finalUrl = rawUrl;
      }
    }
    // 3. Jika relative path
    else {
      String rootUrl = ApiConstants.baseUrl.replaceFirst(
        RegExp(r'/api/?$'),
        '',
      );

      String cleanPath = rawUrl.startsWith('/') ? rawUrl.substring(1) : rawUrl;
      
      if (cleanPath.startsWith('storage/')) {
        finalUrl = '$rootUrl/$cleanPath';
      } else {
        finalUrl = '$rootUrl/storage/$cleanPath';
      }
    }

    // Ganti localhost/127.0.0.1 dengan Host dari Config (Real IP)
    if (finalUrl.contains('localhost') || finalUrl.contains('127.0.0.1')) {
      final Uri baseUri = Uri.parse(ApiConstants.baseUrl);
      final String realHost = baseUri.host;
      finalUrl = finalUrl
          .replaceAll('localhost', realHost)
          .replaceAll('127.0.0.1', realHost);
    }

    return finalUrl;
  }

  factory ArticleModel.fromJson(Map<String, dynamic> json) {
    // Handle tags
    List<String> parsedTags = [];
    if (json['tags'] != null) {
      if (json['tags'] is List) {
        parsedTags = List<String>.from(json['tags']);
      } else if (json['tags'] is String) {
        // Handle string if necessary
      }
    }

    // Parse URL Gambar Artikel
    String fixedArticleImage = _fixUrl(json['image_url'] ?? json['image']);
    
    // Parse URL Gambar Author
    String fixedAuthorImage = _fixUrl(json['author_image_url']);

    return ArticleModel(
      id: json['id'],
      title: json['title'] ?? 'Tanpa Judul',
      imageUrl: fixedArticleImage,
      author: json['author'] ?? 'Dokter Dentalink',
      authorImageUrl: fixedAuthorImage, // <--- Masukkan hasil parse
      date: json['published_at'] ?? '-',
      tags: parsedTags,
      content: json['content'] ?? '',
      isSaved: json['is_saved'] ?? false,
    );
  }
}