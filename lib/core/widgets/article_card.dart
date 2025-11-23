import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/article_model.dart';
import '../services/article_api_service.dart';
import '../services/saved_content_api_service.dart';
import '../../features/patient/article/presentation/pages/article_show.dart';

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

  // FUNGSI TOGGLE
  void _handleToggleSave() async {
    setState(() {
      isSaved = !isSaved; 
    });

    try {
      // Panggil API Toggle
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
          isSaved = !isSaved; // Rollback
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gagal: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // GESTURE DETECTOR LUAR (NAVIGASI)
    return GestureDetector(
      onTap: () async {
        // Logika buka detail artikel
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
                    spacing: 8, runSpacing: 8,
                    children: widget.data.tags.map((t) {
                      return Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Color(0xFFBAE6FD),
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(color: Color(0xFF1E3A8A)),
                        ),
                        child: Text(t, style: TextStyle(fontSize: 12, color: Colors.black)),
                      );
                    }).toList(),
                  ),
                  SizedBox(height: 14),
                  
                  // Judul
                  Text(widget.data.title, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
                  SizedBox(height: 14),
                  
                  // Footer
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
                          
                          // GESTURE DETECTOR DALAM (KHUSUS ICON SIMPAN)
                          GestureDetector(
                            onTap: _handleToggleSave, 
                            child: Icon(
                              isSaved ? Icons.bookmark : Icons.bookmark_border,
                              color: Color(0xFF2158A1),
                              size: 24,
                            ),
                          )
                          // ---------------------------------------------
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