class Message {
  final String localId; // ID lokal unik
  final int? serverId; // ID dari server (nullable karena awalnya hanya lokal)
  final int senderId;
  final int receiverId;
  final String content;
  final String type; // text, image, file, etc
  final DateTime time;
  final String status; // pending, sent, received, read

  Message({
    required this.localId,
    this.serverId,
    required this.senderId,
    required this.receiverId,
    required this.content,
    this.type = 'text',
    required this.time,
    this.status = 'pending', // default status
  });

  // Factory untuk membuat dari JSON
  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      localId: json['localId'] ?? json['message_id']?.toString() ?? '',
      serverId: json['message_id'],
      senderId: json['sender_id'] ?? json['senderId'],
      receiverId: json['receiver_id'] ?? json['receiverId'],
      content: json['content'],
      type: json['type'] ?? 'text',
      time: DateTime.parse(json['created_at'] ?? json['time']),
      status: json['status'] ?? 'pending',
    );
  }

  // Convert ke JSON
  Map<String, dynamic> toJson() {
    return {
      'localId': localId,
      'message_id': serverId,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'content': content,
      'type': type,
      'time': time.toIso8601String(),
      'status': status,
    };
  }

  // Copy with method untuk update status
  Message copyWith({
    int? serverId,
    String? status,
  }) {
    return Message(
      localId: localId,
      serverId: serverId ?? this.serverId,
      senderId: senderId,
      receiverId: receiverId,
      content: content,
      type: type,
      time: time,
      status: status ?? this.status,
    );
  }
}