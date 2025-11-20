import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'education_models.dart';

class VideoTampilPage extends StatefulWidget {
  final VideoModel video;

  const VideoTampilPage({super.key, required this.video});

  @override
  State<VideoTampilPage> createState() => _VideoTampilPageState();
}

class _VideoTampilPageState extends State<VideoTampilPage> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      initialVideoId: widget.video.youtubeId, // Ambil ID dari model
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        iconTheme: IconThemeData(color: Colors.black),
        title: Text(widget.video.title, style: TextStyle(color: Colors.black, fontSize: 16)),
      ),
      body: Column(
        children: [
          // VIDEO PLAYER
          YoutubePlayer(
            controller: _controller,
            showVideoProgressIndicator: true,
            progressIndicatorColor: Colors.blue,
          ),
          
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.video.title,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                Text("Selamat menonton video edukasi ini."),
              ],
            ),
          )
        ],
      ),
    );
  }
}