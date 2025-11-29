import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class ConsultationSessionService {
  static const String _activeSessionsKey = 'active_consultation_sessions';
  static const String _endedSessionsKey = 'ended_consultation_sessions';

  // Tambahkan pasien ke session aktif
  static Future<void> addActiveSession(int patientId, String patientName) async {
    final prefs = await SharedPreferences.getInstance();
    final sessionsJson = prefs.getString(_activeSessionsKey) ?? '{}';
    final Map<String, dynamic> sessions = json.decode(sessionsJson);

    sessions[patientId.toString()] = {
      'id': patientId,
      'name': patientName,
      'started_at': DateTime.now().toIso8601String(),
    };

    await prefs.setString(_activeSessionsKey, json.encode(sessions));
  }

  // Hapus pasien dari session aktif (ketika dokter menutup session)
  static Future<void> removeActiveSession(int patientId) async {
    final prefs = await SharedPreferences.getInstance();
    final sessionsJson = prefs.getString(_activeSessionsKey) ?? '{}';
    final Map<String, dynamic> sessions = json.decode(sessionsJson);

    sessions.remove(patientId.toString());

    await prefs.setString(_activeSessionsKey, json.encode(sessions));
  }

  // Tambahkan pasien ke session yang sudah diakhiri
  static Future<void> addEndedSession(int patientId, String patientName) async {
    final prefs = await SharedPreferences.getInstance();
    final sessionsJson = prefs.getString(_endedSessionsKey) ?? '{}';
    final Map<String, dynamic> sessions = json.decode(sessionsJson);

    sessions[patientId.toString()] = {
      'id': patientId,
      'name': patientName,
      'ended_at': DateTime.now().toIso8601String(),
    };

    await prefs.setString(_endedSessionsKey, json.encode(sessions));
  }

  // Dapatkan semua session aktif
  static Future<List<Map<String, dynamic>>> getActiveSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final sessionsJson = prefs.getString(_activeSessionsKey) ?? '{}';
    final Map<String, dynamic> sessions = json.decode(sessionsJson);

    return sessions.values.map((session) => session as Map<String, dynamic>).toList();
  }

  // Dapatkan semua session yang sudah diakhiri
  static Future<List<Map<String, dynamic>>> getEndedSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final sessionsJson = prefs.getString(_endedSessionsKey) ?? '{}';
    final Map<String, dynamic> sessions = json.decode(sessionsJson);

    return sessions.values.map((session) => session as Map<String, dynamic>).toList();
  }

  // Periksa apakah pasien dalam session aktif
  static Future<bool> isActiveSession(int patientId) async {
    final prefs = await SharedPreferences.getInstance();
    final sessionsJson = prefs.getString(_activeSessionsKey) ?? '{}';
    final Map<String, dynamic> sessions = json.decode(sessionsJson);

    return sessions.containsKey(patientId.toString());
  }

  // Reset semua session (misalnya untuk testing)
  static Future<void> clearAllSessions() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_activeSessionsKey);
    await prefs.remove(_endedSessionsKey);
  }
}