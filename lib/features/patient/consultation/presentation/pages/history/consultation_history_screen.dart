import 'package:flutter/material.dart';
// Sesuaikan import ini jika Anda menggunakan struktur file yang berbeda
import 'consultation_history_detail_screen.dart';

class ConsultationHistoryScreen extends StatefulWidget {
  const ConsultationHistoryScreen({Key? key}) : super(key: key);

  @override
  State<ConsultationHistoryScreen> createState() =>
      _ConsultationHistoryScreenState();
}

// --- Data Model ---
class ConsultationHistory {
  final String doctorName;
  final String specialty;
  final DateTime date;
  final String imageUrl;

  ConsultationHistory({
    required this.doctorName,
    required this.specialty,
    required this.date,
    required this.imageUrl,
  });
}
// ------------------

class _ConsultationHistoryScreenState extends State<ConsultationHistoryScreen> {
  String selectedSort = 'Tanggal terbaru';
  String searchQuery = '';
  // Data dummy
  List<ConsultationHistory> allConsultations = [
    ConsultationHistory(
      doctorName: 'dr. Bagas Sumanto',
      specialty: 'Spesialis Konservasi Gigi',
      date: DateTime(2025, 10, 25),
      imageUrl: 'https://picsum.photos/seed/img1/200',
    ),
    ConsultationHistory(
      doctorName: 'dr. Anisa Putri',
      specialty: 'Spesialis Konservasi Gigi',
      date: DateTime(2025, 10, 24),
      imageUrl: 'https://picsum.photos/seed/img2/200',
    ),
    ConsultationHistory(
      doctorName: 'dr. Bagas Sumanto',
      specialty: 'Spesialis Konservasi Gigi',
      date: DateTime(2025, 10, 23),
      imageUrl: 'https://picsum.photos/seed/img1/200',
    ),
    ConsultationHistory(
      doctorName: 'dr. Anisa Putri',
      specialty: 'Spesialis Konservasi Gigi',
      date: DateTime(2025, 10, 22),
      imageUrl: 'https://picsum.photos/seed/img2/200',
    ),
    ConsultationHistory(
      doctorName: 'dr. Budi Santoso',
      specialty: 'Spesialis Ortodonti',
      date: DateTime(2025, 10, 20),
      imageUrl: 'https://picsum.photos/seed/img1/200',
    ),
    ConsultationHistory(
      doctorName: 'dr. Citra Dewi',
      specialty: 'Spesialis Bedah Mulut',
      date: DateTime(2025, 10, 19),
      imageUrl: 'https://picsum.photos/seed/img2/200',
    ),
  ];

  List<ConsultationHistory> get filteredConsultations {
    List<ConsultationHistory> list = allConsultations.where((consultation) {
      final query = searchQuery.toLowerCase();
      final name = consultation.doctorName.toLowerCase();
      final specialty = consultation.specialty.toLowerCase();
      return name.contains(query) || specialty.contains(query);
    }).toList();

    _sortConsultations(list);
    return list;
  }

  void _sortConsultations(List<ConsultationHistory> listToSort) {
    switch (selectedSort) {
      case 'Tanggal terbaru':
        listToSort.sort((a, b) => b.date.compareTo(a.date));
        break;
      case 'Tanggal terlama':
        listToSort.sort((a, b) => a.date.compareTo(b.date));
        break;
      case 'Nama dokter A → Z':
        listToSort.sort((a, b) => a.doctorName.compareTo(b.doctorName));
        break;
      case 'Nama dokter Z → A':
        listToSort.sort((a, b) => b.doctorName.compareTo(a.doctorName));
        break;
    }
  }

  void _showSortBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'SORT BY',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 20),
              _buildSortOption('Tanggal terbaru'),
              _buildSortOption('Tanggal terlama'),
              _buildSortOption('Nama dokter A → Z'),
              _buildSortOption('Nama dokter Z → A'),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSortOption(String option) {
    return RadioListTile<String>(
      title: Text(option, style: const TextStyle(fontSize: 15)),
      value: option,
      groupValue: selectedSort,
      onChanged: (value) {
        setState(() {
          selectedSort = value!;
        });
        Navigator.pop(context);
      },
      activeColor: const Color(0xFF4DAFFF),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                        color: Color(0xFF4DAFFF),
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
                      color: Color(0xFF4DAFFF),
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
                        return ConsultationCard(
                          consultation: listToShow[index],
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

class ConsultationCard extends StatelessWidget {
  final ConsultationHistory consultation;

  const ConsultationCard({Key? key, required this.consultation})
    : super(key: key);

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // --- NAVIGASI KE DETAIL SCREEN BARU ---
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ConsultationHistoryDetailScreen(
              doctorName: consultation.doctorName,
              doctorImage: consultation.imageUrl,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        width: 352,
        height: 88,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
              spreadRadius: 1,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Doctor Avatar
              Container(
                width: 55,
                height: 55,
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F2FD),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    consultation.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.person,
                        size: 35,
                        color: Color(0xFF4DAFFF),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 15),
              // Doctor Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      consultation.doctorName,
                      style: const TextStyle(
                        fontFamily: 'Instrument Sans',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF000000),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      consultation.specialty,
                      style: const TextStyle(
                        fontFamily: 'Istok Web',
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF000000),
                      ),
                    ),
                  ],
                ),
              ),
              // Date
              Text(
                _formatDate(consultation.date),
                style: TextStyle(
                  fontFamily: 'Instrument Sans',
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF000000).withOpacity(0.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
