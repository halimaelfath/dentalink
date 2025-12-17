import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dentalink/core/constants/colors.dart';
import 'package:dentalink/core/models/consultation.dart';
import 'package:dentalink/core/services/consultation_service.dart';
import 'package:dentalink/core/services/api_service.dart'; // Import ApiService untuk ApiException
import 'package:dentalink/features/patient/reviews/presentation/pages/review_success_screen.dart';
import 'package:dentalink/core/services/consultation_session_service.dart'; 

class ReviewDokterPage extends StatefulWidget {
  final int? doctorId;
  final String? doctorName;
  final String? doctorSpecialization;
  final String? doctorAvatar;
  final int? consultationId; // Tambahkan parameter consultationId

  const ReviewDokterPage({
    super.key,
    this.doctorId,
    this.doctorName,
    this.doctorSpecialization,
    this.doctorAvatar,
    this.consultationId, // Tambahkan parameter ke konstruktor
  });

  @override
  State<ReviewDokterPage> createState() => _ReviewDokterPageState();
}

class _ReviewDokterPageState extends State<ReviewDokterPage> {
  // State untuk checkbox
  final List<bool> _selectedOptions = [true, false, false, false, false];

  // State untuk rating bintang
  int _rating = 0;

  final TextEditingController _reviewController = TextEditingController();
  bool _isLoading = false;

  final List<String> _criteria = [
    'Memberikan Respons yang Baik',
    'Memberikan Pelayanan yang Memuaskan',
    'Memberikan Diagnosis',
    'Bersikap Ramah',
    'Berperilaku Sopan dan Profesional',
  ];

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.darkBlue, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Penilaian',
          style: GoogleFonts.poppins(
            color: AppColors.darkBlue,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- KOTAK UTAMA DENGAN BORDER BIRU ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.lightBlue, width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Info Dokter
                  Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.grey[300],
                        ),
                        child: ClipOval(
                          child: widget.doctorAvatar != null && widget.doctorAvatar!.isNotEmpty
                              ? Image.network(
                                  widget.doctorAvatar!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.person, color: Colors.grey),
                                )
                              : Image.asset(
                                  'assets/images/ava.jpg',
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.person, color: Colors.grey),
                                ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        widget.doctorName ?? 'Dokter',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkBlue,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  const Divider(height: 1, color: Colors.grey),
                  const SizedBox(height: 16),

