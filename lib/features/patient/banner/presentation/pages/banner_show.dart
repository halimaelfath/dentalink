import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:dentalink/core/models/banner_model.dart';
import 'package:dentalink/core/services/banner_service.dart';

class BannerShowScreen extends StatefulWidget {
  final BannerModel? banner;
  final int? id;

  const BannerShowScreen({
    super.key, 
    this.banner, 
    this.id
  });

  @override
  State<BannerShowScreen> createState() => _BannerShowScreenState();
}

class _BannerShowScreenState extends State<BannerShowScreen> {
  BannerModel? _displayBanner;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // --- LOGIKA MEMUAT DATA ---
  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      if (widget.banner != null) {
        // Gunakan data yang dikirim dari halaman sebelumnya
        _displayBanner = widget.banner;
      } else if (widget.id != null) {
        // Ambil detail dari API jika hanya ID yang tersedia
        _displayBanner = await BannerApiService().fetchBannerDetail(widget.id!);
      } else {
        _errorMessage = "Tidak ada data banner yang disediakan.";
        return;
      }
    } catch (e) {
      _errorMessage = 'Gagal memuat detail banner: $e';
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // --- WIDGET BUILDER ---
  @override
  Widget build(BuildContext context) {
    final Color primaryBlue = const Color(0xFF2158A1);

    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Banner')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: GoogleFonts.instrumentSans(color: Colors.red),
            ),
          ),
        ),
      );
    }

    if (_displayBanner == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Banner')),
        body: Center(
          child: Text(
            "Banner tidak ditemukan.",
            style: GoogleFonts.instrumentSans(),
          ),
        ),
      );
    }

    final data = _displayBanner!;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Header (Tombol Kembali)
          Container(
             padding: const EdgeInsets.fromLTRB(5, 40, 16, 16),
             child: Row(
               children: [
                 IconButton(
                   icon: Icon(Icons.arrow_back_ios_new, color: primaryBlue),
                   onPressed: () => Navigator.pop(context),
                 ),
                 Text("Kembali", style: TextStyle(color: primaryBlue, fontSize: 18))
               ],
             ),
          ),
          
          // Konten Utama (Expanded + SingleChildScrollView + Column)
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Image Url (AspectRatio seperti di article_show)
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Image.network(
                      data.imageUrl, 
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[300],
                          child: const Icon(Icons.broken_image, color: Colors.grey),
                        );
                      },
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 2. Title
                        Text(
                          data.title,
                          style: GoogleFonts.instrumentSans(
                            fontWeight: FontWeight.bold,
                            fontSize: 24,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 12),
                        
                        // 3. Date
                        Row(
                          children: [
                            const Icon(Icons.access_time, size: 14, color: Colors.grey),
                            const SizedBox(width: 6),
                            Text(
                              data.date, 
                              style: GoogleFonts.instrumentSans(fontSize: 12, color: Colors.grey)
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: 16),
                        const Divider(thickness: 1, color: Color(0xFFEEEEEE)),
                        const SizedBox(height: 16),

                        // 4. Description (HTML Widget)
                        HtmlWidget(
                          data.description ?? '<p>Tidak ada deskripsi untuk banner ini.</p>',
                          textStyle: GoogleFonts.instrumentSans(
                            fontSize: 16, 
                            height: 1.6, 
                            color: Colors.black87
                          ),
                          customStylesBuilder: (element) {
                            if (element.localName == 'p') {
                              return {'margin-bottom': '10px'};
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}