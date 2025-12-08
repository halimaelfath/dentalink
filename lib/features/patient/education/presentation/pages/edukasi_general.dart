import 'package:flutter/material.dart';
import 'package:dentalink/core/widgets/section_header.dart';
import 'package:dentalink/core/widgets/article_card.dart';
import 'package:dentalink/core/widgets/video_card.dart';
import 'package:dentalink/core/models/article_model.dart';
import 'package:dentalink/core/models/video_model.dart';
import 'package:dentalink/core/services/article_api_service.dart';
import 'package:dentalink/core/services/video_api_service.dart';
import 'package:dentalink/core/utils/education_filter_helper.dart';

class EdukasiGeneralContent extends StatefulWidget {
  final String searchQuery;
  final FilterOption filter;

  const EdukasiGeneralContent({
    super.key, 
    required this.searchQuery, 
    required this.filter
  });

  @override
  State<EdukasiGeneralContent> createState() => _EdukasiGeneralContentState();
}

class _EdukasiGeneralContentState extends State<EdukasiGeneralContent> {
  // Data State
  List<ArticleModel> _allArticles = [];
  List<VideoModel> _allVideos = [];
  
  List<ArticleModel> _filteredArticles = [];
  List<VideoModel> _filteredVideos = [];
  
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  // UPDATE: Merespon perubahan search/filter dari Parent
  @override
  void didUpdateWidget(covariant EdukasiGeneralContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchQuery != oldWidget.searchQuery || 
        widget.filter != oldWidget.filter) {
      _applyFilter();
    }
  }

  Future<void> _refreshData() async {
    await _loadAllData();
  }

  Future<void> _loadAllData() async {
    try {
      final results = await Future.wait([
        ArticleApiService().fetchArticles(),
        VideoApiService().fetchVideos(),
      ]);

      if (mounted) {
        setState(() {
          _allArticles = results[0] as List<ArticleModel>;
          _allVideos = results[1] as List<VideoModel>;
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
        query: widget.searchQuery,
        filterOption: widget.filter,
        onGetTitle: (item) => item.title,
        onGetSortProperty: (item) => item.id,
      );

      _filteredVideos = ContentFilterHelper.apply<VideoModel>(
        listData: _allVideos,
        query: widget.searchQuery,
        filterOption: widget.filter,
        onGetTitle: (item) => item.title,
        onGetSortProperty: (item) => item.id,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    return RefreshIndicator(
      onRefresh: _refreshData,
      color: const Color(0xFF2158A1),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            
            if (_filteredArticles.isEmpty && _filteredVideos.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 50),
                  child: Center(
                    child: Text(
                      "Tidak ditemukan hasil untuk '${widget.searchQuery}'",
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
                ),

            // === ARTIKEL SECTION ===
            if (_filteredArticles.isNotEmpty) ...[
              SectionHeader(
                title: 'Artikel', 
                subtitle: widget.searchQuery.isEmpty 
                    ? 'Update kesehatan gigi terbaru' 
                    : 'Hasil pencarian artikel'
              ),
              const SizedBox(height: 12),
              
              ..._filteredArticles.take(3).map((artikel) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: ArticleCard(
                  key: ValueKey(artikel.id), 
                  data: artikel
                ),
              )),
            ],

            const SizedBox(height: 24),

            // === VIDEO SECTION ===
            if (_filteredVideos.isNotEmpty) ...[
              SectionHeader(
                title: 'Video Edukasi', 
                subtitle: widget.searchQuery.isEmpty 
                    ? 'Tontonan bermanfaat' 
                    : 'Hasil pencarian video'
              ),
              const SizedBox(height: 12),

              ..._filteredVideos.take(3).map((video) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: VideoCard(
                  key: ValueKey(video.id), 
                  data: video
                ),
              )),
            ],
            
            if (_filteredArticles.length + _filteredVideos.length < 3)
                SizedBox(height: MediaQuery.of(context).size.height * 0.4),

            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }
}