import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart'; // Import ini
import 'education_models.dart';

class DetailArtikelScreen extends StatelessWidget {
  final ArticleModel article; // Terima object model

  const DetailArtikelScreen({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // ... (HEADER BACK BUTTON SAMA SEPERTI SEBELUMNYA) ...
          Container(
             padding: const EdgeInsets.fromLTRB(16, 40, 16, 16), // Adjust padding for Safearea
             child: Row(
               children: [
                 IconButton(
                   icon: Icon(Icons.arrow_back_ios_new, color: Color(0xFF2158A1)),
                   onPressed: () => Navigator.pop(context),
                 ),
                 Text("Kembali", style: TextStyle(color: Color(0xFF2158A1), fontSize: 18))
               ],
             ),
          ),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // IMAGE
                  Container(
                    width: double.infinity,
                    height: 200,
                    child: Image.network(
                      article.imageUrl, 
                      fit: BoxFit.cover,
                      errorBuilder: (c,o,s) => Container(color: Colors.grey),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          article.title,
                          style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700),
                        ),
                        SizedBox(height: 8),
                        Text("Penulis: ${article.author} • ${article.date}", style: TextStyle(color: Colors.grey)),
                        SizedBox(height: 16),
                        Divider(),
                        SizedBox(height: 16),

                        // RENDER HTML DISINI
                        HtmlWidget(
                          article.content, // Konten HTML dari database
                          textStyle: GoogleFonts.instrumentSans(fontSize: 16, height: 1.6),
                        ),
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