import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'pilih_jam_booking.dart';

class PilihDokterScreen extends StatefulWidget {
  final Map<String, dynamic> clinicData;
  final DateTime? selectedDate; // Opsional: tanggal dari halaman sebelumnya

  const PilihDokterScreen({
    super.key,
    required this.clinicData,
    this.selectedDate,
  });

  @override
  State<PilihDokterScreen> createState() => _PilihDokterScreenState();
}

class _PilihDokterScreenState extends State<PilihDokterScreen> {
  // Dummy Data Dokter (Nanti bisa diganti API/Database)
  final List<Map<String, dynamic>> _doctors = [
    {
      'name': 'dr. Bagas',
      'specialty': 'Spesialis Konservasi Gigi',
      'slots': [
        '07:00 s.d 10:30',
        '11:00 s.d 15:30',
        '16:00 s.d 17:00',
        '18:00 s.d 19:00',
      ],
      'image':
          'https://picsum.photos/seed/bagas/200', // Ganti dengan aset lokal jika ada
    },
    {
      'name': 'dr. Joseph Makmur',
      'specialty': 'Spesialis Behel',
      'slots': ['07:00 s.d 10:30', '11:00 s.d 15:30'],
      'image': 'https://picsum.photos/seed/joseph/200',
    },
    {
      'name': 'dr. Javes Saint Claire',
      'specialty': 'Spesialis Ligma',
      'slots': ['07:00 s.d 10:30', '11:00 s.d 15:30'],
      'image': 'https://picsum.photos/seed/javes/200',
    },
    {
      'name': 'dr. Javes Saint Claire', // Duplikat untuk demo scroll
      'specialty': 'Spesialis Ligma',
      'slots': ['07:00 s.d 10:30', '11:00 s.d 15:30'],
      'image': 'https://picsum.photos/seed/javes2/200',
    },
  ];

  // 1. Tambahkan variabel ini
  late DateTime _currentDate;

  @override
  void initState() {
    super.initState();
    // 2. Inisialisasi dengan tanggal dari halaman sebelumnya (atau hari ini jika null)
    _currentDate = widget.selectedDate ?? DateTime.now();
  }

  int? _selectedDoctorIndex; // Untuk menyimpan dokter yang dipilih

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

          // 2. KONTEN (LAYOUT BARU)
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
                        "Pilih Dokter",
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

                const SizedBox(height: 30),

