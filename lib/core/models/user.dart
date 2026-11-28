import 'package:dentalink/core/models/schedule.dart';

class User {
  final int? id;
  final String? name;
  final String? email;
  final String? specialization;
  final String? role;
  final String? avatar;
  final bool? isOnline;
  final Map<String, List<Schedule>>? schedules; // Jadwal dokter per hari

  // Informasi tambahan untuk konsultasi (dari endpoint khusus)
  final bool? hasActiveConsultation;
  final int? consultationId;
  final String? consultationStatus;

  User({
    this.id,
    this.name,
    this.email,
    this.specialization,
    this.role,
    this.avatar,
    this.isOnline,
    this.schedules,
    this.hasActiveConsultation,
    this.consultationId,
    this.consultationStatus,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    Map<String, List<Schedule>>? schedules;

    // Cek apakah ada informasi jadwal dalam response
    if (json.containsKey('schedules') && json['schedules'] != null) {
      schedules = {};
      for (final day in json['schedules'].keys) {
        final daySchedules = json['schedules'][day] as List;
        schedules[day] = daySchedules
            .map((schedule) => Schedule.fromJson(schedule))
            .toList();
      }
    } else if (json.containsKey('schedule') && json['schedule'] != null) {
      // Alternatif format jika hanya ada satu field 'schedule'
      schedules = {};
      // Misalnya jika hanya ada satu jadwal umum, kita bisa mengasumsikan hari default
      // atau hanya jika formatnya berbeda
    }

    // Helper function to safely convert dynamic value to bool?
    bool? getBoolValue(dynamic value) {
      if (value == null) return null;
      if (value is bool) return value;
      if (value is int) return value != 0;
      if (value is String) return value.toLowerCase() == 'true';
      return false;
    }

    // Safely extract avatar, ensuring it's a string value
    dynamic avatarValue = json['profile_image'] ?? json['avatar'];
    String? avatarString;
    if (avatarValue is String) {
      avatarString = avatarValue;
    } else if (avatarValue != null) {
      // If it's not a string but not null, convert to string
      avatarString = avatarValue.toString();
    }

    // Safely extract name, handling both possible field names
    dynamic nameValue = json['name'] ?? json['full_name'];
    String? nameString;
    if (nameValue is String) {
      nameString = nameValue;
    } else if (nameValue != null) {
      nameString = nameValue.toString();
    }

    // Safely extract email
    dynamic emailValue = json['email'];
    String? emailString;
    if (emailValue is String) {
      emailString = emailValue;
    } else if (emailValue != null) {
      emailString = emailValue.toString();
    }

    // Safely extract role
    dynamic roleValue = json['role'];
    String? roleString;
    if (roleValue is String) {
      roleString = roleValue;
    } else if (roleValue != null) {
      roleString = roleValue.toString();
    }

    return User(
      id:
          json['id'] ??
          json['user_id'], // Handle both possible field names for user ID
      name: nameString,
      email: emailString,
      specialization:
          json['specialization'] ??
          json['specialist'] ??
          'Spesialis', // Use default 'Spesialis' instead of email as fallback
      role: roleString,
      avatar: avatarString, // Safely handled string value
      isOnline:
          getBoolValue(json['is_online']) ??
          getBoolValue(json['isOnline']) ??
          false,
      schedules: schedules,
      hasActiveConsultation: json['has_active_consultation'],
      consultationId: json['consultation_id'],
      consultationStatus: json['consultation_status'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'specialization': specialization,
      'role': role,
      'avatar': avatar,
      'is_online': isOnline,
      'schedules': schedules?.map(
        (day, daySchedules) =>
            MapEntry(day, daySchedules.map((s) => s.toJson()).toList()),
      ),
      'has_active_consultation': hasActiveConsultation,
      'consultation_id': consultationId,
      'consultation_status': consultationStatus,
    };
  }
}
