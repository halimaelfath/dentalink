import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dentalink/core/constants/resep_model.dart';
import 'package:dentalink/core/services/resep_service.dart';

class PrescriptionDetailScreen extends StatefulWidget {
  final int? prescriptionId;
  final Resep?
  initialPrescription; // Opsional: jika ingin menampilkan resep langsung tanpa fetch

  const PrescriptionDetailScreen({
    super.key,
    this.prescriptionId,
    this.initialPrescription,
  });

  @override
  State<PrescriptionDetailScreen> createState() =>
      _PrescriptionDetailScreenState();
}

class _PrescriptionDetailScreenState extends State<PrescriptionDetailScreen> {
  final ResepService _resepService = ResepService();
  bool _isLoading = true;
  Resep? _prescription;

  @override
  void initState() {
    super.initState();
    _loadPrescription();
  }

  Future<void> _loadPrescription() async {
    try {
      if (widget.initialPrescription != null) {
        // Gunakan data dari parameter
        setState(() {
          _prescription = widget.initialPrescription;
          _isLoading = false;
        });
      } else if (widget.prescriptionId != null) {
        // Ambil data resep dari API
        final prescription = await _resepService.getResepById(
          widget.prescriptionId!,
        );
        setState(() {
          _prescription = prescription;
          _isLoading = false;
        });
      } else {
        // Tidak ada ID resep atau data awal
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading prescription: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat detail resep: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: const Text(
          "Detail Resep",
          style: TextStyle(color: Colors.blue, fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFFF8F9FB),
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.blue),
        ),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _prescription != null
            ? Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- CARD DOKTER ---
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: _boxDecoration(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _prescription!.namaKlinik ??
                                "Klinik Gigi DentaLink",
                            style: GoogleFonts.instrumentSans(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: const Color(0xFF2158A1),
                            ),
                          ),
                          if (_prescription!.alamatKlinik != null &&
                              _prescription!.alamatKlinik!.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              _prescription!.alamatKlinik!,
                              style: GoogleFonts.instrumentSans(
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                          if (_prescription!.teleponKlinik != null &&
                              _prescription!.teleponKlinik!.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              "Telp. ${_prescription!.teleponKlinik!}",
                              style: GoogleFonts.instrumentSans(
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                          const Divider(height: 20, thickness: 0.5),
                          _buildInfoRow("Dokter", _prescription!.namaDokter),
                          const SizedBox(height: 8),
                          _buildInfoRow(
                            "Spesialisasi",
                            _prescription!.spesialisasi,
                          ),
                          const SizedBox(height: 10),
                          _buildInfoRow(
                            "Tanggal",
                            "${DateTime.parse(_prescription!.tanggal).day} ${_getMonthName(DateTime.parse(_prescription!.tanggal).month)} ${DateTime.parse(_prescription!.tanggal).year}",
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // --- DATA PASIEN ---
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: _boxDecoration(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildInfoRow(
                            "Nama Pasien",
                            "${_prescription!.namaPasien}",
                          ),
                          const SizedBox(height: 8),
                          _buildInfoRow("Usia", "${_prescription!.usiaPasien}"),
                          const SizedBox(height: 8),
                          _buildInfoRow(
                            "Alamat",
                            "${_prescription!.alamatPasien}",
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // --- JUDUL RESEP ---
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: _boxDecoration(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _prescription!.judulResep,
                            style: GoogleFonts.instrumentSans(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: const Color(0xFF2158A1),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _prescription!.isiResep,
                            style: GoogleFonts.instrumentSans(
                              fontSize: 14,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // --- DAFTAR OBAT ---
                    Text(
                      "Daftar Obat",
                      style: GoogleFonts.instrumentSans(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 10),

                    Container(
                      width: double.infinity,
                      decoration: _boxDecoration(),
                      child: Column(
                        children: [
                          for (int i = 0; i < _prescription!.items.length; i++)
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Obat #${i + 1}",
                                    style: GoogleFonts.instrumentSans(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: const Color(0xFF2158A1),
                                    ),
                                  ),
                                  const Divider(height: 10),
                                  _buildInfoRow(
                                    "Nama Obat",
                                    ": ${_prescription!.items[i].medicationName}",
                                  ),
                                  _buildInfoRow(
                                    "Dosis",
                                    ": ${_prescription!.items[i].dosage}",
                                  ),
                                  _buildInfoRow(
                                    "Frekuensi",
                                    ": ${_prescription!.items[i].frequency}",
                                  ),
                                  if (_prescription!
                                      .items[i]
                                      .duration
                                      .isNotEmpty)
                                    _buildInfoRow(
                                      "Durasi",
                                      ": ${_prescription!.items[i].duration}",
                                    ),
                                  if (i < _prescription!.items.length - 1)
                                    const Divider(height: 15, thickness: 0.5),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // --- CATATAN DOKTER ---
                    if (_prescription!.notes != null &&
                        _prescription!.notes!.isNotEmpty) ...[
                      Text(
                        "Catatan Dokter",
                        style: GoogleFonts.instrumentSans(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: _boxDecoration(),
                        child: Text(
                          _prescription!.notes!,
                          style: GoogleFonts.instrumentSans(
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),

                    // --- TANDA TANGAN DOKTER ---
                    ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    _prescription!.tandaTanganDokter,
                                    fit: BoxFit.contain,
                                    errorBuilder: (context, error, stackTrace) {
                                      return const Icon(
                                        Icons.image_not_supported,
                                        color: Colors.grey,
                                      );
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "Tanda Tangan",
                                style: GoogleFonts.instrumentSans(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                              Text(
                                _prescription!.namaDokter,
                                style: GoogleFonts.instrumentSans(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              )
            : const Center(child: Text("Resep tidak ditemukan")),
      ),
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
}
