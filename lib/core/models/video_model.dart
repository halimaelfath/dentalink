class VideoModel {
  final int id;
  final String title;
  final String thumbnailUrl;
  final String youtubeId; // Kita butuh ID ini untuk player
  final bool isSaved;

  VideoModel({
    required this.id,
    required this.title,
    required this.thumbnailUrl,
    required this.youtubeId,
    this.isSaved = false,
  });

  factory VideoModel.fromJson(Map<String, dynamic> json) {
    return VideoModel(
      id: json['id'],
      title: json['title'] ?? 'Video Edukasi',
      thumbnailUrl: json['thumbnail'] ?? '',
      youtubeId: json['youtube_id'] ?? '',
      isSaved: json['is_saved'] ?? false,
    );
  }
}