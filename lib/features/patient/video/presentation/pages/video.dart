import 'package:flutter/material.dart';
import 'package:dentalink/core/widgets/video_card.dart';
import 'package:dentalink/core/widgets/section_header.dart';
import 'package:dentalink/core/models/video_model.dart';
import 'package:dentalink/core/services/video_api_service.dart';
import 'package:dentalink/core/utils/education_filter_helper.dart';

class VideoContent extends StatefulWidget {
  final String searchQuery;
  final FilterOption filter;

  const VideoContent({
    super.key, 
    required this.searchQuery, 
    required this.filter
  });

  @override
  State<VideoContent> createState() => _VideoContentState();
}

class _VideoContentState extends State<VideoContent> {
  // Data State
  List<VideoModel> _allVideos = [];
  List<VideoModel> _filteredVideos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  // UPDATE: Merespon perubahan search/filter dari Parent
  @override
  void didUpdateWidget(covariant VideoContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchQuery != oldWidget.searchQuery || 
        widget.filter != oldWidget.filter) {
      _applyFilter();
    }
  }

  // FUNGSI LOAD & REFRESH DATA
  Future<void> _refreshData() async {
    try {
      final data = await VideoApiService().fetchVideos();
      if (mounted) {
        setState(() {
          _allVideos = data;
          _isLoading = false; // Stop loading
          _applyFilter();     // Terapkan filter
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // LOGIKA FILTER
  void _applyFilter() {
    setState(() {
      _filteredVideos = ContentFilterHelper.apply<VideoModel>(
        listData: _allVideos,
        query: widget.searchQuery, // Pakai widget.searchQuery
        filterOption: widget.filter, // Pakai widget.filter
        onGetTitle: (video) => video.title,
        onGetSortProperty: (video) => video.id, 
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
        itemCount: _filteredVideos.length + 2,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: 'Semua Video',
                  subtitle: widget.searchQuery.isEmpty 
                    ? 'Tonton video edukasi kesehatan gigi'
                    : 'Hasil pencarian: ${_filteredVideos.length}',
                ),
                const SizedBox(height: 16),
              ],
            );
          }

          if (index == _filteredVideos.length + 1) {
            return const SizedBox(height: 60);
          }

          final video = _filteredVideos[index - 1];

          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: VideoCard(
              key: ValueKey(video.id), 
              data: video
            ),
          );
        },
      ),
    );
  }
}