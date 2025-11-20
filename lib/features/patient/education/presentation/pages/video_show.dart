import 'package:flutter/material.dart';

class VideoTampilPage extends StatelessWidget {
  final String title;
  final String thumbnailUrl;
  
  // Tambahkan constructor
  const VideoTampilPage({
    super.key,
    required this.title,
    required this.thumbnailUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(''),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: BackButton(color: Colors.black),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                // Gunakan thumbnailUrl yang dikirim dari halaman sebelumnya
                image: DecorationImage(
                  image: thumbnailUrl.startsWith('http') 
                      ? NetworkImage(thumbnailUrl) 
                      : AssetImage(thumbnailUrl) as ImageProvider,
                  fit: BoxFit.cover
                ),
              ),
              child: Center(child: Icon(Icons.play_circle_outline, size: 72, color: Colors.white70)),
            ),
            SizedBox(height: 12),
            // Gunakan title yang dikirim
            Align(alignment: Alignment.centerLeft, child: Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
            SizedBox(height: 8),
            Wrap(spacing: 8, children: [
              Chip(label: Text('Kesehatan Gigi')),
              Chip(label: Text('Tips dan Trik')),
            ]),
            SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: 3,
                itemBuilder: (ctx, i) => Card(
                  child: ListTile(
                    leading: Container(width: 80, height: 56, color: Colors.grey.shade200),
                    title: Text('Video Rekomendasi Lainnya $i'),
                    subtitle: Text('Nama Channel • 17 Agustus 2025'),
                    trailing: Icon(Icons.play_arrow),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}