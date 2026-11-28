import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import 'package:dentalink/core/models/video_model.dart';
import 'package:dentalink/core/services/video_service.dart';
import 'package:dentalink/core/services/saved_content_api_service.dart';
import 'package:share_plus/share_plus.dart';

class VideoTampilPage extends StatefulWidget {
  final VideoModel? video;
  final int? id;

  const VideoTampilPage({
    super.key, 
    this.video,
    this.id,
  });

  @override
  State<VideoTampilPage> createState() => _VideoTampilPageState();
}

class _VideoTampilPageState extends State<VideoTampilPage> {
  late YoutubePlayerController controller;
  VideoModel? _displayVideo;
  bool _isLoading = true;
  bool isSaved = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    // Jika data dikirim lengkap (Navigasi normal)
    if (widget.video != null) {
      _initPlayer(widget.video!);
    } 
    // Jika cuma ID (Deep Link)
    else if (widget.id != null) {
      try {
        // Cari video dari list penuh (bisa diganti fetchById jika ada)
        final allVideos = await VideoApiService().fetchVideos();
        final data = allVideos.firstWhere((element) => element.id == widget.id);   
        _initPlayer(data);
      } catch (e) {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  void _initPlayer(VideoModel data) {
    if (!mounted) return;
    setState(() {
      _displayVideo = data;
      isSaved = data.isSaved;
      _isLoading = false;
    });

    controller = YoutubePlayerController.fromVideoId(
      videoId: data.youtubeId,
      autoPlay: false,
      params: const YoutubePlayerParams(
        origin: 'https://www.youtube-nocookie.com',
        showFullscreenButton: true, 
        showControls: true, 
        playsInline: true,
        strictRelatedVideos: true,
        interfaceLanguage: 'id',
      ),
    );

    // Mendengarkan perubahan status Fullscreen dari Iframe
    controller.setFullScreenListener((isFullScreen) {
      if (isFullScreen) {
        // Jika masuk Fullscreen -> Izinkan Landscape
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
      } else {
        // Jika keluar Fullscreen -> Paksa Potrait
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.portraitUp,
        ]);
      }
    });
  }

  @override
  void dispose() {
    // Kembalikan ke Portrait saat keluar dari halaman ini
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    // Cek controller sebelum close agar tidak error jika init gagal
    if (_displayVideo != null) {
      controller.close();
    }
    super.dispose();
  }

  void _handleToggleSave() async {
    if (_displayVideo == null) return;
    setState(() => isSaved = !isSaved);

    try {
      bool finalStatus = await SavedContentApiService().toggleContent(_displayVideo!.id, 'video');
      if (mounted) {
        setState(() => isSaved = finalStatus);
        String message = finalStatus ? "Video disimpan" : "Video dihapus";
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), duration: Duration(seconds: 1)));
      }
    } catch (e) {
      if (mounted) setState(() => isSaved = !isSaved);
    }
  }

  Widget _buildIconBox({required IconData icon, required VoidCallback onTap, required Color color}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.15), spreadRadius: 1, blurRadius: 6, offset: Offset(0, 3))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(padding: const EdgeInsets.all(10.0), child: Icon(icon, color: color, size: 22)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return Scaffold(backgroundColor: Colors.white, body: Center(child: CircularProgressIndicator()));
    if (_displayVideo == null) return Scaffold(body: Center(child: Text("Video tidak ditemukan")));

    final data = _displayVideo!;
    final Color primaryBlue = Color(0xFF2158A1);

    return YoutubePlayerScaffold(
      controller: controller,
      aspectRatio: 16 / 9,
      builder: (context, player) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            iconTheme: const IconThemeData(color: Colors.black),
            title: Text(data.title, style: const TextStyle(color: Colors.black, fontSize: 16), overflow: TextOverflow.ellipsis),
          ),
          body: Column(
            children: [
              player,
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(data.title, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
                      SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Video Edukasi", style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w500)),
                                Text("Dentalink Official", style: TextStyle(color: Colors.grey, fontSize: 13)),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              _buildIconBox(
                                icon: Icons.share_outlined,
                                color: primaryBlue,
                                onTap: () {
                                  final int videoId = data.id;
                                  // Format: https://[NAMA-SITUS].netlify.app/?type=video&id=[ID]
                                  final String webLink = "https://glistening-syrniki-2bd12d.netlify.app/?type=video&id=$videoId";
                                  SharePlus.instance.share(
                                    ShareParams(
                                      text: "Tonton video: ${data.title}\n\nKlik link ini: $webLink",
                                      subject: "Video Dentalink",
                                    ),
                                  );
                                },
                              ),
                              SizedBox(width: 12),
                              _buildIconBox(
                                icon: isSaved ? Icons.bookmark : Icons.bookmark_border,
                                color: primaryBlue,
                                onTap: _handleToggleSave,
                              ),
                            ],
                          )
                        ],
                      ),
                      SizedBox(height: 16),
                      Divider(),
                      SizedBox(height: 16),
                      Text(
                        "Selamat menonton video edukasi ini.....",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[800],
                          height: 1.5,
                        ),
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