import 'package:flutter/material.dart';
import 'package:dentalink/core/services/chat_service.dart';
import 'consultation_detail_history_screen.dart'; // Import halaman detail riwayat

class ConsultationHistoryScreen extends StatefulWidget {
  const ConsultationHistoryScreen({super.key});

  @override
  State<ConsultationHistoryScreen> createState() =>
      _ConsultationHistoryScreenState();
}

class _ConsultationHistoryScreenState extends State<ConsultationHistoryScreen> {
  List<Map<String, dynamic>> consultationHistory = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadConsultationHistory();
  }

  Future<void> _loadConsultationHistory() async {
    try {
      // Ambil riwayat konsultasi dari backend
      final consultations =
          await ChatService.getEndedConsultations(); // Ambil semua konsultasi yang telah diakhiri

      setState(() {
        consultationHistory = consultations
            .map(
              (consultation) => {
                'doctor':
                    consultation.doctor?.user?.name ?? 'Dokter Tidak Dikenal',
                'specialty':
                    consultation.doctor?.user?.specialization ??
                    'Spesialisasi Tidak Diketahui',
                'date': consultation.updatedAt != null
                    ? '${DateTime.parse(consultation.updatedAt!).day}/${DateTime.parse(consultation.updatedAt!).month}/${DateTime.parse(consultation.updatedAt!).year}'
                    : 'Tanggal Tidak Diketahui',
                'avatar':
                    consultation.doctor?.user?.avatar ??
                    '', // Gunakan avatar dokter
                'consultation_id': consultation
                    .consultationId, // Simpan ID konsultasi untuk akses nanti
                'status': consultation.status,
              },
            )
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Gagal memuat riwayat konsultasi: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  String searchQuery = '';

  void _showSortBottomSheet() {
    // Placeholder untuk sort functionality
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: const Text('Sort options coming soon'),
        );
      },
    );
  }

  List<Map<String, dynamic>> get filteredConsultations {
    if (searchQuery.isEmpty) {
      return consultationHistory;
    }
    return consultationHistory.where((item) {
      final doctor = (item['doctor'] ?? '').toString().toLowerCase();
      final specialty = (item['specialty'] ?? '').toString().toLowerCase();
      final query = searchQuery.toLowerCase();
      return doctor.contains(query) || specialty.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final listToShow = filteredConsultations;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  // Back Button
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: const BoxDecoration(
                        color: Colors.transparent,
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios,
                        color: Color(0xFF2158A1),
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Title
                  const Text(
                    'Riwayat Konsultasi',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2158A1),
                    ),
                  ),
                ],
              ),
            ),

            // Search Bar and Filter
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Row(
                children: [
                  // Search Bar
                  Expanded(
                    child: Container(
                      height: 37,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFF4DAFFF),
                          width: 1,
                        ),
                      ),
                      child: TextField(
                        onChanged: (value) {
                          setState(() {
                            searchQuery = value;
                          });
                        },
                        style: const TextStyle(
                          fontFamily: 'Instrument Sans',
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Search',
                          hintStyle: TextStyle(
                            fontFamily: 'Instrument Sans',
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFFB3B3B3),
                          ),
                          prefixIcon: Icon(
                            Icons.search,
                            color: Color(0xFFB3B3B3),
                            size: 20,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.only(top: 11),
                          isDense: true,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Filter Button
                  GestureDetector(
                    onTap: _showSortBottomSheet,
                    child: Container(
                      width: 37,
                      height: 37,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE3F2FD),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 16,
                              height: 3,
                              decoration: BoxDecoration(
                                color: const Color(0xFF4285F4),
                                borderRadius: BorderRadius.circular(1.5),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Container(
                              width: 12,
                              height: 3,
                              decoration: BoxDecoration(
                                color: const Color(0xFF4285F4),
                                borderRadius: BorderRadius.circular(1.5),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Container(
                              width: 6,
                              height: 3,
                              decoration: BoxDecoration(
                                color: const Color(0xFF4285F4),
                                borderRadius: BorderRadius.circular(1.5),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // List of Consultations
            Expanded(
              child: listToShow.isEmpty
                  ? const Center(
                      child: Text(
                        'Tidak ada riwayat konsultasi yang sesuai',
                        style: TextStyle(
                          fontFamily: 'Instrument Sans',
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: listToShow.length,
                      itemBuilder: (context, index) {
                        final item = listToShow[index];
                        return Card(
                          color: Colors.white,
                          elevation: 2,
                          shadowColor: Colors.grey.withValues(alpha: 0.2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      ConsultationDetailHistoryScreen(
                                        consultation: {
                                          'doctor': item['doctor'],
                                          'specialty': item['specialty'],
                                          'date': item['date'],
                                          'avatar': item['avatar'] ?? '',
                                        },
                                        consultationId: item['consultation_id'],
                                      ),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(15),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.network(
                                      item['avatar'] ?? '',
                                      width: 50,
                                      height: 50,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                            return Container(
                                              width: 50,
                                              height: 50,
                                              decoration: BoxDecoration(
                                                color: Colors.grey[300],
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: Icon(
                                                Icons.person,
                                                color: Colors.grey[600],
                                              ),
                                            );
                                          },
                                    ),
                                  ),
                                  const SizedBox(width: 15),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              item['doctor'] ?? 'Dokter',
                                              style: const TextStyle(
                                                fontFamily: 'Instrument Sans',
                                                fontWeight: FontWeight.w600,
                                                fontSize: 16,
                                              ),
                                            ),
                                            Text(
                                              item['date'] ?? '',
                                              style: const TextStyle(
                                                fontFamily: 'Instrument Sans',
                                                fontWeight: FontWeight.w500,
                                                color: Colors.grey,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          item['specialty'] ?? 'Spesialis',
                                          style: const TextStyle(
                                            fontFamily: 'Istok Web',
                                            fontWeight: FontWeight.w400,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
