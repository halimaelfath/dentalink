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
      appBar: null,
      backgroundColor: const Color(0xFFF5F7FA),
      body: Column(
        children: [
          _buildTopHeader(context),
          const SizedBox(height: 12),
          _buildFilterChips(context),
          Expanded(child: body), // Body berubah dinamis sesuai tab
        ],
      ),
    );
  }

  Widget _buildTopHeader(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final horizontalPadding = screenWidth * 0.08;
    final topPadding =
        (screenHeight * 0.03).clamp(30.0, 50.0) +
        MediaQuery.of(context).padding.top;
    final bottomPadding = (screenHeight * 0.01).clamp(8.0, 10.0);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        topPadding,
        horizontalPadding,
        bottomPadding,
      ),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
        image: DecorationImage(
          image: AssetImage('assets/images/Gradient_Dot.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Edukasi',
            style: GoogleFonts.poppins(
              textStyle: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Pelajari lebih lanjut tentang kesehatan gigi',
            style: GoogleFonts.instrumentSans(
              textStyle: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 37,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(50),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: TextField(
                      controller: searchController,
                      onChanged: onSearchChanged,
                      style: GoogleFonts.instrumentSans(
                        textStyle: const TextStyle(
                          fontSize: 14,
                          color: Colors.black,
                        ),
                      ),
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 2,
                        ),
                        hintText: "Search",
                        hintStyle: GoogleFonts.instrumentSans(
                          textStyle: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                        prefixIcon: Padding(
                          padding: const EdgeInsets.only(left: 4, right: 2),
                          child: Icon(
                            Icons.search,
                            color: Colors.grey[400],
                            size: 20,
                          ),
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 37,
                  height: 37,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(50),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: PopupMenuButton<FilterOption>(
                    offset: const Offset(0, 50),
                    onSelected: onFilterChanged,
                    color: Colors.white,
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.grey[300]!),
                    ),
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: FilterOption.terbaru,
                        child: Text("Terbaru"),
                      ),
                      PopupMenuItem(
                        value: FilterOption.terlama,
                        child: Text("Terlama"),
                      ),
                      PopupMenuItem(
                        value: FilterOption.alfabetis,
                        child: Text("A-Z"),
                      ),
                    ],
                    child: Center(
                      child: Icon(
                        Icons.filter_list,
                        color: const Color(0xFF2158A1),
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 6,
                  ),
                  decoration: isSelected
                      ? BoxDecoration(
                          color: const Color(0xFF2158A1),
                          borderRadius: BorderRadius.circular(25),
                        )
                      : BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(color: const Color(0xFF1E3A8A)),
                        ),
                  child: Center(
                    child: Text(
                      chips[i],
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF1E3A8A),
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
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
