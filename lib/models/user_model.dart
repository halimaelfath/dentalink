class User {
  final int? userId;
  final int? roleId;
  final String? fullName;
  final String? email;
  final String? phone;
  final String? profileImage;
  final String? createdAt;
  final String? updatedAt;

  User({
    this.userId,
    this.roleId,
    this.fullName,
    this.email,
    this.phone,
    this.profileImage,
    this.createdAt,
    this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userId: json['user_id'],
      roleId: json['role_id'],
      fullName: json['full_name'],
      email: json['email'],
      phone: json['phone'],
      profileImage: json['profile_image'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'role_id': roleId,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'profile_image': profileImage,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
