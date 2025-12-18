import 'package:flutter/material.dart';
import 'package:dentalink/core/models/doctor_schedule.dart';
import 'package:dentalink/core/models/service.dart';
import 'package:dentalink/core/services/service_service.dart';
import 'konfirmasi_booking.dart';
// import 'konfirmasi_page.dart'; // Ganti dengan halaman tujuan selanjutnya

class PilihPelayananScreen extends StatefulWidget {
  final Map<String, dynamic> clinicData;
  final Map<String, dynamic> doctorData;

  // --- DATA DARI HALAMAN SEBELUMNYA ---
  final DateTime selectedDate;
  final String selectedTime;
  final DoctorSchedule? scheduleData; // Data schedule lengkap dari API

  const PilihPelayananScreen({
    super.key,
    required this.clinicData,
    required this.doctorData,
    required this.selectedDate,
    required this.selectedTime,
    this.scheduleData,
  });

  @override
  State<PilihPelayananScreen> createState() => _PilihPelayananScreenState();
}

class _PilihPelayananScreenState extends State<PilihPelayananScreen> {
  final TextEditingController _keluhanController = TextEditingController();

  // Daftar layanan dari API
  List<Service> _allServices = [];

  // Layanan yang dipilih user
  List<Service> _selectedServices = [];

  bool _isLoadingServices = true;
  String? _servicesError;

