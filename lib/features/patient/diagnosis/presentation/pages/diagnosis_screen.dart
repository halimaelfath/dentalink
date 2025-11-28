import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../../diagnosis/data/services/gemini_service.dart';
import 'diagnosis_result_screen.dart';

// Conditional import untuk File (hanya untuk non-web)
import 'dart:io' as io if (dart.library.html) 'package:flutter/foundation.dart';

class DiagnosisScreen extends StatefulWidget {
  const DiagnosisScreen({super.key});

  @override
  State<DiagnosisScreen> createState() => _DiagnosisScreenState();
}

class _DiagnosisScreenState extends State<DiagnosisScreen> {
  final ImagePicker _picker = ImagePicker();
  dynamic _selectedImage; // File untuk mobile, null untuk web
  Uint8List? _selectedImageBytes;
  bool _isLoading = false;
  DateTime? _lastDiagnosisTime; // Untuk mencegah multiple requests dalam waktu singkat

  // Helper untuk membuat File (hanya untuk non-web)
  dynamic _createFile(String path) {
    if (kIsWeb) return null;
    return io.File(path);
  }

  // Daftar gejala umum sakit gigi
  final Map<String, bool> _symptoms = {
    'Sakit gigi berdenyut': false,
    'Gigi sensitif': false,
    'Gusi bengkak atau merah': false,
    'Gigi berlubang terlihat': false,
    'Bau mulut tidak sedap': false,
    'Gigi goyang': false,
    'Nyeri saat mengunyah': false,
    'Gigi berubah warna': false,
    'Gusi berdarah': false,
    'Sariawan di mulut': false,
    'Rahang terasa sakit': false,
    'Gigi retak atau patah': false,
  };

