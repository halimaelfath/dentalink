import 'package:flutter/material.dart';
import 'education_layout.dart';
import '../../../article/presentation/pages/artikel.dart'; 
import '../../../video/presentation/pages/video.dart'; 
import 'simpan.dart';
import 'edukasi_general.dart';
import 'package:dentalink/core/utils/education_filter_helper.dart';

class EducationRootPage extends StatefulWidget {
  final int initialTabIndex; 
  
  const EducationRootPage({
    super.key, 
    this.initialTabIndex = 0, // Default ke 'Semua' (General)
  });

  @override
  State<EducationRootPage> createState() => _EducationRootPageState();
}

class _EducationRootPageState extends State<EducationRootPage> {
  // Controller untuk Search
  late TextEditingController _searchController;
  
  // Controller untuk PageView (Swipe)
  late PageController _pageController;

  late int _selectedIndex; // 0: Semua, 1: Artikel, 2: Video, 3: Disimpan
  
  FilterOption _filterOption = FilterOption.terbaru;
  String _searchQuery = '';

  bool _isTabClicked = false;

  @override
  void initState() {
    super.initState();
    // Inisialisasi controller hanya sekali di sini
    _searchController = TextEditingController();
    // Gunakan nilai dari widget parent (dari Navbar)
    _selectedIndex = widget.initialTabIndex;

    _pageController = PageController(initialPage: widget.initialTabIndex);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  // PENTING: Merespons perubahan dari Navbar (misal Home -> Artikel)
  @override
  void didUpdateWidget(covariant EducationRootPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialTabIndex != oldWidget.initialTabIndex) {
      setState(() {
        _selectedIndex = widget.initialTabIndex;
      });
      _handleTabChange(widget.initialTabIndex);
    }
  }

  void _handleTabChange(int index) {
    setState(() {
      _selectedIndex = index;
      _isTabClicked = true; // Aktifkan flag saat klik/pindah manual
    });

    _pageController.animateToPage(
      index, 
      duration: const Duration(milliseconds: 300), 
      curve: Curves.easeInOut,
    ).then((_) {
      // Matikan flag setelah animasi selesai
      if (mounted) {
        setState(() {
          _isTabClicked = false; 
        });
      }
    });
  }

void _onSearchChanged(String value) {
    setState(() => _searchQuery = value);
  }

  void _onFilterChanged(FilterOption value) {
    setState(() => _filterOption = value);
  }

  // Fungsi saat Tombol Tab (Chips) diklik
  void _onTabClicked(int index) {
    _handleTabChange(index);
  }

  // Fungsi saat Layar Digeser (Swipe)
  void _onPageSwiped(int index) {
    // Jika sedang animasi karena klik tombol, abaikan update dari swipe
    if (_isTabClicked) return;

    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Daftar Halaman dimuat di sini agar reactive terhadap perubahan Search/Filter
    final List<Widget> pages = [
      EdukasiGeneralContent(searchQuery: _searchQuery, filter: _filterOption),
      ArtikelContent(searchQuery: _searchQuery, filter: _filterOption),
      VideoContent(searchQuery: _searchQuery, filter: _filterOption),
      SimpanContent(searchQuery: _searchQuery, filter: _filterOption),
    ];

    return EdukasiLayout(
      selectedIndex: _selectedIndex,
      searchController: _searchController,
      onSearchChanged: _onSearchChanged,
      onFilterChanged: _onFilterChanged,
      onTabChanged: _onTabClicked, // Callback saat tombol diklik
      
      // Ganti body dengan PageView
      body: PageView(
        controller: _pageController,
        onPageChanged: _onPageSwiped, // Callback saat digeser
        physics: const BouncingScrollPhysics(), // Efek pantul saat mentok
        children: pages,
      ),
    );
  }
}