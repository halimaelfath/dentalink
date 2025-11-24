import 'package:flutter/material.dart';
import '../../../education/presentation/pages/education_layout.dart';
import 'package:dentalink/core/widgets/video_card.dart';
import 'package:dentalink/core/widgets/section_header.dart';
import 'package:dentalink/core/models/video_model.dart';
import 'package:dentalink/core/services/video_api_service.dart';

class VideoPage extends StatefulWidget {
  @override
  State<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage> {
  late Future<List<VideoModel>> _videosFuture;

  @override
  void initState() {
    super.initState();
    _videosFuture = VideoApiService().fetchVideos();
  }

  @override
  Widget build(BuildContext context) {
    return EdukasiLayout(
      selectedIndex: 2, // Tab 'Video' aktif
      body: FutureBuilder<List<VideoModel>>(
        future: _videosFuture,
        builder: (context, snapshot) {
          // 1. Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } 
          // 2. Error
          else if (snapshot.hasError) {
             return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.videocam_off, size: 48, color: Colors.grey),
                  SizedBox(height: 16),
                  Text("Gagal memuat video."),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _videosFuture = VideoApiService().fetchVideos();
                      });
                    },
                    child: Text("Refresh"),
                  )
                ],
              ),
            );
          } 
          // 3. Kosong
          else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text("Belum ada video edukasi."));
          }

          // 4. Sukses
          final videos = snapshot.data!;

          return ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            itemCount: videos.length + 2,
            itemBuilder: (context, index) {
              // Header
              if (index == 0) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      title: 'Semua Video',
                      subtitle: 'Tonton video edukasi kesehatan gigi',
                    ),
                    SizedBox(height: 16),
                  ],
                );
              }

              // Spacer Bawah
              if (index == videos.length + 1) {
                return SizedBox(height: 60);
              }

              // Data Video
              final video = videos[index - 1];

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: VideoCard(data: video),
              );
            },
          );
        },
      ),
    );
  }
}