  // Method untuk pick gambar dari gallery
  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        if (kIsWeb) {
          // Untuk web, simpan bytes
          final bytes = await image.readAsBytes();
          setState(() {
            _selectedImageBytes = bytes;
            _selectedImage = null;
          });
        } else {
          // Untuk mobile, simpan File
          setState(() {
            _selectedImage = _createFile(image.path);
            _selectedImageBytes = null;
          });
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error mengambil gambar: $e')));
    }
  }

  // Method untuk ambil foto langsung dari kamera
  Future<void> _takePhotoFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        if (kIsWeb) {
          // Untuk web, simpan bytes
          final bytes = await image.readAsBytes();
          setState(() {
            _selectedImageBytes = bytes;
            _selectedImage = null;
          });
        } else {
          // Untuk mobile, simpan File
          setState(() {
            _selectedImage = _createFile(image.path);
            _selectedImageBytes = null;
          });
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error mengambil foto: $e')));
    }
  }

  // Method untuk melakukan diagnosa
  Future<void> _performDiagnosis() async {
    // Prevent multiple requests dalam waktu singkat (debouncing)
    if (_isLoading) return;
    
    final now = DateTime.now();
    if (_lastDiagnosisTime != null) {
      final timeSinceLastRequest = now.difference(_lastDiagnosisTime!);
      if (timeSinceLastRequest.inSeconds < 5) {
        // Jika request terakhir kurang dari 5 detik yang lalu, abaikan
        final waitTime = 5 - timeSinceLastRequest.inSeconds;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tunggu $waitTime detik lagi sebelum melakukan diagnosa lagi'),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 2),
          ),
        );
        return;
      }
    }
    _lastDiagnosisTime = now;

    // Cek apakah ada gambar atau gejala yang dipilih
    List<String> selectedSymptoms = _symptoms.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key)
        .toList();

    if (_selectedImage == null &&
        _selectedImageBytes == null &&
        selectedSymptoms.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Silakan upload gambar atau pilih gejala terlebih dahulu',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await GeminiService.diagnoseFromImage(
        kIsWeb ? _selectedImageBytes : _selectedImage,
        selectedSymptoms,
      );

      setState(() {
        _isLoading = false;
      });

      // Navigate ke halaman hasil
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DiagnosisResultScreen(diagnosisResult: result),
        ),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            // Header dengan background biru dan dot pattern (di belakang)
            _buildHeader(),
            // Body content
            Column(
              children: [
                // Spacer untuk header
                SizedBox(height: 170),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(
                      left: 20.0,
                      right: 20.0,
                      bottom: 20.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Spacer untuk container upload yang overlap
                        SizedBox(height: 120),
                        // Container Pilih Gejala Dialami
                        _buildSymptomsContainer(),

                        const SizedBox(height: 20),

                        // Tombol Diagnosa di paling bawah
                        _buildDiagnosisButton(),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            // Container Upload Foto Gigi di depan (overlap dengan header)
            Positioned(
              top: 90, // Posisi di bawah teks "Denta AI"
              left: 20,
              right: 20,
              child: _buildImageUploadContainer(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 188,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2158A1), Color(0xFF4DAFFF)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(25),
          bottomRight: Radius.circular(25),
        ),
      ),
      child: Stack(
        children: [
          // Dot pattern overlay
          Positioned.fill(child: CustomPaint(painter: DotPatternPainter())),
          // Header content
          Row(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 24,
                ),
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(width: 8),
              Text(
                "Denta AI",
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImageUploadContainer() {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: _buildImageUploadSection(),
    );
  }

  Widget _buildImageUploadSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Upload Foto Gigi',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2158A1),
          ),
        ),
        const SizedBox(height: 12),
        if (_selectedImage == null && _selectedImageBytes == null)
          Row(
            children: [
              Expanded(
                child: _buildImageUploadButton(
                  icon: Icons.photo_library,
                  label: 'Galeri',
                  onTap: _pickImageFromGallery,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildImageUploadButton(
                  icon: Icons.camera_alt,
                  label: 'Kamera',
                  onTap: _takePhotoFromCamera,
                ),
              ),
            ],
          ),
        if (_selectedImage != null || _selectedImageBytes != null)
          Stack(
            children: [
              Container(
                width: double.infinity,
                height: 100,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!, width: 1),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: kIsWeb && _selectedImageBytes != null
                      ? Image.memory(_selectedImageBytes!, fit: BoxFit.cover)
                      : !kIsWeb && _selectedImage != null
                      ? Image.file(_selectedImage, fit: BoxFit.cover)
                      : const SizedBox(),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedImage = null;
                      _selectedImageBytes = null;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildImageUploadButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFE3F2FD), // Light blue background
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF2158A1), width: 0.3),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF2158A1), size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF2158A1),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSymptomsContainer() {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: _buildSymptomsSection(),
    );
  }

  Widget _buildSymptomsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pilih Gejala Dialami',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2158A1),
          ),
        ),
        const SizedBox(height: 12),
        Column(
          children: _symptoms.entries.map((entry) {
            final isSelected = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                onTap: () {
                  setState(() {
                    _symptoms[entry.key] = !_symptoms[entry.key]!;
                  });
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? const LinearGradient(
                            colors: [Color(0xFF0062E4), Color(0xFF4DAFFF)],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          )
                        : null,
                    color: isSelected ? null : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF0062E4)
                          : const Color(0xFFBBDEFB),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    entry.key,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFF2158A1),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDiagnosisButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: InkWell(
        onTap: _isLoading ? null : _performDiagnosis,
        borderRadius: BorderRadius.circular(12),
        child: Opacity(
          opacity: _isLoading ? 0.5 : 1.0,
          child: Container(
            decoration: BoxDecoration(
              gradient: _isLoading
                  ? null
                  : const LinearGradient(
                      colors: [Color(0xFF0062E4), Color(0xFF4DAFFF)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
              color: _isLoading ? Colors.grey[400] : null,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_isLoading) ...[
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Text(
                    _isLoading ? 'Menganalisis Gigi' : 'Lakukan Diagnosa',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Custom painter untuk dot pattern di header
class DotPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..style = PaintingStyle.fill;

    const double radius = 1.5;
    const int horizontalDots = 17;
    const int verticalDots = 6;

    // Hitung jarak antar titik
    // 17 titik horizontal berarti ada 16 interval
    // 6 titik vertikal berarti ada 5 interval
    final double horizontalSpacing = size.width / (horizontalDots - 1);
    final double verticalSpacing = size.height / (verticalDots - 1);

    // Gambar titik
    for (int i = 0; i < horizontalDots; i++) {
      for (int j = 0; j < verticalDots; j++) {
        final double x = i * horizontalSpacing;
        final double y = j * verticalSpacing;
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
