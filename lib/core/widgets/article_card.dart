import 'package:dentalink/core/services/article_api_service.dart';
import 'package:dentalink/features/patient/article/presentation/pages/article_show.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/article_model.dart';
import '../services/saved_content_api_service.dart';

class ArticleCard extends StatefulWidget {
  final ArticleModel data;
  const ArticleCard({Key? key, required this.data}) : super(key: key);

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

  // --- LOGIKA WARNA TAG ---
  Map<String, Color> _getStyleForTag(String tag) {
    // Default Style (Lainnya / Ungu)
    Color bgColor = Color(0xFFE9D5FF);
    Color borderColor = Color(0xFF6B21A8);
    Color textColor = Color(0xFF6B21A8);

    switch (tag.toLowerCase()) {
      case 'kesehatan gigi':
        bgColor = Color(0xFFBBF7D0);
        borderColor = Color(0xFF166534);
        textColor = Color(0xFF166534);
        break;
      case 'saran dokter':
        bgColor = Color(0xFFBFDBFE);
        borderColor = Color(0xFF1E40AF);
        textColor = Color(0xFF1E40AF);
        break;
      case 'tips dan trik':
        bgColor = Color(0xFFFEF08A);
        borderColor = Color(0xFF854D0E);
        textColor = Color(0xFF854D0E);
        break;
      case 'penyakit':
        bgColor = Color(0xFFFECACA);
        borderColor = Color(0xFF991B1B);
        textColor = Color(0xFF991B1B);
        break;
      case 'lainnya':
      default:
        break;
    }

    return {
      'bg': bgColor,
      'border': borderColor,
      'text': textColor,
    };
  }

  // --- LOGIKA TOGGLE SAVE ---
  void _handleToggleSave() async {
    setState(() {
      isSaved = !isSaved; 
    });

    try {
      bool finalStatus = await SavedContentApiService().toggleContent(widget.data.id, 'article');
      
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

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (c) => Center(child: CircularProgressIndicator()),
        );

        try {
          ArticleModel detail = await ArticleApiService().fetchArticleDetail(widget.data.id);
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailArtikelScreen(article: detail),
            ),
          );
        } catch (e) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gagal: $e")));
        }
      },
      child: Card(
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        elevation: 2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- GAMBAR ---
            Padding(
              padding: EdgeInsets.fromLTRB(14, 20, 14, 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Image.network(
                    widget.data.imageUrl,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (c, o, s) => Container(color: Colors.grey.shade200),
                  ),
                ),
              ),
            ),

            // --- KONTEN TEXT ---
            Padding(
              padding: EdgeInsets.fromLTRB(14, 14, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- TAGS ---
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: widget.data.tags.map((t) {
                      // Ambil warna sesuai tag
                      final styles = _getStyleForTag(t);

                      return Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: styles['bg'],
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(color: styles['border']!),
                        ),
                        child: Text(
                          t, 
                          style: GoogleFonts.instrumentSans( // Font Instrument Sans
                            fontSize: 12, 
                            fontWeight: FontWeight.w500, // Medium weight
                            color: styles['text'],
                          )
                        ),
                      );
                    }).toList(),
                  ),
                  
                  SizedBox(height: 14),
                  
                  // JUDUL
                  Text(
                    widget.data.title, 
                    style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)
                  ),
                  SizedBox(height: 14),
                  
                  // FOOTER
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(children: [
                        CircleAvatar(radius: 10, backgroundColor: Colors.grey.shade300),
                        SizedBox(width: 8),
                        Text(widget.data.author, style: TextStyle(fontSize: 13))
                      ]),

                      Row(
                        children: [
                          Text(widget.data.date, style: TextStyle(color: Colors.grey, fontSize: 12)),
                          SizedBox(width: 12), 
                          
                          GestureDetector(
                            onTap: _handleToggleSave, 
                            child: Icon(
                              isSaved ? Icons.bookmark : Icons.bookmark_border,
                              color: Color(0xFF2158A1),
                              size: 24,
                            ),
                          )
                        ],
                      ),
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}