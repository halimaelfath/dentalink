
/* ------------------------- video_tampil.dart ------------------------- */

// File: video_tampil.dart

import 'package:flutter/material.dart';

class VideoTampilPage extends StatelessWidget {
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
                image: DecorationImage(image: NetworkImage('https://picsum.photos/800/400?image=1027'), fit: BoxFit.cover),
              ),
              child: Center(child: Icon(Icons.play_circle_outline, size: 72, color: Colors.white70)),
            ),
            SizedBox(height: 12),
            Align(alignment: Alignment.centerLeft, child: Text('Tips Cara Menggosok Gigi yang Benar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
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
                    title: Text('Simak cara sikat gigi yang benar!'),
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

// End of file
