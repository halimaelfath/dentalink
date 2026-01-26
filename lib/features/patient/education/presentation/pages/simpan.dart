import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dentalink/core/models/saved_content_model.dart';
import 'package:dentalink/core/services/saved_content_api_service.dart';
import 'package:dentalink/core/models/article_model.dart';
import 'package:dentalink/core/models/video_model.dart';
import 'package:dentalink/core/widgets/article_card.dart';
import 'package:dentalink/core/widgets/video_card.dart';
import 'package:dentalink/core/utils/education_filter_helper.dart';

class SimpanContent extends StatefulWidget {
  final String searchQuery;
  final FilterOption filter;

  const SimpanContent({
    super.key,
    required this.searchQuery,
    required this.filter,
  });

  @override
  State<SimpanContent> createState() => _SimpanContentState();
}

class _SimpanContentState extends State<SimpanContent> {
  List<SavedContentModel> _allSaved = [];
  List<SavedContentModel> _filteredSaved = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  // UPDATE: Merespon perubahan search/filter dari Parent
  @override
  void didUpdateWidget(covariant SimpanContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchQuery != oldWidget.searchQuery ||
        widget.filter != oldWidget.filter) {
      _applyFilter();
    }
  }

  Future<void> _refreshData() async {
    try {
      final data = await SavedContentApiService().fetchSavedContents();
      if (mounted) {
        setState(() {
          _allSaved = data;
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
      _filteredSaved = ContentFilterHelper.apply<SavedContentModel>(
        listData: _allSaved,
        query: widget.searchQuery,
        filterOption: widget.filter,
        onGetTitle: (item) => item.detail['title'] ?? '',
        onGetSortProperty: (item) => item.id,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    final savedArticles = _filteredSaved
        .where((i) => i.contentType == 'article')
        .toList();
    final savedVideos = _filteredSaved
        .where((i) => i.contentType == 'video')
        .toList();

    return RefreshIndicator(
      onRefresh: _refreshData,
      color: const Color(0xFF2158A1),
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          if (_allSaved.isEmpty)
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.7,
              child: const Center(
                child: Text("Belum ada konten yang disimpan."),
              ),
            ),

          if (_allSaved.isNotEmpty && _filteredSaved.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 50),
              child: Center(child: Text("Tidak ditemukan konten tersimpan.")),
            ),

          // === SECTION ARTIKEL ===
          if (savedArticles.isNotEmpty) ...[
            _buildSectionHeader("Artikel"),
            ...savedArticles.map((item) {
              final detail = item.detail;
              final article = ArticleModel(
                id: item.contentId,
                title: detail['title'] ?? 'Tanpa Judul',
                imageUrl: ArticleModel.fixUrl(detail['image_url']),
                author: detail['author'] ?? 'Admin',
                // --- UPDATE DISINI: Tambahkan field authorImageUrl ---
                authorImageUrl: ArticleModel.fixUrl(detail['author_image_url']),
                date: detail['info'] ?? '',
                tags: [],
                isSaved: true,
              );

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: ArticleCard(
                  key: ValueKey("saved_art_${item.contentId}"),
                  data: article,
                ),
              );
            }),
            const SizedBox(height: 20),
          ],

          // === SECTION VIDEO ===
          if (savedVideos.isNotEmpty) ...[
            _buildSectionHeader("Video"),
            ...savedVideos.map((item) {
              final detail = item.detail;
              final String ytId = detail['youtube_id'] ?? detail['url'] ?? '';
              final String thumb = detail['thumbnail'] ?? '';
              final video = VideoModel(
                id: item.contentId,
                title: detail['title'] ?? 'Tanpa Judul',
                thumbnailUrl: thumb,
                youtubeId: ytId,
                isSaved: true,
              );
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: VideoCard(
                  key: ValueKey("saved_vid_${item.contentId}"),
                  data: video,
                ),
              );
            }),
          ],
          if (_allSaved.isNotEmpty && _filteredSaved.length < 2)
            SizedBox(height: MediaQuery.of(context).size.height * 0.5),
          const SizedBox(height: 60),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF2158A1),
        ),
      ),
    );
  }
}
