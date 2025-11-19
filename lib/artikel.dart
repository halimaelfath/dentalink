import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'edukasi_general.dart';
import 'video.dart';
import 'simpan.dart';

class ArtikelPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _TopHeaderArtikel(),
            SizedBox(height: 12),
            _FilterChipsArtikel(),
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                children: [
                  _SectionHeader(
                    title: 'Artikel',
                    subtitle: 'Kumpulan artikel kesehatan gigi & tips singkat',
                  ),
                  SizedBox(height: 12),

                  // Artikel Cards
                  ArticleCard(
                    title: 'Tips Menjaga Kesehatan Gigi tanpa perlu Periksa',
                    imageUrl: 'https://picsum.photos/800/480?image=1043',
                    tags: ['Kesehatan Gigi', 'Tips dan Trik'],
                    author: 'Nama Penulis',
                    date: '17 Agustus 2025',
                  ),

                  SizedBox(height: 14),

                  ArticleCard(
                    title: 'Mengenal Penyakit Gusi dan Pencegahannya',
                    imageUrl: 'https://picsum.photos/800/480?image=1050',
                    tags: ['Penyakit'],
                    author: 'Dr. Andi',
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
   HEADER KHUSUS ARTIKEL
================================ */
class _TopHeaderArtikel extends StatelessWidget {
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
                      hintText: 'Search',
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
   FILTER CHIPS — Selected: ARTIKEL
================================ */
class _FilterChipsArtikel extends StatefulWidget {
  @override
  _FilterChipsArtikelState createState() => _FilterChipsArtikelState();
}

class _FilterChipsArtikelState extends State<_FilterChipsArtikel> {
  final List<String> chips = ['Semua', 'Artikel', 'Video', 'Disimpan'];
  int selectedIndex = 1; // <<< ARTIKEL TERPILIH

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
                      MaterialPageRoute(builder: (_) => EdukasiGeneralPage()),
                    );
                    break;

                  case 'Artikel':
                    break; // tetap di halaman ini

                  case 'Video':
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => VideoPage()),
                    );
                    break;

                  case 'Disimpan':
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => SimpanPage()),
                    );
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
   SECTION HEADER (reuse)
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
   ARTICLE CARD (copy dari halaman utama)
================================ */
class ArticleCard extends StatelessWidget {
  final String title;
  final String imageUrl;
  final List<String> tags;
  final String author;
  final String date;

  const ArticleCard({
    Key? key,
    required this.title,
    required this.imageUrl,
    this.tags = const [],
    this.author = '',
    this.date = '',
  }) : super(key: key);

  Map<String, Map<String, Color>> get tagStyles => {
        'Kesehatan Gigi': {
          'fill': Color(0xFFA7F3D0),
          'stroke': Color(0xFF065F46),
        },
        'Tips dan Trik': {
          'fill': Color(0xFFFDE68A),
          'stroke': Color(0xFFB45309),
        },
        'Saran Dokter': {
          'fill': Color(0xFFBAE6FD),
          'stroke': Color(0xFF1E3A8A),
        },
        'Penyakit': {
          'fill': Color(0xFFFECACA),
          'stroke': Color(0xFFB91C1C),
        },
        'Lainnya': {
          'fill': Color(0xFFDDD6FE),
          'stroke': Color(0xFF5B21B6),
        },
      };

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(14, 20, 14, 0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/windows_xp_wallpaper.jpg',
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ),

          Padding(
            padding: EdgeInsets.fromLTRB(14, 14, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: tags.map((t) {
                    final style = tagStyles[t] ?? tagStyles['Lainnya']!;
                    return Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: style['fill'],
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(color: style['stroke']!),
                      ),
                      child: Text(t, style: TextStyle(fontSize: 12)),
                    );
                  }).toList(),
                ),

                SizedBox(height: 14),

                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                SizedBox(height: 14),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(radius: 10, backgroundColor: Colors.grey.shade300),
                        SizedBox(width: 8),
                        Text(author, style: TextStyle(fontSize: 13)),
                      ],
                    ),

                    Row(
                      children: [
                        Text(date, style: TextStyle(color: Colors.grey, fontSize: 12)),
                        SizedBox(width: 8),
                        GestureDetector(
                          onTap: () {},
                          child: Image.asset(
                            'assets/icons/save.png',
                            width: 28,
                            height: 28,
                          ),
                        ),
                      ],
                    )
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
