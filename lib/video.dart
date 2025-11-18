import 'package:flutter/material.dart';
import 'edukasi_general.dart';

class VideoPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: BackButton(color: Colors.black),
        title: Text('Video Edukasi', style: TextStyle(color: Colors.black)),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            VideoCard(
              title: 'Laothto - Is It Really You?',
              thumbnailUrl: 'https://picsum.photos/600/300?image=1027',
            ),
            SizedBox(height: 12),
            VideoCard(
              title: 'Laothto - Is It Really You?',
              thumbnailUrl: 'https://picsum.photos/600/302?image=1028',
            ),
          ],
        ),
      ),
    );
  }
}