  // Variabel sementara untuk search/filter di dialog
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    _fetchServices();
  }

  // KOTAK LIST LAYANAN YANG DIPILIH + TOMBOL TAMBAH
  Widget _buildSelectedServicesCard() {
    if (_isLoadingServices) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_servicesError != null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Gagal memuat daftar pelayanan",
              style: TextStyle(
                fontFamily: 'Instrument Sans',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _servicesError!,
              style: const TextStyle(
                fontFamily: 'Instrument Sans',
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _fetchServices,
              child: const Text("Coba lagi"),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade400),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // List Item yang sudah dipilih
          if (_selectedServices.isNotEmpty)
            ..._selectedServices.map((service) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      service.name,
                      style: const TextStyle(
                        fontFamily: 'Instrument Sans',
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        setState(() {
                          _selectedServices.removeWhere(
                            (s) => s.id == service.id,
                          );
                        });
                      },
                      child: const Icon(
                        Icons.remove_circle_outline,
                        size: 20,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              );
            }),

          if (_selectedServices.isNotEmpty) const SizedBox(height: 8),

          // Tombol Tambah (+)
          InkWell(
            onTap: _allServices.isEmpty ? null : _showTreatmentDialog,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _allServices.isEmpty
                      ? "Tidak ada data pelayanan"
                      : "Tambahkan rencana perawatan",
                  style: TextStyle(
                    fontFamily: 'Instrument Sans',
                    color: _allServices.isEmpty
                        ? Colors.grey.shade400
                        : Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
                Icon(
                  Icons.add_circle_outline,
                  color: _allServices.isEmpty
                      ? Colors.grey.shade400
                      : Colors.black87,
                  size: 20,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _fetchServices() async {
    setState(() {
      _isLoadingServices = true;
      _servicesError = null;
    });

    try {
      final data = await ServiceApi.getServices();
      setState(() {
        _allServices = data;
        _isLoadingServices = false;
      });
    } catch (e) {
      setState(() {
        _servicesError = e.toString();
        _isLoadingServices = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 1. BACKGROUND BIRU HEADER (TETAP)
          Container(
            height: 215,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2158A1), Color.fromARGB(255, 127, 184, 248)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
              child: CustomPaint(
                size: const Size(double.infinity, 220),
                painter: PolkaDotPainter(),
              ),
            ),
          ),

          // 2. KONTEN UTAMA
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- BAGIAN STATIC (TIDAK SCROLL) ---

                // Custom App Bar
                Padding(
                  padding: const EdgeInsets.only(
                    left: 16,
                    right: 16,
                    top: 30,
                    bottom: 10,
                  ),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(
                          Icons.arrow_back_ios,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        "Pilih Pelayanan",
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 15),

                // Kartu Klinik
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _buildClinicInfoCard(),
                ),

                const SizedBox(height: 15),

                // Kartu Dokter
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _buildDoctorInfoCard(),
                ),

                const SizedBox(height: 30),

                // --- BAGIAN SCROLLABLE (KONTEN PELAYANAN) ---
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 30),
                        const Text(
                          "Pilih Pelayanan",
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF2158A1),
                          ),
                        ),
                        const SizedBox(height: 15),

                        // A. KOTAK TAMBAH PERAWATAN (YANG DIPILIH)
                        _buildSelectedServicesCard(),

                        const SizedBox(height: 15),

                        // RENCANA PERAWATAN (jika ada layanan yang dipilih)
                        if (_selectedServices.isNotEmpty) ...[
                          const Text(
                            "Rencana Perawatan",
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF2158A1),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFF4DAFFF), width: 1),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withValues(alpha: 0.1),
                                  blurRadius: 5,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: _selectedServices.map((service) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.check_circle,
                                        color: Color(0xFF2158A1),
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          service.name,
                                          style: const TextStyle(
                                            fontFamily: 'Instrument Sans',
                                            fontSize: 14,
                                            color: Colors.black87,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 15),
                        ],

                        // B. KOTAK INPUT KELUHAN
                        TextField(
                          controller: _keluhanController,
                          maxLines: 4, // Membuat kotak tinggi
                          style: const TextStyle(
                            fontFamily: 'Instrument Sans',
                            fontSize: 14,
                          ),
                          decoration: InputDecoration(
                            hintText: "Tuliskan keluhan anda (opsional)",
                            hintStyle: TextStyle(
                              fontFamily: 'Instrument Sans',
                              color: Colors.grey.shade400,
                              fontSize: 14,
                            ),
                            contentPadding: const EdgeInsets.all(16),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey.shade400),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey.shade400),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFF2158A1),
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),

                        // Space kosong di bawah agar tidak tertutup tombol sticky
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 3. TOMBOL SELANJUTNYA (Sticky Bottom - TETAP)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: InkWell(
                // Di file pilih_pelayanan_screen.dart
                onTap: () {
                  // Pelayanan tidak wajib, bisa lanjut tanpa memilih pelayanan
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => KonfirmasiPage(
                        // 1. Data dari halaman-halaman sebelumnya (Estafet)
                        clinicData: widget.clinicData,
                        doctorData: widget.doctorData,
                        selectedDate: widget.selectedDate,
                        selectedTime: widget.selectedTime,
                        scheduleData: widget.scheduleData,

                        // 2. Data dari halaman ini (Inputan User)
                        // Bisa kosong jika user tidak memilih pelayanan
                        treatmentNames: _selectedServices
                            .map((e) => e.name)
                            .toList(), // untuk display
                        serviceIds: _selectedServices.map((e) => e.id).toList(),
                        complaint:
                            _keluhanController.text, // Isi text field keluhan
                      ),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2158A1), Color(0xFF4DAFFF)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                  child: const Center(
                    child: Text(
                      "Selanjutnya",
                      style: TextStyle(
                        fontFamily: 'Instrument Sans',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            ),
          ),
        ],
      ),
    );
  }

  // --- FUNGSI MENAMPILKAN POP UP (BOTTOM SHEET) ---
  // --- FUNGSI MENAMPILKAN POP UP (DIPERBAIKI) ---
  void _showTreatmentDialog() {
    // 1. BUAT VARIABEL SEMENTARA
    // Copy isi _selectedServices agar perubahan sementara tidak langsung mengubah state utama
    List<Service> tempSelected = List.from(_selectedServices);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            final filteredList = _allServices
                .where(
                  (service) => service.name.toLowerCase().contains(
                    _searchQuery.toLowerCase(),
                  ),
                )
                .toList();

            return Container(
              height: MediaQuery.of(context).size.height * 0.85,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Column(
                children: [
                  // Header Dialog
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        InkWell(
                          onTap: () => Navigator.pop(context),
                          child: const Icon(
                            Icons.arrow_back_ios,
                            size: 20,
                            color: Color(0xFF2158A1),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          "Pilih Pelayanan",
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2158A1),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Search Bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: TextField(
                      onChanged: (value) {
                        setModalState(() {
                          _searchQuery = value;
                        });
                      },
                      decoration: InputDecoration(
                        hintText: "Search",
                        prefixIcon: const Icon(
                          Icons.search,
                          color: Colors.grey,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 0,
                          horizontal: 15,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // List Checkbox
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      itemCount: filteredList.length,
                      itemBuilder: (context, index) {
                        final service = filteredList[index];

                        // 2. CEK STATUS DARI VARIABEL SEMENTARA
                        final isChecked = tempSelected.any(
                          (selected) => selected.id == service.id,
                        );

                        return CheckboxListTile(
                          title: Text(
                            service.name,
                            style: const TextStyle(
                              fontFamily: 'Instrument Sans',
                              fontSize: 14,
                              color: Colors.black87,
                            ),
                          ),
                          value: isChecked,
                          activeColor: const Color(0xFF2158A1),
                          controlAffinity: ListTileControlAffinity.leading,
                          onChanged: (bool? value) {
                            setModalState(() {
                              // 3. UBAH VARIABEL SEMENTARA SAJA
                              if (value == true) {
                                tempSelected.add(service);
                              } else {
                                tempSelected.removeWhere(
                                  (s) => s.id == service.id,
                                );
                              }
                            });
                            // HAPUS setState() milik parent di sini agar UI belakang tidak berubah
                          },
                        );
                      },
                    ),
                  ),

                  // Tombol Selanjutnya di Dialog
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: InkWell(
                        onTap: () {
                          // 4. SAAT DI-KLIK, BARU UPDATE VARIABEL UTAMA
                          setState(() {
                            _selectedServices = tempSelected;
                          });
                          Navigator.pop(context); // Tutup dialog
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            gradient: const LinearGradient(
                              colors: [Color(0xFF2158A1), Color(0xFF4DAFFF)],
                            ),
                          ),
                          child: const Center(
                            child: Text(
                              "Selanjutnya", // Atau "Simpan Pilihan"
                              style: TextStyle(
                                fontFamily: 'Instrument Sans',
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      _searchQuery = "";
    });
  }

  // WIDGET: Kartu Klinik
  Widget _buildClinicInfoCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 80,
              height: 80,
              color: const Color(0xFFE3F2FD), // biru muda selaras list klinik
              child: const Icon(
                Icons.local_hospital,
                color: Color(0xFF2158A1),
                size: 36, // ikon lebih besar
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.clinicData['nama'] ?? 'Nama Klinik',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  widget.clinicData['alamat'] ?? 'Alamat Klinik',
                  style: TextStyle(
                    fontFamily: 'Instrument Sans',
                    fontSize: 13,
                    color: Colors.black,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  widget.clinicData['jam'] ?? '07:00-19:00',
                  style: const TextStyle(
                    fontFamily: 'Instrument Sans',
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // WIDGET: Kartu Dokter (Info Statis untuk Konteks)
  Widget _buildDoctorInfoCard() {
    // 1. Ambil data slots dari data dokter yang dikirim
    final List<dynamic> slots = widget.doctorData['slots'] ?? [];

    // 2. Fungsi helper untuk menyusun teks (Jam Tebal, 's.d' Tipis)
    List<InlineSpan> buildSlotSpans() {
      List<InlineSpan> spans = [];

      for (int i = 0; i < slots.length; i++) {
        String slot = slots[i].toString();
        // Kita pecah string "07:00 s.d 10:30" menjadi dua bagian
        List<String> parts = slot.split(' s.d ');

        if (parts.length >= 2) {
          // Bagian Jam Awal (Tebal)
          spans.add(
            TextSpan(
              text: parts[0],
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          );
          // Bagian " s.d " (Tipis)
          spans.add(
            const TextSpan(
              text: " s.d ",
              style: TextStyle(fontWeight: FontWeight.w400),
            ),
          );
          // Bagian Jam Akhir (Tebal)
          spans.add(
            TextSpan(
              text: parts[1],
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          );
        } else {
          // Fallback jika format beda, tampilkan apa adanya (Tebal)
          spans.add(
            TextSpan(
              text: slot,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          );
        }

        // Tambahkan tanda pemisah "|" jika bukan item terakhir
        if (i < slots.length - 1) {
          spans.add(
            const TextSpan(
              text: " | ",
              style: TextStyle(fontWeight: FontWeight.w400), // Tipis
            ),
          );
        }
      }
      return spans;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              // Atau Image.asset sesuai datamu
              widget.doctorData['image'] ?? '',
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 70,
                height: 70,
                color: Colors.grey[300],
                child: const Icon(Icons.person, color: Colors.grey),
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.doctorData['name'] ?? 'Nama Dokter',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  widget.doctorData['specialty'] ?? 'Spesialis',
                  style: TextStyle(
                    fontFamily: 'Instrument Sans',
                    fontSize: 13,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Divider(height: 1, thickness: 0.5, color: Colors.grey[300]),
                const SizedBox(height: 8),

                // 3. TAMPILKAN HASIL GENERATE TEXT
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontFamily: 'Instrument Sans',
                      fontSize: 13,
                      color: Colors.black,
                    ),
                    // Panggil fungsi helper tadi di sini
                    children: buildSlotSpans(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// PolkaDotPainter (Reuse)
class PolkaDotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.15)
      ..strokeWidth = 2;
    const dotRadius = 3.0;
    const spacing = 20.0;
    for (double y = 0; y < size.height; y += spacing) {
      for (double x = 0; x < size.width; x += spacing) {
        if ((x / spacing + y / spacing) % 2 == 0) {
          canvas.drawCircle(Offset(x, y), dotRadius, paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
