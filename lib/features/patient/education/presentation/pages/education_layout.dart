import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'edukasi_general.dart';
import '../../../article/presentation/pages/artikel.dart';
import '../../../video/presentation/pages/video.dart';
import 'simpan.dart';

class EdukasiLayout extends StatelessWidget {
  final Widget body;
  final int selectedIndex; // 0: Semua, 1: Artikel, 2: Video, 3: Disimpan

  const EdukasiLayout({
    super.key, 
    required this.body, 
    required this.selectedIndex
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F7FA),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopHeader(),
            SizedBox(height: 12),
            _buildFilterChips(context),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }

  Widget _buildTopHeader() {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 62, 16, 18),
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/gradient_design.png'),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.18), BlendMode.darken),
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
              Text('Edukasi', style: GoogleFonts.poppins(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w700)),
              Container(
                decoration: BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
                child: IconButton(icon: Icon(Icons.filter_list_rounded, color: Colors.white), onPressed: () {}),
              ),
            ],
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 46,
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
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

  Widget _buildFilterChips(BuildContext context) {
    final List<String> chips = ['Semua', 'Artikel', 'Video', 'Disimpan'];
    
    return Container(
      height: 50, // Fixed height untuk chips
      padding: EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(chips.length, (i) {
            final isSelected = i == selectedIndex;
            return Padding(
              padding: EdgeInsets.only(
                left: i == 0 ? 8 : 0, // Padding kiri hanya untuk item pertama
                right: 12, // Spacing antara chips
              ),
              child: GestureDetector(
                onTap: () {
                  if (i == selectedIndex) return; // Do nothing if clicking current tab
                  
                  Widget nextPage;
                  switch (i) {
                    case 0: nextPage = EdukasiGeneralPage(); break;
                    case 1: nextPage = ArtikelPage(); break;
                    case 2: nextPage = VideoPage(); break;
                    case 3: nextPage = SimpanPage(); break;
                    default: nextPage = EdukasiGeneralPage();
                  }
                  
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => nextPage));
                },
                child: Container(
                  constraints: BoxConstraints(minHeight: 34), // Minimum height untuk container
                  padding: EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                  decoration: isSelected
                      ? BoxDecoration(color: Color(0xFF2158A1), borderRadius: BorderRadius.circular(25))
                      : BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25), border: Border.all(color: Color(0xFF1E3A8A))),
                  child: Center(
                    child: Text(
                      chips[i],
                      style: TextStyle(
                        color: isSelected ? Colors.white : Color(0xFF1E3A8A),
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                        fontSize: 14, // Ukuran font yang sesuai
                      ),
                    ),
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