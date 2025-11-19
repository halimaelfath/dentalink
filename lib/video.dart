import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'edukasi_general.dart';
import 'artikel.dart';
import 'simpan.dart';

class VideoPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _TopHeaderVideo(),
            SizedBox(height: 12),
            _FilterChipsVideo(),
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                children: [
                  _SectionHeader(
                    title: 'Video',
                    subtitle: 'Kumpulan video edukasi gigi & kesehatan',
                  ),
                  SizedBox(height: 16),

                  VideoCard(
                    title: 'Cara Menyikat Gigi dengan Benar',
                    thumbnail: 'https://picsum.photos/800/480?image=1033',
                    duration: '5:18',
                    author: 'Dokter Andi',
                    date: '17 Agustus 2025',
                  ),

                  SizedBox(height: 14),

                  VideoCard(
                    title: 'Penyebab Gigi Berlubang & Pencegahan',
                    thumbnail: 'https://picsum.photos/800/480?image=1041',
                    duration: '7:42',
                    author: 'Dr. Rina',
                    date: '10 Juni 2025',
                  ),

                  SizedBox(height: 70),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ================================
   HEADER VIDEO — JUDUL TETAP "Edukasi"
================================ */
class _TopHeaderVideo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 62, 16, 18),
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/gradient_design.png'),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
            Colors.black.withOpacity(0.18),
            BlendMode.darken,
          ),
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(25),
          bottomRight: Radius.circular(25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Edukasi',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white24,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: Icon(Icons.filter_list_rounded, color: Colors.white),
                  onPressed: () {},
                ),
              ),
            ],
          ),

          SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: Container(
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search video',
                      prefixIcon: Icon(Icons.search),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/* ================================
   FILTER CHIPS — Selected: VIDEO
================================ */
class _FilterChipsVideo extends StatefulWidget {
  @override
  _FilterChipsVideoState createState() => _FilterChipsVideoState();
}

class _FilterChipsVideoState extends State<_FilterChipsVideo> {
  final List<String> chips = ['Semua', 'Artikel', 'Video', 'Disimpan'];
  int selectedIndex = 2; // VIDEO TERPILIH

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Center(
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 20,
          children: List.generate(chips.length, (i) {
            final isSelected = i == selectedIndex;

            return GestureDetector(
              onTap: () {
                setState(() => selectedIndex = i);

                switch (chips[i]) {
                  case 'Semua':
                    Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => EdukasiGeneralPage()));
                    break;

                  case 'Artikel':
                    Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => ArtikelPage()));
                    break;

                  case 'Video':
                    break;

                  case 'Disimpan':
                    Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => SimpanPage()));
                    break;
                }
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: isSelected
                    ? BoxDecoration(
                        color: Color(0xFF2158A1),
                        borderRadius: BorderRadius.circular(25),
                      )
                    : BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(color: Color(0xFF1E3A8A)),
                      ),
                child: Text(
                  chips[i],
                  style: TextStyle(
                    color: isSelected ? Colors.white : Color(0xFF1E3A8A),
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

/* ================================
   SECTION HEADER
================================ */
class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionHeader({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF2158A1),
          ),
        ),
        SizedBox(height: 6),
        Text(
          subtitle,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Color(0xFF2158A1),
          ),
        ),
      ],
    );
  }
}

/* ================================
   VIDEO CARD
================================ */
class VideoCard extends StatelessWidget {
  final String title;
  final String thumbnail;
  final String duration;
  final String author;
  final String date;

  const VideoCard({
    required this.title,
    required this.thumbnail,
    required this.duration,
    required this.author,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
                child: Image.network(
                  thumbnail,
                  width: double.infinity,
                  height: 180,
                  fit: BoxFit.cover,
                ),
              ),

              Positioned(
                bottom: 8,
                right: 8,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.75),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    duration,
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ),
            ],
          ),

          Padding(
            padding: EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),

                SizedBox(height: 8),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(radius: 12, backgroundColor: Colors.grey.shade300),
                        SizedBox(width: 8),
                        Text(author, style: TextStyle(fontSize: 13)),
                      ],
                    ),

                    Text(
                      date,
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
