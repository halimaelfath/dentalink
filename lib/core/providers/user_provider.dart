import 'package:flutter/foundation.dart';
import 'package:dentalink/core/services/patient_service.dart';
import 'package:dentalink/core/services/doctor_service.dart';
import 'package:dentalink/models/patient_model.dart';
import 'package:dentalink/core/models/doctor_model.dart';

class UserProvider extends ChangeNotifier {
  final PatientService _patientService = PatientService();
  final DoctorService _doctorService = DoctorService();

  PatientModel? _patient;
  DoctorModel? _doctor;
  
  bool _isLoading = false;
  String? _error;

  PatientModel? get patient => _patient;
  DoctorModel? get doctor => _doctor;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Helper untuk mengetahui apakah yang login dokter
  bool get isDoctor => _doctor != null;

  // Mendapatkan data user (ambil dari doctor jika ada, jika tidak ambil dari patient)
  String get userName {
    if (_doctor != null) return _doctor?.user?.fullName ?? 'Dokter';
    return _patient?.user?.fullName ?? 'Pengguna';
  }

  String? get userProfileImage {
    if (_doctor != null) return _doctor?.user?.profileImage;
    return _patient?.user?.profileImage;
  }

  // FETCH PATIENT
  Future<void> fetchUserProfile() async {
    _setLoading(true);
    try {
      final result = await _patientService.getPatientProfile();
      if (result != null) {
        _patient = result;
        _doctor = null; // Reset doctor jika yang login patient
      } else {
        _error = "Gagal memuat data profil pasien";
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  // FETCH DOCTOR
  Future<void> fetchDoctorProfile() async {
    _setLoading(true);
    try {
      final result = await _doctorService.getDoctorProfile();
      if (result != null) {
        _doctor = result;
        _patient = null; // Reset patient jika yang login doctor
      } else {
        _error = "Gagal memuat data profil dokter";
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

 void clearUser() {
    _patient = null;
    _doctor = null;
    _error = null;
    _isLoading = false;
    notifyListeners();
  }
}