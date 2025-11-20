class Message {
  final int? id;
  final int? senderId;
  final int? receiverId;
  final String? message;
  final String? type;
  final String? timestamp;
  final bool? isRead;
  final String? senderName;

  Message({
    this.id,
    this.senderId,
    this.receiverId,
    this.message,
    this.type,
    this.timestamp,
    this.isRead,
    this.senderName,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'],
      senderId: json['sender_id'],
      receiverId: json['receiver_id'],
      message: json['message'],
      type: json['type'],
      timestamp: json['timestamp'],
      isRead: json['is_read'],
      senderName: json['sender_name'] ?? json['sender']?['name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'message': message,
      'type': type,
      'timestamp': timestamp,
      'is_read': isRead,
      'sender_name': senderName,
    };
  }
}