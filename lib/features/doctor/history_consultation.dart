import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dentalink/core/models/user.dart';
import 'package:dentalink/core/models/consultation.dart' as ConsultationModel;
import 'package:dentalink/core/services/consultation_session_service.dart';
import 'package:dentalink/core/services/chat_service.dart';
import 'chat.dart'; // Import chat screen untuk navigasi

class HistoryConsultationScreen extends StatefulWidget {
  const HistoryConsultationScreen({super.key});

  @override
  State<HistoryConsultationScreen> createState() => _HistoryConsultationScreenState();
}

class _HistoryConsultationScreenState extends State<HistoryConsultationScreen> {
  List<ConsultationModel.Consultation> _endedConsultations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEndedConsultations();
  }

  Future<void> _loadEndedConsultations() async {
    try {
      // Ambil konsultasi yang diakhiri dari backend
      final consultations = await ChatService.getEndedConsultations();

      setState(() {
        _endedConsultations = consultations;
        _isLoading = false;
      });
    } catch (e) {
      print('Gagal memuat riwayat konsultasi: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text(
          'Riwayat Konsultasi',
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _endedConsultations.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.history,
                        size: 80,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Belum ada riwayat konsultasi',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () async {
                    await _loadEndedConsultations();
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _endedConsultations.length,
                    itemBuilder: (context, index) {
                      final consultation = _endedConsultations[index];
                      return _buildConsultationCard(consultation);
                    },
                  ),
                ),
    );
  }

  Widget _buildConsultationCard(ConsultationModel.Consultation consultation) {
    final patient = consultation.patient?.user;
    final patientId = patient?.id;
    final patientName = patient?.name ?? 'Pasien';
    final createdAt = consultation.createdAt != null
        ? DateTime.tryParse(consultation.createdAt!) ?? DateTime.now()
        : DateTime.now();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          // Untuk konsultasi yang diakhiri, dokter bisa memulai konsultasi baru dengan pasien yang sama
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChatScreen(
                doctorId: patientId,
                doctorName: patientName,
              ),
            ),
          );
        },
        child: Row(
          children: [
            // Avatar placeholder
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: const Color(0xFF84BCEA),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Icon(
                Icons.person,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          patientName,
                          style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        "${createdAt.day}/${createdAt.month}/${createdAt.year}",
                        style: GoogleFonts.instrumentSans(
                            fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Konsultasi telah diakhiri',
                        style: GoogleFonts.instrumentSans(
                            fontSize: 14, color: Colors.grey),
                      ),
                      // Status konsultasi - menunjukkan bahwa konsultasi sudah diakhiri
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          consultation.status?.toUpperCase() ?? 'SELESAI',
                          style: GoogleFonts.instrumentSans(
                              fontSize: 12,
                              color: Colors.grey[700],
                              fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}