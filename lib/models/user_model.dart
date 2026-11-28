import 'package:dentalink/core/constants/api_constants.dart';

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
    // Handle Profile Image Logic
    String rawUrl = json['profile_image'] ?? '';
    String finalProfileUrl = '';

    // Jangan Otak Atik Lagi
    if (rawUrl.isNotEmpty) {
      // 1. Sanitasi URL dasar
      String rootUrl = ApiConstants.baseUrl.replaceFirst(
        RegExp(r'/api/?$'),
        '',
      );

      if (rawUrl.startsWith('file://')) {
        // Coba ambil bagian '/storage/...' nya saja
        int storageIndex = rawUrl.indexOf('/storage/');
        if (storageIndex != -1) {
           rawUrl = rawUrl.substring(storageIndex);
        }
      }

      if (rawUrl.startsWith('http')) {
        // Jika sudah http/https
        finalProfileUrl = rawUrl;
        
        // Fix common misconfiguration: missing /storage/ segment
        if (finalProfileUrl.contains('/profile_images/') && !finalProfileUrl.contains('/storage/')) {
           finalProfileUrl = finalProfileUrl.replaceFirst('/profile_images/', '/storage/profile_images/');
        }
      } 
      else if (rawUrl.contains('/storage/')) {
        // Jika path mengandung /storage/ tapi tidak ada http (ex: "/storage/profile_images/...")
        if (!rawUrl.startsWith('/')) rawUrl = '/$rawUrl';
        finalProfileUrl = '$rootUrl$rawUrl';
      } 
      else {
        // Relative path biasa (ex: "images/foo.png")
        if (!rawUrl.startsWith('/')) rawUrl = '/$rawUrl';
        // Asumsi default masuk ke storage jika tidak jelas
        if (!rawUrl.startsWith('/storage/')) {
           finalProfileUrl = '$rootUrl/storage$rawUrl';
        } else {
           finalProfileUrl = '$rootUrl$rawUrl';
        }
      }

      // FIX Host (Localhost -> Real IP)
      if (finalProfileUrl.contains('localhost') ||
          finalProfileUrl.contains('127.0.0.1')) {
        final Uri baseUri = Uri.parse(ApiConstants.baseUrl);
        final String realHost = baseUri.host;
        finalProfileUrl = finalProfileUrl
            .replaceAll('localhost', realHost)
            .replaceAll('127.0.0.1', realHost);
      }
    }

    return User(
      userId: json['user_id'],
      roleId: json['role_id'],
      fullName: json['full_name'],
      email: json['email'],
      phone: json['phone'],
      profileImage: finalProfileUrl.isNotEmpty ? finalProfileUrl : null,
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
