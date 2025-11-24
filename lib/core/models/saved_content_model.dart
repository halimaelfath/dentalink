class SavedContentModel {
  final int savedId;      // ID tabel saved_contents (untuk hapus)
  final int contentId;    // ID asli artikel/video
  final String contentType; // 'article' atau 'video'
  final dynamic detail;   // Bisa object ArticleModel atau VideoModel

  SavedContentModel({
    required this.savedId,
    required this.contentId,
    required this.contentType,
    this.detail,
  });

  factory SavedContentModel.fromJson(Map<String, dynamic> json) {
    return SavedContentModel(
      savedId: json['saved_id'],
      contentId: json['content_id'],
      contentType: json['content_type'],
      detail: json['detail'], // Kita biarkan raw map, nanti diparsing di UI
    );
  }
} 