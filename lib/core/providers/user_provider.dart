import 'package:flutter/foundation.dart';
import 'package:dentalink/core/services/patient_service.dart';
import 'package:dentalink/models/patient_model.dart';

class UserProvider extends ChangeNotifier {
  final PatientService _patientService = PatientService();
  
  PatientModel? _patient;
  bool _isLoading = false;
  String? _error;

  PatientModel? get patient => _patient;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Mendapatkan data user (full name, email, photo)
  String get userName => _patient?.user?.fullName ?? 'Pengguna';
  String? get userProfileImage => _patient?.user?.profileImage;

  Future<void> fetchUserProfile() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _patientService.getPatientProfile();
      if (result != null) {
        _patient = result;
      } else {
        _error = "Gagal memuat data profil";
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Helper untuk clear data (misal saat logout)
  void clearUser() {
    _patient = null;
    notifyListeners();
  }
}
