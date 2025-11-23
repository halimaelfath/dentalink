import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:dentalink/core/models/video_model.dart';
import 'package:dentalink/core/services/saved_content_api_service.dart';

class VideoTampilPage extends StatefulWidget {
  final VideoModel video;

  const VideoTampilPage({super.key, required this.video});

  @override
  State<VideoTampilPage> createState() => _VideoTampilPageState();
}

class _VideoTampilPageState extends State<VideoTampilPage> {
  late YoutubePlayerController _controller;
  
  // State untuk status disimpan
  late bool isSaved;

  @override
  void initState() {
    super.initState();
    
    // 1. Ambil status awal dari data yang dikirim dari list
    isSaved = widget.video.isSaved;

    _controller = YoutubePlayerController(
      initialVideoId: widget.video.youtubeId,
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
        enableCaption: false,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // --- FUNGSI TOGGLE SIMPAN ---
  void _handleToggleSave() async {
    setState(() {
      isSaved = !isSaved; 
    });

    try {
      // Panggil API Toggle dengan tipe 'video'
      bool finalStatus = await SavedContentApiService().toggleContent(widget.video.id, 'video');
      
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
      if (mounted) {
        setState(() {
          isSaved = !isSaved; 
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gagal: $e")));
      }
    }
  }

  // --- WIDGET TOMBOL KOTAK ---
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

    return YoutubePlayerBuilder(
      player: YoutubePlayer(
        controller: _controller,
        showVideoProgressIndicator: true,
        progressIndicatorColor: Colors.blue,
      ),
      builder: (context, player) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            iconTheme: const IconThemeData(color: Colors.black),
            centerTitle: false,
            title: Text(
              widget.video.title,
              style: const TextStyle(color: Colors.black, fontSize: 16),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. VIDEO PLAYER
              player,

              // 2. KONTEN BAWAH
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // JUDUL
                      Text(
                        widget.video.title,
                        textAlign: TextAlign.left,
                        style: GoogleFonts.poppins(
                          fontSize: 20, 
                          fontWeight: FontWeight.bold
                        ),
                      ),
                      
                      SizedBox(height: 16),

                      // --- BARIS INFORMASI & TOMBOL ---
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Kiri: Label Tipe Konten (Pengganti Author karena video ga punya author)
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Video Edukasi", 
                                  style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w500)),
                                SizedBox(height: 4),
                                Text("Dentalink Official", style: TextStyle(color: Colors.grey, fontSize: 13)),
                              ],
                            ),
                          ),

                          SizedBox(width: 8),

                          // Kanan: Tombol Share & Saved
                          Row(
                            children: [
                              // SHARE BUTTON
                              _buildIconBox(
                                icon: Icons.share_outlined,
                                color: primaryBlue,
                                onTap: () {
                                  // Logic Share Sederhana (Teks dulu)
                                  // Nanti bisa diganti Deep Link kalau sudah siap
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text("Fitur Share Video segera hadir!"))
                                  );
                                },
                              ),

                              SizedBox(width: 12),

                              // SAVED BUTTON
                              _buildIconBox(
                                icon: isSaved ? Icons.bookmark : Icons.bookmark_border,
                                color: primaryBlue,
                                onTap: _handleToggleSave,
                              ),
                            ],
                          )
                        ],
                      ),
                      // --------------------------------

                      SizedBox(height: 16),
                      Divider(),
                      SizedBox(height: 16),

                      Text(
                        "Selamat menonton video edukasi ini. Semoga bermanfaat untuk menjaga kesehatan gigi dan mulut Anda.",
                        style: TextStyle(fontSize: 14, color: Colors.grey[800], height: 1.5),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              )
            ],
          ),
        );
      },
    );
  }
}