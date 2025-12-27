import 'package:dentalink/core/constants/api_constants.dart';

class BannerModel {
  final int id;
  final String title;
  final String description; // Bisa null jika di list, ada isinya jika detail
  final String imageUrl;
  final String date;

  BannerModel({
    required this.id,
    required this.title,
    this.description = '',
    required this.imageUrl,
    required this.date,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    String rawUrl = json['image_url'] ?? json['image'] ?? '';
    String finalUrl = '';

    if (rawUrl.isNotEmpty) {
      // FIX: Kadang backend kirim full URL tapi salah (kurang /storage/)
      // Atau kirim relative path.

      // 1. Jika sudah mengandung /storage/, percaya saja.
      if (rawUrl.contains('/storage/')) {
        finalUrl = rawUrl;
      }
      // 2. Jika full URL tapi tidak ada /storage/, kita coba perbaiki
      else if (rawUrl.startsWith('http')) {
        // Cek apakah ini URL lokal kita? (opsional, tapi aman langsung replace aja kalau pathnya banners)
        if (rawUrl.contains('/banners/')) {
          finalUrl = rawUrl.replaceFirst('/banners/', '/storage/banners/');
        } else {
          finalUrl = rawUrl; // Path lain (external?) biarkan
        }
      }
      // 3. Jika relative path (images/banners/...) atau (banners/...)
      else {
        String rootUrl = '${ApiConstants.baseUrl}'.replaceFirst(
          RegExp(r'/api/?$'),
          '',
        );

        if (rawUrl.startsWith('/')) rawUrl = rawUrl.substring(1);

        // Jaga-jaga rawUrl sudah ada 'storage/' di depannya
        if (rawUrl.startsWith('storage/')) {
          finalUrl = '$rootUrl/$rawUrl';
        } else {
          // Default: inject storage
          finalUrl = '$rootUrl/storage/$rawUrl';
        }
      }
    }

    // FIX FINAL: Ganti localhost/127.0.0.1 dengan Host dari Config (Real IP)
    // Karena Android Emulator/HP gak bisa akses 127.0.0.1 laptop.
    if (finalUrl.contains('localhost') || finalUrl.contains('127.0.0.1')) {
      final Uri baseUri = Uri.parse(ApiConstants.baseUrl);
      final String realHost = baseUri.host;

      // Ganti host lama dengan host dari config
      finalUrl = finalUrl
          .replaceAll('localhost', realHost)
          .replaceAll('127.0.0.1', realHost);

      // Opsional: pastikan port juga sama (jika beda)
      // Tapi biasanya cukup hostnya saja yang diganti
    }

    // Debugging untuk cek URL (Bisa dihapus nanti)
    // ignore: avoid_print
    print('DEBUG BANNER: Raw=$rawUrl | Final=$finalUrl');

    return BannerModel(
      id: int.parse(json['id'].toString()),
      title: json['title'] ?? 'No Title',
      description: json['description'] ?? '', // description hanya ada di detail
      imageUrl: finalUrl,
      date: json['created_at'] ?? '-',
    );
  }
}
