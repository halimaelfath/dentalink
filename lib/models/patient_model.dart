import 'user_model.dart';

class PatientModel {
  final int? patientId;
  final int? userId;
  final String? birthDate;
  final String? gender;
  final String? address;
  final int? points;
  final User? user;

  PatientModel({
    this.patientId,
    this.userId,
    this.birthDate,
    this.gender,
    this.address,
    this.points,
    this.user,
  });

  factory PatientModel.fromJson(Map<String, dynamic> json) {
    return PatientModel(
      patientId: json['patient_id'],
      userId: json['user_id'],
      birthDate: json['birth_date'],
      gender: json['gender'],
      address: json['address'],
      points: json['points'],
      user: json['user'] != null ? User.fromJson(json['user']) : null,
    );
  }
}
