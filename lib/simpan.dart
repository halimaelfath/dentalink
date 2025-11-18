/* ------------------------- simpan.dart ------------------------- */

// File: simpan.dart

import 'package:flutter/material.dart';

class SimpanPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: BackButton(color: Colors.black),
        title: Text('Simpan', style: TextStyle(color: Colors.black)),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Library', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: Image.network('https://picsum.photos/100/80?image=1043', fit: BoxFit.cover),
                title: Text('Tips Menjaga Kesehatan Gigi tanpa perlu Periksa'),
                subtitle: Text('Nama Penulis • 17 Agustus 2025'),
                trailing: Icon(Icons.play_arrow),
              ),
            ),
            SizedBox(height: 12),
            Text('Video', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: Image.network('https://picsum.photos/120/80?image=1027', fit: BoxFit.cover),
                title: Text('Laothto - Is It Really You?'),
                trailing: Icon(Icons.more_vert),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

