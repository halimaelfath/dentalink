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
  // Helper untuk memperbaiki URL (Localhost fix & Storage path)
  static String _fixUrl(String? rawUrl) {
    if (rawUrl == null || rawUrl.isEmpty) return '';

    String? finalUrl;
    
    // 0. Clean up rawUrl (remove leading ./ if exists)
    if (rawUrl.startsWith('./')) {
      rawUrl = rawUrl.substring(2);
    }
    
    // Sanitasi URL dasar (hapus /api if exists)
    String rootUrl = ApiConstants.baseUrl.replaceAll(RegExp(r'/api/?$'), '');
    
    if (rawUrl.startsWith('http')) {
      finalUrl = rawUrl;
      
      // Fix: Jika ada /images/storage/.. yang double path
      if (finalUrl.contains('/images/storage/')) {
        finalUrl = finalUrl.replaceFirst('/images/storage/', '/storage/');
      }
      
      // Fix: Jika pathnya /articles/ tapi belum ada /storage/
       if (finalUrl.contains('/articles/') && !finalUrl.contains('/storage/')) {
        finalUrl = finalUrl.replaceFirst('/articles/', '/storage/articles/');
      }
      
    } else {
      // Relative path handling
      String cleanPath = rawUrl.startsWith('/') ? rawUrl.substring(1) : rawUrl;
      
      // Jika path dimulai dengan 'images/' kemungkinan itu path dari public folder laravel
      // Tapi kita butuh akses ke 'storage' symlink biasanya. 
      // Kasus: "images/storage/articles/contoh1.jpg" (dari log user) -> harusnya "storage/articles/..."
      if (cleanPath.startsWith('images/storage/')) {
        cleanPath = cleanPath.replaceFirst('images/', ''); // Remove 'images/' prefix
      }
      
      if (cleanPath.startsWith('storage/')) {
        finalUrl = '$rootUrl/$cleanPath';
      } else if (cleanPath.startsWith('images/')) {
        // Asumsi images/ itu folder public, coba arahkan ke storage jika gagal atau map ke root
        // Tapi biasanya di Laravel storage link itu via /storage.
        // Coba force ke storage/images jika path aslinya images/
        finalUrl = '$rootUrl/storage/$cleanPath';
      } else {
        // Default relative path -> Masukkan ke storage
        finalUrl = '$rootUrl/storage/$cleanPath';
      }
    }

    // Ganti localhost/127.0.0.1 dengan Host dari Config (Real IP)
    if (finalUrl != null && (finalUrl.contains('localhost') || finalUrl.contains('127.0.0.1'))) {
      final Uri baseUri = Uri.parse(ApiConstants.baseUrl);
      final String realHost = baseUri.host;
      finalUrl = finalUrl
          .replaceAll('localhost', realHost)
          .replaceAll('127.0.0.1', realHost);
    }

    return finalUrl ?? rawUrl;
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