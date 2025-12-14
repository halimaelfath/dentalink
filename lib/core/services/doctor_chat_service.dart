// ignore_for_file: library_prefixes
import 'package:flutter/foundation.dart';
import 'package:dentalink/core/services/chat_service.dart';
import 'package:dentalink/core/models/user.dart';
import 'package:dentalink/core/models/consultation.dart' as ConsultationModel;
import 'package:dentalink/core/models/message.dart';

class DoctorChatService {
  // Fungsi untuk memeriksa apakah pasien memiliki informasi yang lengkap
  static bool isPatientInfoComplete(User? patient) {
    return patient?.id != null && patient?.name != null;
  }

  // Fungsi untuk mendapatkan daftar pasien yang aman untuk ditampilkan
  static Future<List<User>> getSafePatientList() async {
    try {
      // Dapatkan daftar pasien dari endpoint standar
      List<ConsultationModel.Consultation> activeConsultations = await ChatService.getActiveConsultations();

      // Konversi ke format User yang aman
      List<User> safePatients = [];
      for (var consultation in activeConsultations) {
        if (consultation.patient?.user != null) {
          User user = User(
            id: consultation.patient!.user!.id,
            name: consultation.patient!.user!.name ?? 'Pasien',
            email: consultation.patient!.user!.email,
            avatar: consultation.patient!.user!.avatar,
            role: consultation.patient!.user!.role,
            isOnline: consultation.patient!.user!.isOnline,
            hasActiveConsultation: true,
            consultationId: consultation.consultationId,
            consultationStatus: consultation.status,
          );

          // Pastikan informasi penting tidak null
          if (isPatientInfoComplete(user)) {
            safePatients.add(user);
          }
        }
      }

      return safePatients;
    } catch (e) {
      debugPrint('Error getting safe patient list: $e');
      return [];
    }
  }

  // Fungsi untuk menginisialisasi koneksi dokter ke WebSocket
  static Future<void> initializeDoctorChat() async {
    try {
      await ChatService.initialize();
      debugPrint('Doctor chat service initialized successfully');
    } catch (e) {
      debugPrint('Error initializing doctor chat service: $e');
      rethrow;
    }
  }

  // Fungsi wrapper untuk membuka chat session dengan pengecekan keamanan
  static Future<void> openSafeChatSession(int? patientId, String? patientName) async {
    if (patientId == null) {
      throw Exception('Patient ID is required to open chat session');
    }

    patientName ??= 'Pasien';

    try {
      await ChatService.openChatSession(patientId, patientName);
    } catch (e) {
      debugPrint('Error opening chat session: $e');
      rethrow;
    }
  }

  // Fungsi wrapper untuk mendapatkan pesan dengan pengecekan keamanan
  static Future<List<Message>> getSafeMessages(int? patientId) async {
    if (patientId == null) {
      debugPrint('Patient ID is null, cannot fetch messages');
      return [];
    }

    try {
      return await ChatService.getCombinedMessages(patientId);
    } catch (e) {
      debugPrint('Error getting messages: $e');
      return [];
    }
  }
}