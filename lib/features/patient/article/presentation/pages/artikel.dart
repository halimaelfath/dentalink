import 'package:flutter/material.dart';
import 'package:dentalink/core/widgets/article_card.dart';
import 'package:dentalink/core/widgets/section_header.dart';
import 'package:dentalink/core/models/article_model.dart';
import 'package:dentalink/core/services/article_service.dart';
import 'package:dentalink/core/utils/education_filter_helper.dart';

class ArtikelContent extends StatefulWidget {
  final String searchQuery;
  final FilterOption filter; // Terima filter dari parent

  const ArtikelContent({
    super.key, 
    required this.searchQuery, 
    required this.filter
  });

  @override
  State<ArtikelContent> createState() => _ArtikelContentState();
}

class _ArtikelContentState extends State<ArtikelContent> {
  List<ArticleModel> _allArticles = [];
  List<ArticleModel> _filteredArticles = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  // Update data jika Parent (Search/Filter) berubah
  @override
  void didUpdateWidget(covariant ArtikelContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchQuery != oldWidget.searchQuery || 
        widget.filter != oldWidget.filter) {
      _applyFilter();
    }
  }

  Future<void> _refreshData() async {
    // Logic Refresh
    try {
      final data = await ArticleApiService().fetchArticles();
      if (mounted) {
        setState(() {
          _allArticles = data;
          _isLoading = false;
          _applyFilter();
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _applyFilter() {
    setState(() {
      _filteredArticles = ContentFilterHelper.apply<ArticleModel>(
        listData: _allArticles,
        query: widget.searchQuery, // Pakai data dari widget
        filterOption: widget.filter, // Pakai data dari widget
        onGetTitle: (article) => article.title,
        onGetSortProperty: (article) => article.id, 
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    return RefreshIndicator(
      onRefresh: _refreshData,
      color: const Color(0xFF2158A1),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        physics: const AlwaysScrollableScrollPhysics(), 
        itemCount: _filteredArticles.length + 2, 
        itemBuilder: (context, index) {
          // Logic header & spacer
           if (index == 0) {
             return Column(
               crossAxisAlignment: CrossAxisAlignment.start,
               children: [
                 SectionHeader(
                   title: 'Artikel', 
                   subtitle: widget.searchQuery.isEmpty 
                       ? 'Daftar lengkap artikel' 
                       : 'Hasil pencarian: ${_filteredArticles.length}'
                 ),
                 const SizedBox(height: 12),
               ],
             );
           }
           if (index == _filteredArticles.length + 1) return const SizedBox(height: 60);

           final artikel = _filteredArticles[index - 1];

           return Padding(
             padding: const EdgeInsets.only(bottom: 14),
             child: GestureDetector(
               onTap: () {
               },
               child: ArticleCard(
                 key: ValueKey(artikel.id), 
                 data: artikel,
                 showSaveButton: true,
               ),
             ),
           );
        },
      ),
    );
  }
}