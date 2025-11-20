import 'package:dentalink/core/constants/api_constants.dart';

class ArticleModel {
  final int id;
  final String title;
  final String imageUrl;
  final String author;
  final String date;
  final List<String> tags;
  final String content; // Bisa null jika di list, ada isinya jika detail

  ArticleModel({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.author,
    required this.date,
    required this.tags,
    this.content = '',
  });

  factory ArticleModel.fromJson(Map<String, dynamic> json) {
    // Handle tags karena kadang API kasih null
    List<String> parsedTags = [];
    if (json['tags'] != null) {
      // Jika tags dikirim sebagai string comma separated atau array
      if (json['tags'] is List) {
        parsedTags = List<String>.from(json['tags']);
      } else if (json['tags'] is String) {
         // logic lain jika string, tapi asumsi array sesuai controller
      }
    }

    // Handle Image URL (apakah full path atau relative)
    String img = json['image_url'] ?? '';
    // if (!img.startsWith('http://127.0.0.1:8000')) {
    //   img = '${ApiConstants.articleBaseUrl}/$img';
    // }

    return ArticleModel(
      id: json['id'],
      title: json['title'] ?? 'Tanpa Judul',
      imageUrl: img,
      author: json['author'] ?? 'Admin',
      date: json['published_at'] ?? '-',
      tags: parsedTags,
      content: json['content'] ?? '', // Content hanya ada di detail
    );
  }
}

class VideoModel {
  final int id;
  final String title;
  final String thumbnailUrl;
  final String youtubeId; // Kita butuh ID ini untuk player
  final String duration; // API Laravel kamu belum kirim duration, kita set default dulu

  VideoModel({
    required this.id,
    required this.title,
    required this.thumbnailUrl,
    required this.youtubeId,
    this.duration = 'Nonton', // Default text
  });

  factory VideoModel.fromJson(Map<String, dynamic> json) {
    return VideoModel(
      id: json['id'],
      title: json['title'] ?? 'Video Edukasi',
      thumbnailUrl: json['thumbnail'] ?? '',
      youtubeId: json['youtube_id'] ?? '',
    );
  }
}