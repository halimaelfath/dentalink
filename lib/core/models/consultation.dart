// ignore_for_file: library_prefixes
import 'package:dentalink/core/models/user.dart' as UserModel;

class Consultation {
  final int? consultationId;
  final int? patientId;
  final int? doctorId;
  final String? type;
  final String? initialDiagnosis;
  final String? status;
  final String? createdAt;
  final String? updatedAt;
  final int? rating;
  final String? review;
  final String? reviewedAt;
  final Patient? patient;
  final Doctor? doctor;

  Consultation({
    this.consultationId,
    this.patientId,
    this.doctorId,
    this.type,
    this.initialDiagnosis,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.rating,
    this.review,
    this.reviewedAt,
    this.patient,
    this.doctor,
  });

  factory Consultation.fromJson(Map<String, dynamic> json) {
    return Consultation(
      consultationId: json['consultation_id'],
      patientId: json['patient_id'],
      doctorId: json['doctor_id'],
      type: json['type'],
      initialDiagnosis: json['initial_diagnosis'],
      status: json['status'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      rating: json['rating'],
      review: json['review'],
      reviewedAt: json['reviewed_at'],
      patient: json['patient'] != null ? Patient.fromJson(json['patient']) : null,
      doctor: json['doctor'] != null ? Doctor.fromJson(json['doctor']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'consultation_id': consultationId,
      'patient_id': patientId,
      'doctor_id': doctorId,
      'type': type,
      'initial_diagnosis': initialDiagnosis,
      'status': status,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'rating': rating,
      'review': review,
      'reviewed_at': reviewedAt,
      'patient': patient?.toJson(),
      'doctor': doctor?.toJson(),
    };
  }
}

class Patient {
  final int? patientId;
  final int? userId;
  final String? birthDate; // Tambahkan field birthDate
  final String? gender;
  final String? address;
  final String? medicalRecordNo;
  final int? points;
  final UserModel.User? user;

  Patient({
    this.patientId,
    this.userId,
    this.birthDate,
    this.gender,
    this.address,
    this.medicalRecordNo,
    this.points,
    this.user,
  });

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      patientId: json['patient_id'],
      userId: json['user_id'],
      birthDate: json['birth_date'], // Ambil birth_date dari response API
      gender: json['gender'],
      address: json['address'],
      medicalRecordNo: json['medical_record_no'],
      points: json['points'],
      user: json['user'] != null ? UserModel.User.fromJson(json['user']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'patient_id': patientId,
      'user_id': userId,
      'birth_date': birthDate, // Sertakan birth_date dalam serialisasi
      'gender': gender,
      'address': address,
      'medical_record_no': medicalRecordNo,
      'points': points,
      'user': user?.toJson(),
    };
  }
}

class Doctor {
  final int? doctorId;
  final int? userId;
  final UserModel.User? user;

  Doctor({
    this.doctorId,
    this.userId,
    this.user,
  });

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      doctorId: json['doctor_id'],
      userId: json['user_id'],
      user: json['user'] != null ? UserModel.User.fromJson(json['user']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'doctor_id': doctorId,
      'user_id': userId,
      'user': user?.toJson(),
    };
  }
}