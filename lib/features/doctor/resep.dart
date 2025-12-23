import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// Import Service & Auth (Sesuaikan path import Anda)
import '../../../core/services/resep_service.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/chat_service.dart'; // Ganti path import
import '../../../core/constants/api_constants.dart';

class PrescriptionScreen extends StatefulWidget {
  final int? patientId;
  final String? patientName;
  final String? patientBirthDate; // 🔹 UBAH DARI patientAge KE patientBirthDate
  final int? consultationId;

  const PrescriptionScreen({
    super.key,
    this.patientId,
    this.patientName,
    this.patientBirthDate, // 🔹 Terima string tanggal (Format: YYYY-MM-DD)
    this.consultationId,
  });

  @override
  State<PrescriptionScreen> createState() => _PrescriptionScreenState();
}

class _PrescriptionScreenState extends State<PrescriptionScreen> {
  final ResepService _resepService = ResepService();
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  String? _doctorName;

  // Controllers
  final List<Map<String, TextEditingController>> _medicineControllers = [];
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _diagnosisController = TextEditingController();

  @override
  void initState() {
    super.initState();
    print("=== CEK DATA DI RESEP ===");
    print("1. Diterima ID Pasien: ${widget.patientId}");
    print("2. Diterima Tgl Lahir: ${widget.patientBirthDate}");
    print("=============================");
    _addMedicineRow();
    _loadDoctorInfo();
  }

  @override
  void dispose() {
    for (var row in _medicineControllers) {
      row['medication_name']?.dispose();
      row['dosage']?.dispose();
      row['frequency']?.dispose();
      row['duration']?.dispose();
    }
    _notesController.dispose();
    _diagnosisController.dispose();
    super.dispose();
  }

  // 🔹 FUNGSI BARU: MENGHITUNG UMUR
  String _calculateAge(String? birthDateString) {
    if (birthDateString == null || birthDateString.isEmpty) {
      return "-";
    }
    try {
      // Parsing string "1990-05-20" menjadi DateTime
      DateTime birthDate = DateTime.parse(birthDateString);
      DateTime today = DateTime.now();

      int age = today.year - birthDate.year;

      // Cek apakah ulang tahun tahun ini sudah lewat atau belum
      if (today.month < birthDate.month ||
          (today.month == birthDate.month && today.day < birthDate.day)) {
        age--;
      }

      return "$age Tahun";
    } catch (e) {
      print("Error parsing date: $e");
      return "-"; // Jika format tanggal salah
    }
  }

