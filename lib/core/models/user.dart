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

  User({
    this.id,
    this.name,
    this.email,
    this.specialization,
    this.role,
    this.avatar,
    this.isOnline,
    this.schedules,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    Map<String, List<Schedule>>? schedules;

    // Cek apakah ada informasi jadwal dalam response
    if (json.containsKey('schedules') && json['schedules'] != null) {
      schedules = {};
      for (final day in json['schedules'].keys) {
        final daySchedules = json['schedules'][day] as List;
        schedules[day] = daySchedules.map((schedule) => Schedule.fromJson(schedule)).toList();
      }
    } else if (json.containsKey('schedule') && json['schedule'] != null) {
      // Alternatif format jika hanya ada satu field 'schedule'
      final scheduleList = json['schedule'] as List;
      schedules = {};
      // Misalnya jika hanya ada satu jadwal umum, kita bisa mengasumsikan hari default
      // atau hanya jika formatnya berbeda
    }

    return User(
      id: json['id'],
      name: json['name'] ?? json['full_name'], // Handle both possible field names
      email: json['email'],
      specialization: json['specialization'] ?? json['specialist'] ?? 'Spesialis', // Use default 'Spesialis' instead of email as fallback
      role: json['role'],
      avatar: json['profile_image'] ?? json['avatar'], // Use profile_image if available, else avatar
      isOnline: json['is_online'] ?? json['isOnline'] ?? false,
      schedules: schedules,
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
      'schedules': schedules?.map((day, daySchedules) => MapEntry(day, daySchedules.map((s) => s.toJson()).toList())),
    };
  }
}