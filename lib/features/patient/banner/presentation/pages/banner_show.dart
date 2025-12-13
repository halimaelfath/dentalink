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
      setState(() {
        _isLoading = false;
      });
    }
  }

  // --- WIDGET BUILDER ---
  @override
  Widget build(BuildContext context) {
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
      body: CustomScrollView(
        slivers: [
          // 1. AppBar dengan gambar
          SliverAppBar(
            expandedHeight: 250.0,
            floating: false,
            pinned: true,
            backgroundColor: Colors.blue,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                data.title,
                style: GoogleFonts.instrumentSans(
                  fontWeight: FontWeight.bold,
                  fontSize: 16.0,
                  color: Colors.white,
                  shadows: const [
                    Shadow(offset: Offset(1, 1), blurRadius: 3.0, color: Colors.black54)
                  ]
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              background: Image.network(
                data.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (c, o, s) => Container(
                  color: Colors.grey[300],
                  child: const Center(
                    child: Icon(Icons.image_not_supported, size: 50, color: Colors.grey)
                  ),
                ),
              ),
            ),
          ),
          
          // 2. Konten Deskripsi
          SliverList(
            delegate: SliverChildListDelegate(
              [
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Judul Besar di Body
                      Text(
                        data.title,
                        style: GoogleFonts.instrumentSans(
                          fontWeight: FontWeight.bold,
                          fontSize: 24,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      // Tanggal
                      Row(
                        children: [
                          const Icon(Icons.access_time, size: 14, color: Colors.grey),
                          const SizedBox(width: 6),
                          Text(
                            data.createdAt != null 
                                ? 'Dibuat pada: ${data.createdAt!.day}/${data.createdAt!.month}/${data.createdAt!.year}'
                                : 'Tanggal tidak tersedia',
                            style: GoogleFonts.instrumentSans(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(thickness: 1, color: Color(0xFFEEEEEE)),
                      const SizedBox(height: 16),

                      // Deskripsi menggunakan HtmlWidget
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
        ],
      ),
    );
  }
}