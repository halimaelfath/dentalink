// 1. MODEL (Cetakan Data)
class ArticleModel {
  final String title;
  final String imageUrl;
  final String author;
  final String date;
  final List<String> tags;
  final String content; // Konten lengkap artikel

  ArticleModel({
    required this.title,
    required this.imageUrl,
    required this.author,
    required this.date,
    required this.tags,
    required this.content,
  });
}

class VideoModel {
  final String title;
  final String thumbnailUrl;
  final String duration;
  final String channelName; // Tambahan info channel

  VideoModel({
    required this.title,
    required this.thumbnailUrl,
    required this.duration,
    this.channelName = 'Dokter Gigi Official',
  });
}

// 2. DATA DUMMY (Database Sementara)
// Nanti kalau sudah pakai API/Backend, bagian ini yang diganti.

final List<ArticleModel> semuaArtikel = [
  ArticleModel(
    title: 'Tips Menjaga Kesehatan Gigi tanpa perlu Periksa',
    imageUrl: 'assets/images/windows_xp_wallpaper.jpg', // Pastikan asset ada
    author: 'Dr. Budi',
    date: '17 Agustus 2025',
    tags: ['Kesehatan Gigi', 'Tips dan Trik'],
    content: 'Ini adalah konten panjang tentang cara menjaga gigi tetap sehat... (Isi artikel lengkap disini)',
  ),
  ArticleModel(
    title: 'Mengenal Penyakit Gusi dan Pencegahannya',
    imageUrl: 'assets/images/windows_xp_wallpaper.jpg',
    author: 'Dr. Andi',
    date: '10 Juni 2025',
    tags: ['Penyakit'],
    content: 'Penyakit gusi adalah infeksi jaringan lunak... (Isi artikel lengkap disini)',
  ),
  ArticleModel(
    title: 'Kenapa Gigi Bungsu Sering Sakit?',
    imageUrl: 'assets/images/windows_xp_wallpaper.jpg',
    author: 'Dr. Sarah',
    date: '20 Sep 2025',
    tags: ['Penyakit', 'Saran Dokter'],
    content: 'Gigi bungsu seringkali tumbuh miring dan menabrak gigi lain...',
  ),
];

final List<VideoModel> semuaVideo = [
  VideoModel(
    title: 'Cara Mengatasi Gigi Berlubang',
    thumbnailUrl: 'https://picsum.photos/800/420?image=1027',
    duration: '5:21',
  ),
  VideoModel(
    title: 'Simak cara sikat gigi yang benar!',
    thumbnailUrl: 'https://picsum.photos/800/421?image=1028',
    duration: '3:12',
  ),
    VideoModel(
    title: 'Apa itu Scaling Gigi?',
    thumbnailUrl: 'https://picsum.photos/800/422?image=1029',
    duration: '8:45',
  ),
];