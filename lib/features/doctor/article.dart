import 'package:flutter/material.dart';
import 'package:dentalink/core/models/article_model.dart';
import 'package:dentalink/core/services/article_service.dart';
import 'package:dentalink/core/widgets/article_card.dart';
import 'package:dentalink/core/utils/education_filter_helper.dart';

class ArticleListScreen extends StatefulWidget {
  const ArticleListScreen({super.key});

  @override
  State<ArticleListScreen> createState() => _ArticleListScreenState();
}

class _ArticleListScreenState extends State<ArticleListScreen> {
  // Gunakan ArticleModel dari core
  List<ArticleModel> _allArticles = [];
  List<ArticleModel> _filteredArticles = [];
  bool _isLoading = true;
  String _searchQuery = '';
  FilterOption _currentFilter = FilterOption.terbaru;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  // Ambil data dari API Laravel
  Future<void> _fetchData() async {
    try {
      final articles = await ArticleApiService().fetchArticles();
      
      // PERBAIKAN: Langsung urutkan data di sini sebelum dimasukkan ke State
      final initialSorted = ContentFilterHelper.apply<ArticleModel>(
        listData: articles,
        query: _searchQuery,
        filterOption: _currentFilter, // Ini akan menggunakan default (Terbaru)
        onGetTitle: (article) => article.title,
        onGetSortProperty: (article) => article.id,
      );

      if (mounted) {
        setState(() {
          _allArticles = articles;
          _filteredArticles = initialSorted; // Set data yang SUDAH diurutkan
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching articles: $e");
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Logika Filter
  void _runFilterAndSort() {
    setState(() {
      _filteredArticles = ContentFilterHelper.apply<ArticleModel>(
        listData: _allArticles,
        query: _searchQuery,
        filterOption: _currentFilter,
        onGetTitle: (article) => article.title,
        onGetSortProperty: (article) => article.id, 
      );
    });
  }

  void _onSearchChanged(String query) {
    _searchQuery = query;
    _runFilterAndSort();
  }

  void _onFilterChanged(FilterOption newFilter) {
    _currentFilter = newFilter;
    _runFilterAndSort();
  }



  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // HEADER (SEARCH BAR)
          SliverPersistentHeader(
            delegate: _ArticleHeaderDelegate(
              statusBarHeight: statusBarHeight,
              onSearchChanged: _onSearchChanged,
              onFilterChanged: _onFilterChanged,
              currentFilter: _currentFilter,
            ),
            pinned: true,
          ),

          // KONTEN LIST
          if (_isLoading)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_filteredArticles.isEmpty)
             SliverFillRemaining(
              child: Center(
                child: Text(
                  _searchQuery.isEmpty ? "Belum ada artikel" : "Tidak ditemukan",
                  style: const TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate((context, i) {
                final article = _filteredArticles[i];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ArticleCard(
                    data: article,
                    showSaveButton: false, 
                  ),
                );
              }, childCount: _filteredArticles.length),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 20)),
        ],
      ),
    );
  }
}

// HEADER DELEGATE
class _ArticleHeaderDelegate extends SliverPersistentHeaderDelegate {
  final double statusBarHeight;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<FilterOption> onFilterChanged;
  final FilterOption currentFilter;

  const _ArticleHeaderDelegate({
    required this.statusBarHeight,
    required this.onSearchChanged,
    required this.onFilterChanged,
    required this.currentFilter,
  });

  @override
  double get maxExtent => 190.0 + statusBarHeight;

  // AMAN: Sekarang kamu bisa set ini ke 100.0 atau 110.0 tanpa overflow
  @override
  double get minExtent => 130.0 + statusBarHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    // Hitung persen penyusutan (0.0 = full expanded, 1.0 = full collapsed)
    final double shrinkFactor = (shrinkOffset / (maxExtent - minExtent)).clamp(0.0, 1.0);
    
    // Opacity Judul (Hilang lebih cepat)
    final double titleOpacity = (1.0 - shrinkFactor * 2.5).clamp(0.0, 1.0);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2158A1), Color(0xFF4DAFFF)],
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(25)),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.22),
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(25)),
        ),
        // GUNAKAN STACK AGAR TIDAK OVERFLOW
        child: Stack(
          children: [
            // TOMBOL KEMBALI (Diposisikan di Atas)
            Positioned(
              top: statusBarHeight + 20,
              left: 20,
              right: 20,
              child: GestureDetector(
                onTap: () {
                  if (Navigator.canPop(context)) Navigator.pop(context);
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.arrow_back_ios_new, size: 18, color: Colors.white),
                    SizedBox(width: 8),
                    Text(
                      'Kembali',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // JUDUL
            Positioned(
              left: 20,
              right: 20,
              // Posisi judul ikut bergerak sedikit ke atas saat discroll
              top: statusBarHeight + 60 - (20 * shrinkFactor), 
              child: Opacity(
                opacity: titleOpacity,
                child: const Text(
                  'Artikel DentaLink',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            // SEARCH BAR & FILTER (Diposisikan di Bawah)
            Positioned(
              bottom: 26,
              left: 20,
              right: 20,
              child: Row(
                children: [
                  // Search Bar
                  Expanded(
                    child: Container(
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(50),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: TextField(
                        onChanged: onSearchChanged,
                        textAlignVertical: TextAlignVertical.center, // Pastikan teks di tengah vertikal
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black,
                          fontFamily: 'InstrumentSans',
                        ),
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 2), // Tweak padding
                          hintText: "Cari artikel...",
                          hintStyle: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[400],
                            fontFamily: 'InstrumentSans',
                          ),
                          prefixIcon: Icon(
                            Icons.search,
                            color: Colors.grey[400],
                            size: 20,
                          ),
                          border: InputBorder.none,
                          isCollapsed: true, // Penting agar center vertical bekerja
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  
                  // Filter Button
                  Container(
                    width: 40,
                    height: 40,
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
                        _buildPopupItem(FilterOption.terbaru, "Terbaru"),
                        _buildPopupItem(FilterOption.terlama, "Terlama"),
                        _buildPopupItem(FilterOption.alfabetis, "A-Z"),
                      ],
                      child: const Center(
                        child: Icon(
                          Icons.filter_list,
                          color: Color(0xFF2158A1),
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
      ),
    );
  }

  PopupMenuItem<FilterOption> _buildPopupItem(FilterOption value, String text) {
    final bool isSelected = currentFilter == value;
    return PopupMenuItem(
      value: value,
      child: Text(
        text,
        style: TextStyle(
          color: isSelected ? const Color(0xFF2158A1) : Colors.black87,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(_ArticleHeaderDelegate old) => true;
}