import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/video_model.dart';
import '../services/saved_content_api_service.dart'; 
import '../../features/patient/video/presentation/pages/video_show.dart';

class VideoCard extends StatefulWidget {
  final VideoModel data;
  const VideoCard({Key? key, required this.data}) : super(key: key);

  @override
  State<VideoCard> createState() => _VideoCardState();
}

class _VideoCardState extends State<VideoCard> {
  late bool isSaved;

  @override
  void initState() {
    super.initState();
    // Inisialisasi status berdasarkan data dari API
    isSaved = widget.data.isSaved; 
  }

  @override
  void didUpdateWidget(covariant VideoCard oldWidget) {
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

  // --- FUNGSI TOGGLE ---
  void _handleToggleSave() async {
    // Optimistic Update (Ubah UI duluan)
    setState(() {
      isSaved = !isSaved; 
    });

    try {
      // Panggil API Toggle
      // PERHATIKAN: Parameter kedua adalah 'video'
      bool finalStatus = await SavedContentApiService().toggleContent(widget.data.id, 'video');
      
      // Sinkronisasi UI dengan respon Server
      if (mounted) {
        setState(() {
          isSaved = finalStatus; 
        });
        
        String message = finalStatus ? "Video disimpan ke koleksi" : "Video dihapus dari koleksi";
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(message),
          duration: Duration(seconds: 1),
        ));
      }
    } catch (e) {
      // 4. Rollback jika error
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
    // GESTURE DETECTOR LUAR (NAVIGASI KE NONTON)
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => VideoTampilPage(video: widget.data),
          ),
        );
      },
      child: Card(
        elevation: 2,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- THUMBNAIL VIDEO ---
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
                  child: SizedBox(
                    height: 200,
                    width: double.infinity,
                    child: Image.network(
                      widget.data.thumbnailUrl,
                      width: double.infinity,
                      height:200,
                      fit: BoxFit.cover,
                      errorBuilder: (c, o, s) => Container(color: Colors.black),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 8, right: 8,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.75),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(Icons.play_arrow, color: Colors.white, size: 16),
                  ),
                ),
              ],
            ),
            
            // --- BAGIAN JUDUL & ICON ---
            Padding(
              padding: EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start, 
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Judul
                  Expanded(
                    child: Text(
                      widget.data.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                  
                  SizedBox(width: 8), 
                  
                  // GESTURE DETECTOR DALAM (ICON SIMPAN)
                  GestureDetector(
                    onTap: _handleToggleSave, // Panggil fungsi toggle
                    child: Icon(
                      isSaved ? Icons.bookmark : Icons.bookmark_border,
                      color: Color(0xFF2158A1),
                      size: 24,
                    ),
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