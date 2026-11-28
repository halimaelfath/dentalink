import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:dentalink/core/models/article_model.dart';
import 'package:dentalink/core/services/article_service.dart';
import 'package:dentalink/core/services/saved_content_api_service.dart';
import 'package:share_plus/share_plus.dart';

class DetailArtikelScreen extends StatefulWidget {
  final ArticleModel? article;
  final int? id;
  final bool showActionButtons;

  const DetailArtikelScreen({
    super.key,
    this.article,
    this.id,
    this.showActionButtons = true,
  });

  @override
  State<DetailArtikelScreen> createState() => _DetailArtikelScreenState();
}

class _DetailArtikelScreenState extends State<DetailArtikelScreen> {
  ArticleModel? _displayArticle;
  bool _isLoading = true;
  late bool isSaved;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    // KASUS 1: Data dikirim dari halaman List (widget.article ada isinya)
    if (widget.article != null) {
      // Set data awal dulu (judul, gambar, dll)
      setState(() {
        _displayArticle = widget.article;
        isSaved = widget.article!.isSaved;
      });

      // CEK Apakah content kosong?
      if (widget.article!.content.isEmpty) {
        // Jika kosong, kita harus fetch detail lagi ke API untuk dapat content-nya
        try {
          final fullData = await ArticleApiService().fetchArticleDetail(
            widget.article!.id,
          );
          if (mounted) {
            setState(() {
              _displayArticle =
                  fullData; // Update dengan data lengkap (ada content)
              _isLoading = false;
            });
          }
        } catch (e) {
          debugPrint("Gagal mengambil detail konten: $e");
          // Jika gagal, biarkan data yang ada, matikan loading
          if (mounted) setState(() => _isLoading = false);
        }
      } else {
        // Jika content entah kenapa sudah ada, langsung stop loading
        setState(() => _isLoading = false);
      }
    }
    // Cuma dikirim ID (misal dari Deep Link / Notifikasi)
    else if (widget.id != null) {
      try {
        final data = await ArticleApiService().fetchArticleDetail(widget.id!);
        if (mounted) {
          setState(() {
            _displayArticle = data;
            isSaved = data.isSaved;
            _isLoading = false;
          });
        }
      } catch (e) {
        debugPrint("Error loading article by ID: $e");
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  void _handleToggleSave() async {
    if (_displayArticle == null) return;

    setState(() {
      isSaved = !isSaved;
    });

    try {
      bool finalStatus = await SavedContentApiService().toggleContent(
        _displayArticle!.id,
        'article',
      );
      if (mounted) {
        setState(() {
          isSaved = finalStatus;
        });
        String message = finalStatus
            ? "Disimpan ke koleksi"
            : "Dihapus dari koleksi";
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), duration: Duration(seconds: 1)),
        );
      }
    } catch (e) {
      if (mounted) setState(() => isSaved = !isSaved);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Gagal: $e")));
      }
    }
  }

  Widget _buildIconBox({
    required IconData icon,
    required VoidCallback onTap,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.15),
            spreadRadius: 1,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Icon(icon, color: color, size: 22),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryBlue = Color(0xFF2158A1);

    // Tampilan Loading saat Deep Link memproses data
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Tampilan Error jika data tidak ditemukan
    if (_displayArticle == null) {
      return Scaffold(
        appBar: AppBar(title: Text("Error"), backgroundColor: Colors.white),
        body: Center(child: Text("Artikel tidak ditemukan")),
      );
    }

    // Data sudah siap
    final data = _displayArticle!;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(5, 40, 16, 16),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(Icons.arrow_back_ios_new, color: primaryBlue),
                  onPressed: () => Navigator.pop(context),
                ),
                Text(
                  "Kembali",
                  style: TextStyle(color: primaryBlue, fontSize: 18),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Image.network(
                      data.imageUrl,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (c, o, s) => Container(color: Colors.grey),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data.title,
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Penulis: ${data.author}",
                                    style: TextStyle(
                                      color: Colors.black87,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    data.date,
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (widget.showActionButtons) ...[
                              SizedBox(width: 8),
                              Row(
                                children: [
                                  _buildIconBox(
                                    icon: isSaved
                                        ? Icons.bookmark
                                        : Icons.bookmark_border,
                                    color: primaryBlue,
                                    onTap: _handleToggleSave,
                                  ),
                                  SizedBox(width: 12),
                                  _buildIconBox(
                                    icon: Icons.share_outlined,
                                    color: primaryBlue,
                                    onTap: () {
                                      final int articleId = data.id;
                                      // Format: https://[NAMA-SITUS].netlify.app/?type=article&id=[ID]
                                      final String webLink =
                                          "https://glistening-syrniki-2bd12d.netlify.app/?type=article&id=$articleId";

                                      SharePlus.instance.share(
                                        ShareParams(
                                          text:
                                              "Baca artikel: ${data.title}\n\nKlik link ini: $webLink",
                                          subject: "Artikel Dentalink",
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                        SizedBox(height: 16),
                        Divider(),
                        SizedBox(height: 16),
                        HtmlWidget(
                          data.content,
                          textStyle: GoogleFonts.instrumentSans(
                            fontSize: 16,
                            height: 1.6,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 30),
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
