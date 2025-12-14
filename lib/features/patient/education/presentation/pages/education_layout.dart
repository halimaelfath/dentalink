import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dentalink/core/utils/education_filter_helper.dart';

class EdukasiLayout extends StatelessWidget {
  final Widget body;
  final int selectedIndex;
  final TextEditingController searchController;
  final Function(String) onSearchChanged;
  final Function(FilterOption) onFilterChanged;
  
  final Function(int index) onTabChanged; 

  const EdukasiLayout({
    super.key, 
    required this.body, 
    required this.selectedIndex,
    required this.searchController,
    required this.onSearchChanged,
    required this.onFilterChanged,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopHeader(context),
            const SizedBox(height: 12),
            _buildFilterChips(context),
            Expanded(child: body), // Body berubah dinamis sesuai tab
          ],
        ),
      ),
    );
  }

  Widget _buildTopHeader(BuildContext context) {
    return Container(
      // ... (kode dekorasi header tetap sama) ...
      padding: EdgeInsets.fromLTRB(16, 62, 16, 18),
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/gradient_design.png'),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(Colors.black.withValues(alpha: 0.18), BlendMode.darken),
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
                child: PopupMenuButton<FilterOption>(
                  icon: Icon(Icons.filter_list_rounded, color: Colors.white),
                  onSelected: onFilterChanged,
                  itemBuilder: (context) => [
                    PopupMenuItem(value: FilterOption.terbaru, child: Text("Terbaru")),
                    PopupMenuItem(value: FilterOption.terlama, child: Text("Terlama")),
                    PopupMenuItem(value: FilterOption.alfabetis, child: Text("A-Z")),
                  ],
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
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
                  child: TextField(
                    controller: searchController,
                    onChanged: onSearchChanged,
                    decoration: InputDecoration(
                      hintText: 'Cari topik...',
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
      height: 50,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(chips.length, (i) {
            final isSelected = i == selectedIndex;
            return Padding(
              padding: EdgeInsets.only(left: i == 0 ? 8 : 0, right: 12),
              child: GestureDetector(
                onTap: () {
                  if (i != selectedIndex) {
                    onTabChanged(i);
                  }
                },
                child: Container(
                  constraints: const BoxConstraints(minHeight: 34),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                  decoration: isSelected
                      ? BoxDecoration(color: const Color(0xFF2158A1), borderRadius: BorderRadius.circular(25))
                      : BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25), border: Border.all(color: const Color(0xFF1E3A8A))),
                  child: Center(
                    child: Text(
                      chips[i],
                      style: TextStyle(
                        color: isSelected ? Colors.white : const Color(0xFF1E3A8A),
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                        fontSize: 14,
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