  // --- LOAD INFO DOKTER ---
  Future<void> _loadDoctorInfo() async {
    try {
      final token = _authService.getAccessToken();
      if (token == null) return;

      var response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/doctor/profile'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode != 200) {
        response = await http.get(
          Uri.parse('${ApiConstants.baseUrl}/user/profile'),
          headers: {'Authorization': 'Bearer $token'},
        );
      }

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true && data['data'] != null) {
          final profile = data['data'];
          final userObj = profile['user'] ?? profile;
          String? name = userObj['full_name'] ?? userObj['name'];

          if (name != null) {
            if (!name.toLowerCase().startsWith('dr.')) {
              name = 'dr. $name';
            }
            setState(() => _doctorName = name);
          }
        }
      }
    } catch (e) {
      setState(() => _doctorName = 'Dokter');
    }
  }

  String _getMonthName(int month) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return (month >= 1 && month <= 12) ? months[month - 1] : '';
  }

  // --- LOGIKA FORM OBAT ---
  void _addMedicineRow() {
    setState(() {
      _medicineControllers.add({
        'medication_name': TextEditingController(),
        'dosage': TextEditingController(),
        'frequency': TextEditingController(),
        'duration': TextEditingController(),
      });
    });
  }

  void _removeMedicineRow(int index) {
    if (_medicineControllers.length > 1) {
      setState(() {
        _medicineControllers[index]['medication_name']?.dispose();
        _medicineControllers[index]['dosage']?.dispose();
        _medicineControllers[index]['frequency']?.dispose();
        _medicineControllers[index]['duration']?.dispose();
        _medicineControllers.removeAt(index);
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Minimal harus ada 1 obat dalam resep")),
      );
    }
  }

  // --- LOGIKA KIRIM (SEND) ---
  Future<void> _sendPrescription() async {
    List<Map<String, dynamic>> itemsToSend = [];

    for (int i = 0; i < _medicineControllers.length; i++) {
      var row = _medicineControllers[i];
      String medicationName = row['medication_name']!.text.trim();
      String dosage = row['dosage']!.text.trim();
      String frequency = row['frequency']!.text.trim();
      String duration = row['duration']!.text.trim();

      if (medicationName.isEmpty ||
          dosage.isEmpty ||
          frequency.isEmpty ||
          duration.isEmpty) {
        _showError("Obat #${i + 1}: Semua kolom wajib diisi!");
        return;
      }

      itemsToSend.add({
        'medication_name': medicationName,
        'dosage': dosage,
        'frequency': frequency,
        'duration': duration,
      });
    }

    if (itemsToSend.isEmpty) {
      _showError("Daftar obat tidak boleh kosong.");
      return;
    }

    if (widget.consultationId == null) {
      _showError("Gagal: Tidak terhubung ke sesi chat. Kembali dan coba lagi.");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final token = _authService.getAccessToken();
      if (token == null || token.isEmpty)
        throw Exception("Sesi habis, login ulang.");

      bool prescriptionCreated = await _resepService.createResepStructured(
        token: token,
        items: itemsToSend,
        consultationId: widget.consultationId,
        notes: _notesController.text.trim(),
        initialDiagnosis: _diagnosisController.text.trim(),
      );

      if (prescriptionCreated) {
        // Jika resep berhasil dibuat, kirim pesan ke chat dengan link resep
        try {
          // Buat pesan khusus yang menunjukkan bahwa resep telah dikirim
          String prescriptionSummary = "Resep baru telah dibuat:\n";
          for (int i = 0; i < itemsToSend.length; i++) {
            var item = itemsToSend[i];
            prescriptionSummary +=
                "- ${item['medication_name']} ${item['dosage']} (${item['frequency']}, ${item['duration']})\n";
          }

          if (_notesController.text.trim().isNotEmpty) {
            prescriptionSummary += "\nCatatan: ${_notesController.text.trim()}";
          }

          // Kirim pesan ke WebSocket untuk ditampilkan di chat
          // Kita kirim pesan khusus dengan type 'prescription_link' untuk menandakan ini adalah link resep
          ChatService.sendRealTimeMessage(
            null, // Akan diisi oleh server (senderId)
            widget.patientId, // Kirim ke pasien (receiverId)
            "Link Resep Baru", // Pesan umum (message)
            'prescription_link', // Type khusus untuk link resep (type)
          );

          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Resep berhasil dikirim!'),
              backgroundColor: Colors.green,
            ),
          );

          // Kembali ke chat screen setelah sukses
          Navigator.pop(context, true);
        } catch (chatError) {
          print('Error sending prescription link message to chat: $chatError');

          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Resep berhasil dibuat, tetapi pesan link gagal dikirim ke chat',
              ),
              backgroundColor: Colors.orange,
            ),
          );

          // Tetap kembali ke chat screen karena resep berhasil dibuat
          Navigator.pop(context, true);
        }
      } else {
        _showError("Gagal membuat resep di server.");
      }
    } catch (e) {
      String errorMessage = "Gagal mengirim resep.";
      if (e.toString().contains("ApiException")) {
        errorMessage = e.toString();
      }
      if (mounted) _showError(errorMessage);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  // ==================== TAMPILAN UI ====================

  @override
  Widget build(BuildContext context) {
    String displayName = widget.patientName ?? "Pasien";

    // 🔹 PANGGIL FUNGSI HITUNG DI SINI
    String displayAge = _calculateAge(widget.patientBirthDate);

    bool isButtonEnabled = !_isLoading && widget.consultationId != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: const Text(
          "Buat Resep",
          style: TextStyle(color: Colors.blue, fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFFF8F9FB),
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.blue),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Center(
              child: ElevatedButton(
                onPressed: isButtonEnabled ? _sendPrescription : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  disabledBackgroundColor: Colors.grey.shade300,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        "Kirim",
                        style: GoogleFonts.instrumentSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- CARD DOKTER ---
              Container(
                width: double.infinity, // Memastikan lebar penuh
                padding: const EdgeInsets.all(16),
                decoration: _boxDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, // Rata kiri
                  children: [
                    Text(
                      "Klinik Gigi DentaLink",
                      style: GoogleFonts.instrumentSans(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: const Color(0xFF2158A1),
                      ),
                    ),
                    const Divider(height: 20, thickness: 0.5),
                    _buildInfoRow("Dokter", _doctorName ?? "Loading..."),
                    const SizedBox(height: 10),
                    _buildInfoRow(
                      "Tanggal",
                      "${DateTime.now().day} ${_getMonthName(DateTime.now().month)} ${DateTime.now().year}",
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // --- DATA PASIEN (FIXED) ---
              Container(
                width: double
                    .infinity, // ✅ FIX: Memaksa container memenuhi lebar layar
                padding: const EdgeInsets.all(16),
                decoration: _boxDecoration(),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start, // ✅ FIX: Konten rata kiri
                  children: [
                    _buildInfoRow("Nama Pasien", "$displayName"),
                    const SizedBox(height: 8),
                    _buildInfoRow("Umur", "$displayAge"),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // --- DIAGNOSIS ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: _boxDecoration(),
                child: TextField(
                  controller: _diagnosisController,
                  maxLines: 3,
                  style: GoogleFonts.instrumentSans(fontSize: 14),
                  decoration: InputDecoration(
                    hintText: "Masukkan diagnosis awal di sini...",
                    hintStyle: GoogleFonts.instrumentSans(
                      color: Colors.grey[400],
                    ),
                    border: InputBorder.none,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Text(
                "Daftar Obat",
                style: GoogleFonts.instrumentSans(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 10),

              // --- LIST OBAT ---
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _medicineControllers.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 15),
                itemBuilder: (context, index) => _buildPrescriptionItem(index),
              ),

              const SizedBox(height: 20),

              // --- TOMBOL TAMBAH ---
              Center(
                child: TextButton.icon(
                  onPressed: _addMedicineRow,
                  icon: const Icon(
                    Icons.add_circle_outline,
                    color: Color(0xFF2158A1),
                  ),
                  label: Text(
                    "Tambah Obat Lain",
                    style: GoogleFonts.instrumentSans(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: const Color(0xFF2158A1),
                    ),
                  ),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 20,
                    ),
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: const BorderSide(color: Color(0xFF2158A1)),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // --- CATATAN DOKTER ---
              Text(
                "Catatan Tambahan (Opsional)",
                style: GoogleFonts.instrumentSans(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity, // Memastikan lebar penuh
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: _boxDecoration(),
                child: TextField(
                  controller: _notesController,
                  maxLines: 4,
                  style: GoogleFonts.instrumentSans(fontSize: 14),
                  decoration: InputDecoration(
                    hintText: "Tulis instruksi khusus untuk pasien di sini...",
                    hintStyle: GoogleFonts.instrumentSans(
                      color: Colors.grey[400],
                    ),
                    border: InputBorder.none,
                  ),
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // Helper Widget untuk Item Resep
  Widget _buildPrescriptionItem(int index) {
    return Container(
      width: double.infinity, // Memastikan lebar penuh
      padding: const EdgeInsets.all(16),
      decoration: _boxDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Obat #${index + 1}",
                style: GoogleFonts.instrumentSans(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: const Color(0xFF2158A1),
                ),
              ),
              if (_medicineControllers.length > 1)
                InkWell(
                  onTap: () => _removeMedicineRow(index),
                  child: const Icon(Icons.close, color: Colors.red, size: 20),
                ),
            ],
          ),
          const Divider(height: 20),
          _buildTextField(
            "Nama Obat",
            "Contoh: Paracetamol",
            _medicineControllers[index]['medication_name']!,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            "Dosis",
            "Contoh: 500mg",
            _medicineControllers[index]['dosage']!,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            "Frekuensi",
            "Contoh: 3x sehari",
            _medicineControllers[index]['frequency']!,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            "Durasi",
            "Contoh: 3 hari",
            _medicineControllers[index]['duration']!,
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
    String label,
    String hint,
    TextEditingController controller,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.instrumentSans(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 45,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: TextField(
            controller: controller,
            style: GoogleFonts.instrumentSans(
              fontSize: 14,
              color: Colors.black87,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.instrumentSans(
                fontSize: 13,
                color: Colors.grey[400],
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.only(bottom: 7),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.instrumentSans(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: GoogleFonts.instrumentSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  BoxDecoration _boxDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.grey.shade300),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.02),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }
}
