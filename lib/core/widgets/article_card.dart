import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/article_model.dart';
import '../services/saved_content_api_service.dart';
import '../../features/patient/article/presentation/pages/article_show.dart';

class ArticleCard extends StatefulWidget {
  final ArticleModel data;
  final bool showSaveButton;
  const ArticleCard({
    super.key,
    required this.data,
    this.showSaveButton = true,
  });

  @override
  State<ArticleCard> createState() => _ArticleCardState();
}

class _ArticleCardState extends State<ArticleCard> {
  late bool isSaved;

  @override
  void initState() {
    super.initState();
    isSaved = widget.data.isSaved;
  }

  @override
  void didUpdateWidget(covariant ArticleCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Cek apakah data yang baru masuk berbeda dengan data lama
    if (widget.data.isSaved != oldWidget.data.isSaved ||
        widget.data.id != oldWidget.data.id) {
      setState(() {
        // Update status lokal mengikuti data baru dari parent (Search result)
        isSaved = widget.data.isSaved;
      });
    }
  }

  // --- FUNGSI WARNA TAG ---
  Map<String, Color> _getStyleForTag(String tag) {
    // Default Style (Lainnya / Ungu)
    Color bgColor = const Color(0xFFE9D5FF);
    Color borderColor = const Color(0xFF6B21A8);
    Color textColor = const Color(0xFF6B21A8);

    switch (tag.toLowerCase()) {
      case 'kesehatan gigi':
        bgColor = const Color(0xFFBBF7D0);
        borderColor = const Color(0xFF166534);
        textColor = const Color(0xFF166534);
        break;
      case 'saran dokter':
        bgColor = const Color(0xFFBFDBFE);
        borderColor = const Color(0xFF1E40AF);
        textColor = const Color(0xFF1E40AF);
        break;
      case 'tips dan trik':
        bgColor = const Color(0xFFFEF08A);
        borderColor = const Color(0xFF854D0E);
        textColor = const Color(0xFF854D0E);
        break;
      case 'penyakit':
        bgColor = const Color(0xFFFECACA);
        borderColor = const Color(0xFF991B1B);
        textColor = const Color(0xFF991B1B);
        break;
      case 'lainnya':
      default:
        break;
    }

    return {'bg': bgColor, 'border': borderColor, 'text': textColor};
  }

  // FUNGSI TOGGLE
  void _handleToggleSave() async {
    setState(() {
      isSaved = !isSaved;
    });

    try {
      // Panggil API Toggle
      bool finalStatus = await SavedContentApiService().toggleContent(
        widget.data.id,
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
      if (mounted) {
        setState(() {
          isSaved = !isSaved; // Rollback
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Gagal: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // GESTURE DETECTOR LUAR (NAVIGASI)
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailArtikelScreen(
              article: widget.data,
              showActionButtons: widget.showSaveButton,
            ),
          ),
        );
      },
      child: Card(
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        elevation: 2,
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // --- GAMBAR ---
            Padding(
              padding: EdgeInsets.fromLTRB(14, 20, 14, 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.network(
                    widget.data.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (c, o, s) => Container(color: Colors.grey),
                  ),
                ),
              ),
            ),

            // --- KONTEN ---
            Padding(
              padding: EdgeInsets.fromLTRB(14, 14, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tags
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: widget.data.tags.map((t) {
                      // Ambil style berdasarkan nama tag
                      final styles = _getStyleForTag(t);

                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: styles['bg'], // Warna Background Dinamis
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(
                            color: styles['border']!,
                          ), // Warna Border Dinamis
                        ),
                        child: Text(
                          t,
                          style: TextStyle(
                            fontSize: 12,
                            color: styles['text'], // Warna Teks Dinamis
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  SizedBox(height: 14),

                  // Judul
                  Text(
                    widget.data.title,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 14),

                  // Footer
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleAvatar(
                              radius: 15,
                              backgroundColor: Colors.grey[200],
                              // Cek apakah ada URL gambar
                              backgroundImage: widget.data.authorImageUrl.isNotEmpty
                                  ? NetworkImage(widget.data.authorImageUrl)
                                  : null,
                              // Jika tidak ada gambar, tampilkan inisial / icon user
                              child: widget.data.authorImageUrl.isEmpty
                                  ? Icon(Icons.person, size: 16, color: Colors.grey)
                                  : null,
                            ),
                            SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                widget.data.author,
                                style: TextStyle(fontSize: 13),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.data.date,
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                          SizedBox(width: 12),

                          // GESTURE DETECTOR DALAM (KHUSUS ICON SIMPAN)
                          if (widget.showSaveButton) ...[
                            SizedBox(width: 12),
                            GestureDetector(
                              onTap: _handleToggleSave,
                              child: Icon(
                                isSaved
                                    ? Icons.bookmark
                                    : Icons.bookmark_border,
                                color: Color(0xFF2158A1),
                                size: 24,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
