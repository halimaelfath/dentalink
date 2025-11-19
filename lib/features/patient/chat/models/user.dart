class ChatUser {
  final int id;
  final String name;
  final String email;
  final String? phone;

  ChatUser({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
  });

  factory ChatUser.fromJson(Map<String, dynamic> json) {
    return ChatUser(
      id: json['user_id'] ?? json['id'],
      name: json['full_name'] ?? json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': id,
      'full_name': name,
      'email': email,
      'phone': phone,
    };
  }
}