                // Judul & Tanggal
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 30),
                      Text(
                        "Pilih Dokter",
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF2158A1),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        "Silahkan pilih Dokter Spesialis yang bertugas pada tanggal",
                        style: TextStyle(
                          fontFamily: 'Instrument Sans',
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 15),
                      _buildDateNavigator(),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // --- BAGIAN SCROLLABLE (LIST DOKTER) ---
                // Expanded memakan sisa ruang ke bawah
                Expanded(
                  child: _doctors.isEmpty
                      ? _buildEmptyState() // TAMPILKAN INI JIKA KOSONG
                      : ListView.separated(
                          // TAMPILKAN INI JIKA ADA DOKTER
                          padding: const EdgeInsets.only(
                            left: 20,
                            right: 20,
                            top: 0,
                            bottom: 100,
                          ),
                          itemCount: _doctors.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 15),
                          itemBuilder: (context, index) {
                            return _buildDoctorCard(index);
                          },
                        ),
                ),
              ],
            ),
          ),

          // 3. TOMBOL SELANJUTNYA (Sticky Bottom - TETAP)
          // 3. TOMBOL SELANJUTNYA (Sticky Bottom - STYLE BARU)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: InkWell(
                // Logika: Jika ada dokter dipilih, fungsi jalan. Jika tidak, null.
                onTap: _selectedDoctorIndex != null
                    ? () {
                        // Ambil data dokter yang sedang dipilih user
                        final selectedDoctorData =
                            _doctors[_selectedDoctorIndex!];

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PilihJamBookingScreen(
                              clinicData: widget.clinicData,

                              // KIRIM DATA DOKTER YANG DIPILIH DI SINI
                              doctorData: selectedDoctorData,

                              selectedDate: _currentDate,
                            ),
                          ),
                        );
                      }
                    : null,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    // Logika Warna: Gradasi jika aktif, Abu-abu jika tidak
                    gradient: _selectedDoctorIndex != null
                        ? const LinearGradient(
                            colors: [Color(0xFF2158A1), Color(0xFF4DAFFF)],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          )
                        : null,
                    color: _selectedDoctorIndex != null
                        ? null
                        : Colors.grey[400],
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
        ],
      ),
    );
  }

  // WIDGET: Kartu Klinik (Sama seperti page sebelumnya)
  Widget _buildClinicInfoCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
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
            child: Image.asset(
              widget.clinicData['image'] ??
                  'assets/images/logo.png', // Fallback image
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 80,
                height: 80,
                color: Colors.grey[300],
                child: const Icon(Icons.image_not_supported),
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
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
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
                  style: TextStyle(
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

  // WIDGET: Date Navigator (< 02 Januari 2025 >)
  Widget _buildDateNavigator() {
    // Format tanggal agar dinamis mengikuti _currentDate
    String formattedDate = DateFormat(
      'dd MMMM yyyy',
      'id_ID',
    ).format(_currentDate);

    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 0.1,
        horizontal: 8,
      ), // Padding disesuaikan
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2158A1), width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // --- TOMBOL KIRI (HARI SEBELUMNYA) ---
          IconButton(
            onPressed: () {
              setState(() {
                // Kurangi 1 hari
                _currentDate = _currentDate.subtract(const Duration(days: 1));
              });
            },
            icon: const Icon(Icons.chevron_left, color: Color(0xFF2158A1)),
            padding: EdgeInsets.zero, // Biar tidak terlalu lebar
            constraints: const BoxConstraints(), // Biar rapat
          ),

          // --- TEKS TANGGAL ---
          Text(
            formattedDate,
            style: const TextStyle(
              fontFamily: 'Instrument Sans',
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: Colors.black,
            ),
          ),

          // --- TOMBOL KANAN (HARI BERIKUTNYA) ---
          IconButton(
            onPressed: () {
              setState(() {
                // Tambah 1 hari
                _currentDate = _currentDate.add(const Duration(days: 1));
              });
            },
            icon: const Icon(Icons.chevron_right, color: Color(0xFF2158A1)),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  // WIDGET: Kartu Dokter
  Widget _buildDoctorCard(int index) {
    final doctor = _doctors[index];
    final isSelected = _selectedDoctorIndex == index;
    // Ambil list slots, pastikan tipenya List<String>
    final List<String> slots = doctor['slots'] as List<String>;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedDoctorIndex = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: isSelected
              ? Border.all(color: const Color(0xFF2158A1), width: 2)
              : Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment:
              CrossAxisAlignment.start, // Penting agar foto tetap di atas
          children: [
            // Foto Dokter
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                doctor['image'],
                width: 70,
                height: 70,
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

            // Info Dokter & Jadwal
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doctor['name'],
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.black,
                    ),
                  ),
                  Text(
                    doctor['specialty'],
                    style: TextStyle(
                      fontFamily: 'Instrument Sans',
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Divider(height: 1, thickness: 0.5, color: Colors.grey[300]),
                  const SizedBox(height: 8),

                  // --- BAGIAN JADWAL YANG RAPI (WRAP) ---
                  Wrap(
                    spacing: 8.0, // Jarak horizontal antar item
                    runSpacing: 4.0, // Jarak vertikal antar baris
                    children: slots.asMap().entries.map((entry) {
                      int idx = entry.key;
                      String slot = entry.value;

                      // Logic sederhana: split string "07:00 s.d 10:30"
                      // Asumsi format selalu "JAM1 s.d JAM2"
                      List<String> parts = slot.split(' s.d ');
                      String start = parts.length > 0 ? parts[0] : '';
                      String end = parts.length > 1 ? parts[1] : '';

                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Teks Jam
                          RichText(
                            text: TextSpan(
                              style: TextStyle(
                                fontFamily: 'Instrument Sans',
                                fontSize: 13,
                                color: Colors.black87,
                              ),
                              children: [
                                TextSpan(
                                  text: start,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const TextSpan(
                                  text: " s.d ",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w400,
                                    fontSize: 13,
                                  ),
                                ),
                                TextSpan(
                                  text: end,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Tambahkan garis pemisah | kecuali untuk item terakhir
                          if (idx != slots.length - 1)
                            Container(
                              margin: const EdgeInsets.only(left: 8.0),
                              height: 12,
                              width: 1,
                              color: Colors.black54,
                            ),
                        ],
                      );
                    }).toList(),
                  ),
                  // ---------------------------------------
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        // 1. UBAH KE START (Biar nempel ke atas dulu)
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // 2. BERI JARAK DARI ATAS (Atur angka ini untuk naik/turun)
          const SizedBox(height: 60),

          Icon(Icons.event_busy, size: 140, color: Colors.grey[300]),
          const SizedBox(height: 20),
          Text(
            "Maaf, tidak ada Dokter Spesialis yang Praktik di tanggal ini. Harap Pilih tanggal lainnya",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Instrument Sans',
              fontWeight: FontWeight.w400,
              fontSize: 13,
              color: Colors.grey[600],
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// Reuse PolkaDotPainter (Jika belum ada di file terpisah)
class PolkaDotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.15)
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
