import 'package:flutter/material.dart';
import 'edukasi_general.dart';

class ArtikelPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: BackButton(color: Colors.black),
        title: Text('Artikel', style: TextStyle(color: Colors.black)),
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          ArticleCard(
            title: 'Tips Menjaga Kesehatan Gigi tanpa perlu Periksa',
            imageUrl: 'https://picsum.photos/600/400?image=1043',
            tags: ['Kesehatan Gigi', 'Tips dan Trik'],
            author: 'Nama Penulis',
            date: '17 Agustus 2025',
          ),
          SizedBox(height: 12),
          ArticleCard(
            title: 'Tips Menjaga Kesehatan Gigi tanpa perlu Periksa',
            imageUrl: 'https://picsum.photos/600/400?image=1050',
            tags: ['Kesehatan Gigi'],
            author: 'Nama Penulis',
            date: '17 Agustus 2025',
          ),
        ],
      ),
    );
  }
}

