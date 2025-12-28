import 'package:dentalink/core/constants/api_constants.dart';
import 'package:dentalink/models/user_model.dart';

class DoctorModel {
  final int? doctorId;
  final int? userId;
  final int? clinicId;
  final String? gender;
  final String? degree;
  final String? specialization;
  final String? bio;
  final String? signatureUrl;
  final bool? isOnline;
  final User? user;

  DoctorModel({
    this.doctorId,
    this.userId,
    this.clinicId,
    this.gender,
    this.degree,
    this.specialization,
    this.bio,
    this.signatureUrl,
    this.isOnline,
    this.user,
  });

  // Getters Helper
  String? get fullName => user?.fullName;
  String? get email => user?.email;
  String? get phone => user?.phone;
  String? get profileImage => user?.profileImage;

  factory DoctorModel.fromJson(Map<String, dynamic> json) {
    // --- START LOGIC HANDLER SIGNATURE ---
    String rawUrl = json['signature_url'] ?? '';
    String? finalSignatureUrl;

    if (rawUrl.isNotEmpty) {
      // 1. Menentukan Root URL (Hapus /api dari Base URL)
      String rootUrl = ApiConstants.baseUrl.replaceAll(RegExp(r'/api/?$'), '');

      // 2. Cek apakah Absolute URL (http) atau Relative
      if (rawUrl.startsWith('http')) {
        // Jika URL lengkap, gunakan langsung (tapi bisa tambahkan logic fix storage jika perlu)
        finalSignatureUrl = rawUrl;
      } else {
        // Jika Relative path
        if (rawUrl.startsWith('/')) rawUrl = rawUrl.substring(1);

        // Logic untuk memastikan mengarah ke 'storage/' 
        // (Sesuai request pindah ke storage)
        if (rawUrl.startsWith('storage/')) {
          finalSignatureUrl = '$rootUrl/$rawUrl';
        } else if (rawUrl.startsWith('images/')) {
           // Jika database menyimpan 'images/signatures/file.png' 
           // dan di Laravel sudah di-link ke storage:
           finalSignatureUrl = '$rootUrl/storage/$rawUrl';
        } else {
           // Default fallback jika hanya nama file atau path lain
           // Asumsi masuk ke root storage atau path spesifik
           finalSignatureUrl = '$rootUrl/storage/$rawUrl';
        }
      }

      // 3. FIX Host (Localhost -> Real IP untuk Emulator/Device)
      if (finalSignatureUrl != null && 
         (finalSignatureUrl.contains('localhost') || finalSignatureUrl.contains('127.0.0.1'))) {
        final Uri baseUri = Uri.parse(ApiConstants.baseUrl);
        final String realHost = baseUri.host;
        finalSignatureUrl = finalSignatureUrl
            .replaceAll('localhost', realHost)
            .replaceAll('127.0.0.1', realHost);
      }
    }
    // --- END LOGIC HANDLER SIGNATURE ---

    return DoctorModel(
      doctorId: json['doctor_id'],
      userId: json['user_id'],
      clinicId: json['clinic_id'],
      gender: json['gender'],
      degree: json['degree'],
      specialization: json['specialization'],
      bio: json['bio'],
      // Gunakan URL yang sudah diproses
      signatureUrl: finalSignatureUrl, 
      isOnline: json['is_online'] == 1 || json['is_online'] == true || json['is_online'] == "1",
      user: json['user'] != null ? User.fromJson(json['user']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'doctor_id': doctorId,
      'user_id': userId,
      'clinic_id': clinicId,
      'gender': gender,
      'degree': degree,
      'specialization': specialization,
      'bio': bio,
      'signature_url': signatureUrl,
      'is_online': isOnline,
      'user': user?.toJson(),
    };
  }
}