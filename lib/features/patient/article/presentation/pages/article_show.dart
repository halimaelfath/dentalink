import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:dentalink/core/models/article_model.dart';
import 'package:dentalink/core/services/saved_content_api_service.dart';

class DetailArtikelScreen extends StatefulWidget {
  final ArticleModel article;

  const DetailArtikelScreen({super.key, required this.article});

  @override
  State<DetailArtikelScreen> createState() => _DetailArtikelScreenState();
}

class _DetailArtikelScreenState extends State<DetailArtikelScreen> {
  late bool isSaved;

  @override
  void initState() {
    super.initState();
    isSaved = widget.article.isSaved;
  }

  void _handleToggleSave() async {
    setState(() {
      isSaved = !isSaved; 
    });

    try {
      bool finalStatus = await SavedContentApiService().toggleContent(widget.article.id, 'article');
      
      if (mounted) {
        setState(() {
          isSaved = finalStatus; 
        });
        
        String message = finalStatus ? "Disimpan ke koleksi" : "Dihapus dari koleksi";
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(message),
          duration: Duration(seconds: 1),
        ));
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isSaved = !isSaved; 
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gagal: $e")));
      }
    }
  }

  // Widget Helper untuk membuat Kotak Icon
  Widget _buildIconBox({
    required IconData icon, 
    required VoidCallback onTap, 
    required Color color
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.15),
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
            padding: const EdgeInsets.all(10.0), // Padding dalam kotak
            child: Icon(icon, color: color, size: 22),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryBlue = Color(0xFF2158A1);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // HEADER KEMBALI
          Container(
             padding: const EdgeInsets.fromLTRB(16, 40, 16, 16),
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

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // IMAGE (AspectRatio 16:9)
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Image.network(
                      widget.article.imageUrl, 
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (c,o,s) => Container(color: Colors.grey),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // JUDUL
                        Text(
                          widget.article.title,
                          style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700),
                        ),
                        SizedBox(height: 16),

                        // --- BARIS PENULIS & ICON TERPISAH ---
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // KIRI: Info Penulis
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("Penulis: ${widget.article.author}", 
                                    style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w500)),
                                  SizedBox(height: 4),
                                  Text(widget.article.date, style: TextStyle(color: Colors.grey, fontSize: 13)),
                                ],
                              ),
                            ),

                            SizedBox(width: 8),

                            // KANAN: Icon Share & Saved (Terpisah)
                            Row(
                              children: [
                                // Save (Kiri)
                                _buildIconBox(
                                  icon: isSaved ? Icons.bookmark : Icons.bookmark_border,
                                  color: primaryBlue,
                                  onTap: _handleToggleSave,
                                ),           
                                SizedBox(width: 12), // Jarak antar kotak
                                // Share (Kanan)
                                _buildIconBox(
                                  icon: Icons.share_outlined,
                                  color: primaryBlue,
                                  onTap: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text("Fitur Share akan segera hadir!"))
                                    );
                                  },
                                ),
                              ],
                            )
                          ],
                        ),
                        // -------------------------------------

                        SizedBox(height: 16),
                        Divider(),
                        SizedBox(height: 16),

                        // KONTEN HTML
                        HtmlWidget(
                          widget.article.content,
                          textStyle: GoogleFonts.instrumentSans(fontSize: 16, height: 1.6, color: Colors.black87),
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