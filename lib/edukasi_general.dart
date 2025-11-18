import 'package:flutter/material.dart';

class EdukasiGeneralPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _TopHeader(),
            _FilterChips(),
            Expanded(
              child: ListView(
                padding: EdgeInsets.all(16),
                children: [
                  ArticleCard(
                    title: 'Tips Menjaga Kesehatan Gigi tanpa perlu Periksa',
                    imageUrl: 'https://picsum.photos/600/400?image=1043',
                    tags: ['Kesehatan Gigi', 'Tips dan Trik'],
                    author: 'Nama Penulis',
                    date: '17 Agustus 2025',
                  ),
                  SizedBox(height: 16),
                  VideoCard(
                    title: 'Laothto - Is It Really You?',
                    thumbnailUrl: 'https://picsum.photos/600/300?image=1027',
                  ),
                  SizedBox(height: 16),
                  ArticleCard(
                    title: 'Tips Menjaga Kesehatan Gigi tanpa perlu Periksa',
                    imageUrl: 'https://picsum.photos/600/400?image=1050',
                    tags: ['Kesehatan Gigi'],
                    author: 'Nama Penulis',
                    date: '17 Agustus 2025',
                  ),
                ],
              ),
            )
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/simpan'),
        child: Icon(Icons.bookmark),
      ),
    );
  }
}

class _TopHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF4FB0F7), Color(0xFF2B8FE6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(18),
          bottomRight: Radius.circular(18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Edukasi', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
              CircleAvatar(
                radius: 18,
                backgroundImage: NetworkImage('https://picsum.photos/100'),
              )
            ],
          ),
          SizedBox(height: 12),
          _SearchBar(),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search',
                filled: true,
                fillColor: Colors.white,
                prefixIcon: Icon(Icons.search),
                contentPadding: EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          SizedBox(width: 8),
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
            child: Icon(Icons.tune, color: Colors.white),
          )
        ],
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final chips = ['Semua', 'Artikel', 'Video', 'Dianjurkan'];
    return Container(
      height: 56,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: chips.length,
        separatorBuilder: (_, __) => SizedBox(width: 8),
        itemBuilder: (ctx, i) => Chip(
          label: Text(chips[i]),
          backgroundColor: i == 0 ? Colors.blue.shade50 : Colors.white,
        ),
      ),
    );
  }
}

class ArticleCard extends StatelessWidget {
  final String title;
  final String imageUrl;
  final List<String> tags;
  final String author;
  final String date;

  const ArticleCard({required this.title, required this.imageUrl, this.tags = const [], this.author = '', this.date = ''});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            child: Image.network(imageUrl, height: 160, width: double.infinity, fit: BoxFit.cover),
          ),
          Padding(
            padding: EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  children: tags.map((t) => Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(20)),
                    child: Text(t, style: TextStyle(fontSize: 12)),
                  )).toList(),
                ),
                SizedBox(height: 8),
                Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(children: [CircleAvatar(radius: 10, backgroundColor: Colors.grey.shade300), SizedBox(width: 8), Text(author)]),
                    Text(date, style: TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}

class VideoCard extends StatelessWidget {
  final String title;
  final String thumbnailUrl;
  const VideoCard({required this.title, required this.thumbnailUrl});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/video_tampil'),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 2,
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              child: Stack(
                children: [
                  Image.network(thumbnailUrl, height: 150, width: double.infinity, fit: BoxFit.cover),
                  Positioned.fill(child: Align(alignment: Alignment.center, child: Icon(Icons.play_circle_fill, size: 56, color: Colors.white70))),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(12),
              child: Text(title, style: TextStyle(fontWeight: FontWeight.w600)),
            )
          ],
        ),
      ),
    );
  }
}

