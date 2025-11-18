// main.dart (single file demo) - Dentalink Edukasi General (updated)
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'artikel.dart';
import 'video.dart';
import 'simpan.dart';
import 'edukasi_general.dart'; 


void main() => runApp(DentalinkApp());

class DentalinkApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Dentalink - Edukasi',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        textTheme: GoogleFonts.poppinsTextTheme(),
        scaffoldBackgroundColor: Color(0xFFF5F7FA),
      ),
      home: EdukasiGeneralPage(),
    );
  }
}

class EdukasiGeneralPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _TopHeader(),
            SizedBox(height: 12),
            _FilterChips(),
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                children: [
                  // Artikel Header
                  _SectionHeader(
                    title: 'Artikel',
                    subtitle: 'Kumpulan artikel kesehatan gigi & tips singkat',
                  ),
                  SizedBox(height: 12),

                  // Article Cards (example)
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

                  SizedBox(height: 24),
                  // Video Header
                  _SectionHeader(
                    title: 'Video Edukasi',
                    subtitle: 'Kumpulan video singkat dari channel terpercaya',
                  ),
                  SizedBox(height: 12),

                  // Video Cards
                  VideoCard(
                    title: 'Laothto - Is It Really You?',
                    thumbnailUrl: 'https://picsum.photos/800/420?image=1027',
                  ),

                  SizedBox(height: 12),

                  VideoCard(
                    title: 'Simak cara sikat gigi yang benar!',
                    thumbnailUrl: 'https://picsum.photos/800/421?image=1028',
                  ),

                  SizedBox(height: 60),
                ],
              ),
            )
          ],
        ),
      ));
      
     
  }
}

class _TopHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      // padding sesuai permintaan (atas 62)
      padding: EdgeInsets.fromLTRB(16, 62, 16, 18),
      decoration: BoxDecoration(
        // gunakan image sebagai background (menggantikan gradient)
        image: DecorationImage(
          image: AssetImage('assets/images/gradient_design.png'),
          fit: BoxFit.cover,
          // optional: sedikit gelapkan image agar teks putih tetap terbaca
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
          // Title row (no profile avatar per request)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Edukasi',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w700, // bold
                ),
              ),

              // filter icon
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

          // Search bar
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
              SizedBox(width: 8),
            ],
          ),
        ],
      ),
    );
  }
}


class _FilterChips extends StatefulWidget {
  @override
  _FilterChipsState createState() => _FilterChipsState();
}

class _FilterChipsState extends State<_FilterChips> {
  final List<String> chips = ['Semua', 'Artikel', 'Video', 'Disimpan'];
  int selectedIndex = 0;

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

                // LOGIKA NAVIGASI TAB
                switch (chips[i]) {
                  case 'Semua':
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EdukasiGeneralPage(),
                      ),
                    );
                    break;

                  case 'Artikel':
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ArtikelPage(),
                      ),
                    );
                    break;

                  case 'Video':
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => VideoPage(),
                      ),
                    );
                    break;

                  case 'Disimpan':
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SimpanPage(),
                      ),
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


// Section header widget (Artikel / Video Edukasi)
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
          style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF2158A1)), // Poppins bold 20
        ),
        SizedBox(height: 6),
        Text(
          subtitle,
          style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF2158A1)),
        ),
      ],
    );
  }
}

// ARTICLE CARD
class ArticleCard extends StatelessWidget {
  final String title;
  final String imageUrl;
  final List<String> tags;
  final String author;
  final String date;

  const ArticleCard({Key? key, required this.title, required this.imageUrl, this.tags = const [], this.author = '', this.date = ''}) : super(key: key);

  // map tag -> color scheme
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
        'Lainnya': {
          'fill': Color(0xFFDDD6FE),
          'stroke': Color(0xFF5B21B6),
        },
        'Penyakit': {
          'fill': Color(0xFFFECACA),
          'stroke': Color(0xFFB91C1C),
        },
      };

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), // point 10: rounded 10
      elevation: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // image with padding Top:20, L/R:14
          Padding(
            padding: EdgeInsets.fromLTRB(14, 20, 14, 0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset('assets/images/windows_xp_wallpaper.jpg', height: 160, width: double.infinity, fit: BoxFit.cover),
            ),
          ),

          // content with padding 14 and spacing between items 14px (point 12 & 13)
          Padding(
            padding: EdgeInsets.fromLTRB(14, 14, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // tags
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: tags.map((t) {
                    final style = tagStyles.containsKey(t) ? tagStyles[t]! : tagStyles['Lainnya']!;
                    return Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: style['fill'],
                        borderRadius: BorderRadius.circular(25), // point 11: rounded 25
                        border: Border.all(color: style['stroke']!),
                      ),
                      child: Text(t, style: TextStyle(fontSize: 12, color: Colors.black)),
                    );
                  }).toList(),
                ),

                SizedBox(height: 14),

                // title
                Text(title, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)), // point 12

                SizedBox(height: 14),

                // author row + date + save button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(children: [
                      CircleAvatar(radius: 10, backgroundColor: Colors.grey.shade300),
                      SizedBox(width: 8),
                      Text(author, style: TextStyle(fontSize: 13))
                    ]),

                    Row(
                      children: [
                        Text(date, style: TextStyle(color: Colors.grey, fontSize: 12)),
                        SizedBox(width: 8),
                        // save button (icon asset)
                        GestureDetector(
                          onTap: () {},
                          child: Image.asset('assets/icons/save.png', width: 28, height: 28),
                        )
                      ],
                    )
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

// VIDEO CARD
class VideoCard extends StatelessWidget {
  final String title;
  final String thumbnailUrl;
  const VideoCard({Key? key, required this.title, required this.thumbnailUrl}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), // point 2: rounded 10
      elevation: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // thumbnail: padding top 7, right 6, left 6 (point 3)
          Padding(
            padding: EdgeInsets.fromLTRB(6, 7, 6, 0),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset('assets/images/windows_xp_wallpaper.jpg', height: 160, width: double.infinity, fit: BoxFit.cover),
                ),

                // play icon center
                Positioned.fill(
                  child: Align(
                    alignment: Alignment.center,
                    child: Icon(Icons.play_circle_fill, size: 56, color: Colors.white70),
                  ),
                ),

                // save icon bottom right inside card (point 8)
                Positioned(
                  right: 8,
                  bottom: 8,
                  child: GestureDetector(
                    onTap: () {},
                    child: Container(
                      padding: EdgeInsets.all(6),
                      decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: Image.asset('assets/icons/save.png', width: 22, height: 22),
                    ),
                  ),
                )
              ],
            ),
          ),

          // title below thumbnail, Poppins medium 13, spacing 13
          Padding(
            padding: EdgeInsets.fromLTRB(12, 13, 12, 12),
            child: Text(title, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500)),
          )
        ],
      ),
    );
  }
}

