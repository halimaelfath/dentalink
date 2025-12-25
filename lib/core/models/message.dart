class Message {
  final int? id;
  final int? senderId;
  final int? receiverId;
  final String? message;
  final String? type;
  final String? timestamp;
  final bool? isRead;
  final String? senderName;
  final bool? isReceived; // Menandakan apakah pesan diterima (bukan dikirim)
  final String? status; // 'sent', 'delivered', 'read', 'pending' - untuk UI
  final int? consultationId;

  Message({
    this.id,
    this.senderId,
    this.receiverId,
    this.message,
    this.type,
    this.timestamp,
    this.isRead,
    this.senderName,
    this.isReceived,
    this.status = 'pending', // default status
    this.consultationId,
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
      senderName:
          json['sender_name'] ??
          json['sender_username'] ??
          json['sender']?['name'] ??
          'Unknown',
      isReceived: json['isReceived'] ?? false,
      status: json['status'] ?? 'pending',
      consultationId: json['consultation_id'],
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
      'isReceived': isReceived,
      'status': status,
      'consultation_id': consultationId,
    };
  }

  Message copyWith({
    int? id,
    int? senderId,
    int? receiverId,
    String? message,
    String? type,
    String? timestamp,
    bool? isRead,
    String? senderName,
    bool? isReceived,
    String? status,
    int? consultationId,
  }) {
    return Message(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      message: message ?? this.message,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      senderName: senderName ?? this.senderName,
      isReceived: isReceived ?? this.isReceived,
      status: status ?? this.status,
      consultationId: consultationId ?? this.consultationId,
    );
  }
}