                  // 2. Checklist Kriteria
                  Text(
                    'Dokter ini telah :',
                    style: GoogleFonts.instrumentSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  ...List.generate(_criteria.length, (index) {
                    return _buildCustomCheckbox(index, _criteria[index]);
                  }),

                  const SizedBox(height: 16),
                  const Divider(height: 1, color: Colors.grey), 
                  const SizedBox(height: 16),

                  // 3. Rating Bintang (GRADIENT COLOR)
                  Text(
                    'Berikan Penilaian anda :',
                    style: GoogleFonts.instrumentSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround, 
                    children: List.generate(5, (index) {
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _rating = index + 1;
                          });
                        },
                        // --- BAGIAN GRADIENT BINTANG ---
                        child: ShaderMask(
                          shaderCallback: (Rect bounds) {
                            // Jika bintang aktif (terpilih), beri gradient. 
                            // Jika tidak, beri warna abu-abu (tanpa gradient).
                            if (index < _rating) {
                              return const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [AppColors.darkBlue, AppColors.lightBlue],
                              ).createShader(bounds);
                            } else {
                              // Shader dummy transparan jika tidak aktif (karena warna diatur di icon bawah)
                              // TAPI: ShaderMask akan menimpa warna icon.
                              // Solusi: Return gradient abu-abu untuk bintang kosong
                              return const LinearGradient(
                                colors: [Colors.grey, Colors.grey],
                              ).createShader(bounds);
                            }
                          },
                          blendMode: BlendMode.srcIn,
                          child: Icon(
                            index < _rating ? Icons.star : Icons.star_border,
                            size: 40,
                            color: Colors.white, // Warna dasar (tidak penting karena tertutup shader)
                          ),
                        ),
                        // -------------------------------
                      );
                    }),
                  ),
                  
                  const SizedBox(height: 24),

                  // 4. Text Field Ulasan
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F8F8),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade400),
                    ),
                    child: TextField(
                      controller: _reviewController,
                      maxLines: 5,
                      style: GoogleFonts.instrumentSans(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: '(Opsional) Tuliskan Ulasan...',
                        hintStyle: GoogleFonts.instrumentSans(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.all(16),
                      ),
                    ),
                  ),
                  
                   const SizedBox(height: 8),
                ],
              ),
            ),
            
            const SizedBox(height: 30),

            // --- TOMBOL KIRIM ---
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitReview,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isLoading ? Colors.grey : AppColors.accentBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: _isLoading
                  ? CircularProgressIndicator(color: Colors.white)
                  : Text(
                      'Kirim Ulasan',
                      style: GoogleFonts.instrumentSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomCheckbox(int index, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedOptions[index] = !_selectedOptions[index];
          });
        },
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 24,
              height: 24,
              margin: const EdgeInsets.only(top: 2),
              decoration: BoxDecoration(
                color: _selectedOptions[index] ? AppColors.darkBlue : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: _selectedOptions[index] ? AppColors.darkBlue : Colors.grey.shade500,
                  width: 1.5,
                ),
              ),
              child: _selectedOptions[index]
                  ? const Icon(Icons.check, size: 18, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: GoogleFonts.instrumentSans(
                  fontSize: 14,
                  color: Colors.black87,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Fungsi untuk submit review ke API
  Future<void> _submitReview() async {
    if (_rating == 0) {
      _showErrorDialog('Silakan berikan penilaian terlebih dahulu');
      return;
    }

    if (_rating < 1 || _rating > 5) {
      _showErrorDialog('Rating harus antara 1-5 bintang');
      setState(() {
        _isLoading = false;
      });
      return;
    }

    // Cek apakah konsultasi sudah direview sebelumnya
    setState(() {
      _isLoading = true;
    });

    try {
      // Coba dapatkan consultation ID dari berbagai sumber
      int? consultationId = widget.consultationId;
      if (consultationId == null) {
        // Jika tidak ada di parameter, coba dari sesi aktif
        consultationId = await ConsultationSessionService.getCurrentActiveConsultationId();
      }

      if (consultationId == null) {
        // Jika tidak ditemukan dari parameter atau sesi aktif,
        // coba dapatkan ID dari riwayat konsultasi pasien
        try {
          final consultationService = ConsultationService();
          final consultations = await consultationService.getPatientConsultations();

          if (consultations.isEmpty) {
            _showErrorDialog('Tidak ada konsultasi yang ditemukan dalam riwayat Anda.');
            setState(() {
              _isLoading = false;
            });
            return;
          }

          // Ambil konsultasi terbaru yang belum direview (jika ada)
          Consultation? latestUnreviewed;
          try {
            latestUnreviewed = consultations.firstWhere(
              (c) => c.rating == null && c.status == 'closed',
            );
          } catch (e) {
            // Jika tidak ada konsultasi yang belum direview, cari yang sudah ditutup
            try {
              latestUnreviewed = consultations.firstWhere(
                (c) => c.status == 'closed',
              );
            } catch (e) {
              // Jika tetap tidak ada, biarkan null
              latestUnreviewed = null;
            }
          }

          if (latestUnreviewed?.consultationId != null) {
            consultationId = latestUnreviewed!.consultationId;
          }
        } catch (e) {
          // Jika gagal mendapatkan dari riwayat, log error dan tampilkan pesan
          print('Error fetching consultations: $e');
          _showErrorDialog('Gagal mengambil riwayat konsultasi. Silakan coba lagi nanti.');
          setState(() {
            _isLoading = false;
          });
          return;
        }

        if (consultationId == null) {
          _showErrorDialog('Tidak ada konsultasi yang sesuai ditemukan dalam riwayat Anda.');
          setState(() {
            _isLoading = false;
          });
          return;
        }
      }

      final consultationService = ConsultationService();

      // Cek apakah konsultasi sudah memiliki review
      bool isAlreadyReviewed = false;
      try {
        isAlreadyReviewed = await consultationService.isConsultationReviewed(
          consultationId: consultationId,
        );
      } catch (e) {
        // Jika gagal mengecek status review, tetap lanjutkan tapi beri peringatan
        print('Gagal mengecek status review: $e');
      }

      if (isAlreadyReviewed) {
        if (mounted) {
          _showErrorDialog('Anda sudah memberikan review untuk konsultasi ini sebelumnya.');
        }
        setState(() {
          _isLoading = false;
        });
        return;
      }

      // Lakukan API call ke backend dengan menggunakan consultationId
      await consultationService.rateConsultation(
        consultationId: consultationId,
        rating: _rating,
        review: _reviewController.text.trim().isNotEmpty ? _reviewController.text.trim() : null,
      );

      // Jika berhasil, arahkan ke halaman sukses
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const ReviewBerhasilPage(),
          ),
        );
      }
    } catch (e) {
      // Tampilkan pesan error yang lebih spesifik
      String errorMessage = 'Gagal mengirim review. Silakan coba lagi.';

      // Jika error adalah ApiException, ambil pesan dari server
      if (e is ApiException) {
        errorMessage = 'Gagal mengirim review: ${e.message}';
      } else if (e is String) {
        errorMessage = e;
      } else if (e.toString().contains('404')) {
        errorMessage = 'Konsultasi tidak ditemukan. Silakan periksa kembali.';
      } else if (e.toString().contains('403')) {
        errorMessage = 'Anda tidak memiliki izin untuk memberikan review pada konsultasi ini.';
      } else if (e.toString().contains('400')) {
        errorMessage = 'Data review tidak valid. Pastikan rating antara 1-5.';
      }

      _showErrorDialog(errorMessage);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Fungsi untuk menampilkan dialog error
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        backgroundColor: Colors.white,
        contentPadding: const EdgeInsets.fromLTRB(20, 20, 20, 15),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Color(0xFFFFE6E6),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline,
                size: 40,
                color: Color(0xFFD32F2F),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Gagal Mengirim Review',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            SizedBox(height: 15),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2158A1),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 45),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
                elevation: 0,
              ),
              child: Text(
                "OK",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}