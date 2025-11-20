import 'package:flutter/material.dart';
import 'education_layout.dart';
import 'education_widgets.dart';
import 'education_models.dart';

class VideoPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return EdukasiLayout(
      selectedIndex: 2, // Tab Video aktif
      body: ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        itemCount: semuaVideo.length + 2,
        itemBuilder: (context, index) {
          // Header
          if (index == 0) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: 'Video',
                  subtitle: 'Kumpulan video edukasi gigi & kesehatan',
                ),
                SizedBox(height: 16),
              ],
            );
          }

          // Spacer bawah
          if (index == semuaVideo.length + 1) {
            return SizedBox(height: 60);
          }

          // Render Video
          final video = semuaVideo[index - 1];
          
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: VideoCard(data: video), // Otomatis bisa diklik!
          );
        },
      ),
    );
  }
}