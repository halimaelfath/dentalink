import 'package:flutter/foundation.dart';
import 'package:dentalink/core/models/banner_model.dart';

// Service untuk mengelola data banner.
class BannerService {
  
  /// Mengambil daftar banner.
  /// 
  /// Di masa depan, method ini bisa diubah menjadi async untuk mengambil data
  /// dari API (misalnya: `Future<List<BannerModel>> getBanners() async`).
  /// 
  /// Contoh pemanggilan API:
  ///
  /// Future<List<BannerModel>> getBanners() async {
  ///   try {
  ///     // Ganti dengan URL API Anda
  ///     final response = await http.get(Uri.parse('https://api.example.com/banners'));
  ///     if (response.statusCode == 200) {
  ///       final List<dynamic> data = json.decode(response.body);
  ///       return data.map((item) => BannerModel.fromJson(item)).toList();
  ///     } else {
  ///       throw Exception('Failed to load banners');
  ///     }
  ///   } catch (e) {
  ///     debugPrint('Error fetching banners: $e');
  ///     return []; // Kembalikan list kosong jika terjadi error
  ///   }
  /// }
  
  List<BannerModel> getBanners() {
    // Data dummy untuk simulasi.
    final now = DateTime.now();
    return [
      BannerModel(
        bannerId: 1,
        imagePath: 'assets/artikel1.png',
        createdAt: now,
        updatedAt: now,
      ),
      BannerModel(
        bannerId: 2,
        imagePath: 'assets/artikel2.png',
        createdAt: now,
        updatedAt: now,
      ),
      BannerModel(
        bannerId: 3,
        imagePath: 'assets/artikel3.png',
        createdAt: now,
        updatedAt: now,
      ),
    ];
  }
}
