import 'package:flutter/material.dart';
import '../../../education/presentation/pages/education_layout.dart';
import 'package:dentalink/core/widgets/article_card.dart';
import 'package:dentalink/core/widgets/section_header.dart';
import 'package:dentalink/core/models/article_model.dart';
import 'package:dentalink/core/services/article_api_service.dart';

class ArtikelPage extends StatefulWidget {
  @override
  State<ArtikelPage> createState() => _ArtikelPageState();
}

class _ArtikelPageState extends State<ArtikelPage> {
  // Variabel untuk menampung request API
  late Future<List<ArticleModel>> _articlesFuture;

  @override
  void initState() {
    super.initState();
    // Panggil API fetchArticles() saat halaman pertama kali dibuat
    _articlesFuture = ArticleApiService().fetchArticles();
  }

  @override
  Widget build(BuildContext context) {
    return EdukasiLayout(
      selectedIndex: 1, // Tab 'Artikel' aktif
      body: FutureBuilder<List<ArticleModel>>(
        future: _articlesFuture,
        builder: (context, snapshot) {
          // 1. State Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } 
          // 2. State Error
          else if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 48, color: Colors.red),
                    SizedBox(height: 8),
                    Text("Gagal memuat artikel.", style: TextStyle(color: Colors.grey)),
                    Text(snapshot.error.toString(), textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
                    SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _articlesFuture = ArticleApiService().fetchArticles();
                        });
                      },
                      child: Text("Coba Lagi"),
                    )
                  ],
                ),
              ),
            );
          } 
          // 3. State Kosong (Data berhasil diambil tapi array kosong)
          else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text("Belum ada artikel yang tersedia."));
          }

          // 4. State Sukses (Ada Data)
          final articles = snapshot.data!;

          return ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            // ItemCount: Header + Jumlah Data + Spacer Bawah
            itemCount: articles.length + 2, 
            itemBuilder: (context, index) {
              // --- HEADER (Index 0) ---
              if (index == 0) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      title: 'Semua Artikel',
                      subtitle: 'Daftar lengkap artikel kesehatan gigi',
                    ),
                    SizedBox(height: 12),
                  ],
                );
              }

              // --- SPACER BAWAH (Index Terakhir) ---
              if (index == articles.length + 1) {
                return SizedBox(height: 60);
              }

              // --- KONTEN (Index 1 s/d N) ---
              // Kita ambil data ke-(index-1) karena index 0 dipakai header
              final artikel = articles[index - 1];

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: ArticleCard(data: artikel), // Otomatis punya fitur klik & fetch detail
              );
            },
          );
        },
      ),
    );
  }
}