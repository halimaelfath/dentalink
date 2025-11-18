class User {
  final int? id;
  final String? name;
  final String? email;
  final String? role;
  final String? avatar;
  final bool? isOnline;

  User({
    this.id,
    this.name,
    this.email,
    this.role,
    this.avatar,
    this.isOnline,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      role: json['role'],
      avatar: json['avatar'],
      isOnline: json['is_online'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'avatar': avatar,
      'is_online': isOnline,
    };
  }
}