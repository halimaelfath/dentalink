import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'pilih_tanggal_booking.dart'; // Pastikan halaman booking ini ada

class KlinikListScreen extends StatefulWidget {
  const KlinikListScreen({super.key});

  @override
  State<KlinikListScreen> createState() => _KlinikListScreenState();
}

class _KlinikListScreenState extends State<KlinikListScreen> {
  Position? _currentPosition;
  bool _isLoading = true;
  String _loadingMessage = "Mencari lokasi Anda...";
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  StreamSubscription<Position>? _positionStream;

  /// Fungsi untuk menentukan status Buka/Tutup berdasarkan jam sekarang
  Map<String, dynamic> _getRealTimeStatus(String jamOperasional) {
    try {
      // 1. Ambil Waktu Sekarang
      final now = DateTime.now();
      final int currentMinutes = now.hour * 60 + now.minute;

      // 2. Pecah string jam (Contoh: "07:00-19:00")
      final parts = jamOperasional.split('-');
      if (parts.length != 2) return {'text': 'Info', 'color': Colors.grey};

      final startParts = parts[0].trim().split(':');
      final endParts = parts[1].trim().split(':');

      // 3. Konversi jam buka & tutup ke menit (sejak tengah malam)
      final int openMinutes =
          int.parse(startParts[0]) * 60 + int.parse(startParts[1]);
      final int closeMinutes =
          int.parse(endParts[0]) * 60 + int.parse(endParts[1]);

      // 4. Logika Perbandingan
      if (currentMinutes >= openMinutes && currentMinutes < closeMinutes) {
        // Cek jika mau tutup (misal kurang dari 30 menit lagi)
        if (closeMinutes - currentMinutes <= 60) {
          return {'text': 'Segera Tutup', 'color': Colors.orange};
        }
        return {'text': 'Buka', 'color': Colors.green};
      } else {
        return {'text': 'Tutup', 'color': Colors.red};
      }
    } catch (e) {
      // Fallback jika format string salah
      return {'text': '-', 'color': Colors.grey};
    }
  }

  // Filter states
  String _filterType = 'all';
  List<Map<String, dynamic>> _allKlinikList = [];

  final List<Map<String, dynamic>> _klinikList = [
    {
      'nama': 'lmao',
      'alamat': 'Jl. Disana, belok kiri, belok kanan, lokasi di kanan Jalan',
      'lat': -6.180000,
      'lng': 106.826666,
      'jam': '07:00-19:00',
      'image': 'assets/images/30.png',
    },
    {
      'nama': 'Bahlil',
      'alamat': 'Jl. Disana, belok kiri, belok kanan, lokasi di kanan Jalan',
      'lat': -6.234567,
      'lng': 106.832109,
      'jam': '07:00-14:00',
      'image': 'assets/images/30.png',
    },
    {
      'nama': 'Nama klinik Dentalink',
      'alamat': 'Jl. Disana, belok kiri, belok kanan, lokasi di kanan Jalan',
      'lat': -6.179876,
      'lng': 106.812345,
      'jam': '07:00-15:30',
      'image': 'assets/images/30.png',
    },
  ];

  List<Map<String, dynamic>> _sortedKlinikList = [];
  List<Map<String, dynamic>> _filteredKlinikList = [];

  int _selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 500), () {
      _getUserLocationAndSortList();
      _startLocationStream();
    });
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    _applyFilter();
  }

  Future<void> _getUserLocationAndSortList() async {
    // 1. DEFAULT DATA (Persiapan jika GPS Gagal)
    // Kita siapkan data default dulu
    List<Map<String, dynamic>> defaultList = List.from(_klinikList);

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Layanan lokasi mati');
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Izin lokasi ditolak');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Izin lokasi ditolak selamanya');
      }

      // 2. COBA DAPATKAN LOKASI (Dengan Timeout)
      // Kita beri batas waktu 5 detik. Kalau lebih, anggap gagal biar user gk nunggu.
      _currentPosition = await _getAccurateCurrentPosition();

      if (_currentPosition != null) {
        // JIKA SUKSES: Hitung jarak beneran
        List<Map<String, dynamic>> calculatedList = [];
        for (var clinic in _klinikList) {
          double distanceInMeters = Geolocator.distanceBetween(
            _currentPosition!.latitude,
            _currentPosition!.longitude,
            clinic['lat'],
            clinic['lng'],
          );
          var newClinic = Map<String, dynamic>.from(clinic);
          newClinic['distance'] = distanceInMeters;
          calculatedList.add(newClinic);
        }

        // Sort berdasarkan jarak terdekat
        calculatedList.sort((a, b) => a['distance'].compareTo(b['distance']));

        if (mounted) {
          setState(() {
            _sortedKlinikList = calculatedList;
            _isLoading = false; // Stop loading
          });
          _applyFilter();
          _moveCameraToUser();
        }
      } else {
        throw Exception('Gagal mendapatkan posisi (null)');
      }
    } catch (e) {
      // 3. JIKA GAGAL/ERROR/TIMEOUT: Tampilkan Data Default
      print("Error Lokasi: $e. Menggunakan data default.");

      if (mounted) {
        setState(() {
          // Tetap isi list dengan data klinik (tanpa sorting jarak akurat)
          _sortedKlinikList = defaultList;
          _isLoading = false; // PENTING: Matikan loading agar UI muncul
        });
        _applyFilter();
      }
    }
  }

  // GANTI FUNGSI _getAccurateCurrentPosition YANG LAMA DENGAN INI
  Future<Position?> _getAccurateCurrentPosition() async {
    try {
      // 1. CARA INSTAN: Coba ambil lokasi terakhir yang tersimpan di HP
      // Ini hampir tidak butuh waktu loading
      Position? lastKnownPosition = await Geolocator.getLastKnownPosition();

      if (lastKnownPosition != null) {
        // Jika ada, langsung pakai ini dulu biar map muncul
        print("Menggunakan Last Known Position");
        return lastKnownPosition;
      }

      // 2. CARA FRESH: Jika tidak ada history, baru minta lokasi baru
      // Ubah 'best' menjadi 'high' agar lebih cepat
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 5), // Batasi maksimal 5 detik
      );
    } catch (e) {
      print("Gagal mendapatkan lokasi: $e");
      return null;
    }
  }

  void _moveCameraToUser() {
    if (_currentPosition != null) {
      _mapController.move(
        LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
        15.0,
      );
    }
  }

  Future<void> _refreshLocation() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _loadingMessage = "Memperbarui lokasi...";
    });

    try {
      Position? newPosition = await _getAccurateCurrentPosition();

      if (newPosition != null) {
        setState(() {
          _currentPosition = newPosition;
        });

        List<Map<String, dynamic>> calculatedList = [];
        for (var clinic in _klinikList) {
          double distanceInMeters = Geolocator.distanceBetween(
            _currentPosition!.latitude,
            _currentPosition!.longitude,
            clinic['lat'],
            clinic['lng'],
          );
          var newClinic = Map<String, dynamic>.from(clinic);
          newClinic['distance'] = distanceInMeters;
          calculatedList.add(newClinic);
        }

        calculatedList.sort((a, b) => a['distance'].compareTo(b['distance']));
        setState(() {
          _sortedKlinikList = calculatedList;
          _isLoading = false;
        });
        _applyFilter();
        _moveCameraToUser();
      } else {
        setState(() {
          _isLoading = false;
        });
        _applyFilter();
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _applyFilter();
      print("Error refreshing location: $e");
    }
  }

  void _startLocationStream() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return;
    }

    _positionStream?.cancel();

    _positionStream =
        Geolocator.getPositionStream(
          locationSettings: LocationSettings(
            accuracy: LocationAccuracy.best,
            distanceFilter: 5,
          ),
        ).listen(
          (Position position) {
            setState(() {
              _currentPosition = position;
            });

            List<Map<String, dynamic>> calculatedList = [];
            for (var clinic in _klinikList) {
              double distanceInMeters = Geolocator.distanceBetween(
                _currentPosition!.latitude,
                _currentPosition!.longitude,
                clinic['lat'],
                clinic['lng'],
              );
              var newClinic = Map<String, dynamic>.from(clinic);
              newClinic['distance'] = distanceInMeters;
              calculatedList.add(newClinic);
            }

            calculatedList.sort(
              (a, b) => a['distance'].compareTo(b['distance']),
            );
            setState(() {
              _sortedKlinikList = calculatedList;
            });
            _applyFilter();
            _moveCameraToUser();
          },
          onError: (error) {
            print('Error dalam stream lokasi: $error');
          },
        );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _positionStream?.cancel();
    super.dispose();
  }

  // GANTI FUNGSI INI
  List<Map<String, dynamic>> _filterOpenClinics(
    List<Map<String, dynamic>> clinics,
  ) {
    return clinics.where((clinic) {
      // 1. Hitung status real-time untuk klinik ini
      final statusData = _getRealTimeStatus(clinic['jam']);
      final String currentStatus = statusData['text'];

      // 2. Ambil hanya yang statusnya 'Buka' atau 'Segera Tutup'
      // (Kita anggap 'Segera Tutup' masih bisa dibooking)
      return currentStatus == 'Buka' || currentStatus == 'Segera Tutup';
    }).toList();
  }

  List<Map<String, dynamic>> _filterNearestClinics(
    List<Map<String, dynamic>> clinics,
  ) {
    return List.from(clinics)
      ..sort((a, b) => a['distance'].compareTo(b['distance']));
  }

  void _applyFilter() {
    List<Map<String, dynamic>> filteredList = List.from(_sortedKlinikList);

    final query = _searchController.text.toLowerCase();
    if (query.isNotEmpty) {
      filteredList = filteredList.where((clinic) {
        return clinic['nama'].toLowerCase().contains(query) ||
            clinic['alamat'].toLowerCase().contains(query);
      }).toList();
    }

    switch (_filterType) {
      case 'open':
        filteredList = _filterOpenClinics(filteredList);
        break;
      case 'nearest':
        filteredList = _filterNearestClinics(filteredList);
        break;
      default:
        break;
    }

    setState(() {
      _filteredKlinikList = filteredList;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildHeader(),
              // --- REVISI 3: Tabs dipindah ke ATAS Map (di bawah header) ---
              _buildTabs(),
              // ---------------------------------------------------------
              _buildMapSection(),
              _selectedTabIndex == 0
                  ? _buildBuatJadwalContent()
                  : _buildBookingTerjadwalContent(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildHeader() {
    return HeaderWithPolkaDots(
      // --- REVISI 1: Hapus Callback BackButton ---
      onFilterPressed: () => _showFilterDialog(),
      searchController: _searchController,
    );
  }

  // GANTI FUNGSI _showFilterDialog YANG LAMA DENGAN INI
  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          // Hilangkan default padding agar item bisa memenuhi lebar dialog
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          // Hilangkan Title (Judul)
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildFilterOption("Semua Klinik", "all"),
              const Divider(height: 1, thickness: 0.5), // Garis pemisah
              _buildFilterOption("Ketersediaan (Sedang Buka)", "open"),
              const Divider(height: 1, thickness: 0.5), // Garis pemisah
              _buildFilterOption("Terdekat", "nearest"),
            ],
          ),
          // Hilangkan Actions (Tombol Batal/Terapkan)
        );
      },
    );
  }

  // TAMBAHKAN FUNGSI HELPER INI DI BAWAHNYA
  Widget _buildFilterOption(String label, String value) {
    final bool isSelected = _filterType == value;

    return InkWell(
      onTap: () {
        // 1. Update state filter
        setState(() {
          _filterType = value;
        });
        // 2. Terapkan filter ke list
        _applyFilter();
        // 3. Tutup dialog langsung
        Navigator.of(context).pop();
      },
      child: Container(
        width: double.infinity, // Agar area klik memenuhi lebar
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Instrument Sans',
                fontSize: 16,
                // Beri warna biru jika opsi ini sedang aktif
                color: isSelected ? const Color(0xFF2158A1) : Colors.black87,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
            // Opsional: Tampilkan centang jika dipilih
            if (isSelected)
              const Icon(Icons.check, color: Color(0xFF2158A1), size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildMapSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 10.0),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Color.fromARGB(255, 104, 163, 241),
            width: 2,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 240,
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: _currentPosition != null
                          ? LatLng(
                              _currentPosition!.latitude,
                              _currentPosition!.longitude,
                            )
                          : const LatLng(-6.200000, 106.816666),
                      initialZoom: 12,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                        subdomains: const ['a', 'b', 'c'],
                        userAgentPackageName: 'com.example.dentalink',
                      ),
                      MarkerLayer(markers: _buildMarkers()),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  List<Marker> _buildMarkers() {
    List<Marker> markers = [];

    if (_currentPosition != null) {
      try {
        markers.add(
          Marker(
            point: LatLng(
              _currentPosition!.latitude,
              _currentPosition!.longitude,
            ),
            width: 30,
            height: 30,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.blue,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Icon(Icons.location_pin, color: Colors.white, size: 20),
            ),
          ),
        );
      } catch (e) {
        print('Error saat membuat marker pengguna: $e');
      }
    }

    for (var clinic in _sortedKlinikList) {
      try {
        markers.add(
          Marker(
            point: LatLng(clinic['lat'], clinic['lng']),
            width: 35,
            height: 35,
            child: Container(
              width: 35,
              height: 35,
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.8),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(
                Icons.local_hospital,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
        );
      } catch (e) {
        print('Error saat membuat marker klinik: $e');
      }
    }

    return markers;
  }

  // GANTI FUNGSI _buildTabs YANG LAMA DENGAN INI
  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 35.0, vertical: 10.0),
      child: Container(
        height: 36,
        decoration: BoxDecoration(
          color: Colors.grey[200], // Warna background abu-abu untuk wadah utama
          borderRadius: BorderRadius.circular(10.0),
        ),
        child: Row(
          children: [
            // Tab 1: Buat Jadwal Booking
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _selectedTabIndex = 0),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10.0),
                    // Jika aktif: Pakai Gradasi. Jika tidak: Transparan
                    gradient: _selectedTabIndex == 0
                        ? const LinearGradient(
                            colors: [
                              Color(0xFF2158A1), // Biru Tua
                              Color(0xFF4DAFFF), // Biru Muda
                            ],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          )
                        : null,
                    color: _selectedTabIndex == 0 ? null : Colors.transparent,
                  ),
                  child: Center(
                    child: Text(
                      "Buat Jadwal Booking",
                      style: TextStyle(
                        fontFamily: 'Instrument Sans',
                        fontWeight: FontWeight.w400,
                        fontSize: 13,
                        // Jika aktif: Putih. Jika tidak: Biru/Abu (sesuai gambar)
                        color: _selectedTabIndex == 0
                            ? Colors.white
                            : const Color(0xFF4DAFFF),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Tab 2: Booking Terjadwal
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _selectedTabIndex = 1),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10.0),
                    // Jika aktif: Pakai Gradasi. Jika tidak: Transparan
                    gradient: _selectedTabIndex == 1
                        ? const LinearGradient(
                            colors: [Color(0xFF2158A1), Color(0xFF4DAFFF)],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          )
                        : null,
                    color: _selectedTabIndex == 1 ? null : Colors.transparent,
                  ),
                  child: Center(
                    child: Text(
                      "Booking Terjadwal",
                      style: TextStyle(
                        fontFamily: 'Instrument Sans',
                        fontWeight: FontWeight.w400,
                        fontSize: 13,
                        // Jika aktif: Putih. Jika tidak: Biru/Abu
                        color: _selectedTabIndex == 1
                            ? Colors.white
                            : const Color(0xFF4DAFFF),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // HAPUS FUNGSI _buildTabButton KARENA TIDAK DIPAKAI LAGI

  // HAPUS FUNGSI _buildTabButton KARENA TIDAK DIPAKAI LAGI

  Widget _buildBuatJadwalContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // --- REVISI 4: Hilangkan Header Text "Klinik Terdekat" ---
        // _buildListHeader(), // <-- Dihapus
        _buildClinicListView(),
      ],
    );
  }

  Widget _buildBookingTerjadwalContent() {
    return Container(
      padding: const EdgeInsets.all(50),
      child: Center(
        child: Text(
          "Tidak ada booking terjadwal.",
          style: TextStyle(
            fontFamily: 'Instrument Sans',
            fontSize: 16,
            color: Colors.grey,
          ),
        ),
      ),
    );
  }

  Widget _buildClinicListView() {
    return ListView.builder(
      itemCount: _filteredKlinikList.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 6),
      itemBuilder: (context, index) {
        final clinic = _filteredKlinikList[index];
        final distance = clinic.containsKey('distance')
            ? (clinic['distance'] / 1000).toStringAsFixed(1)
            : '...';
        return _buildClinicCard(clinic, distance);
      },
    );
  }

  Widget _buildClinicCard(Map<String, dynamic> clinic, String distance) {
    final jam = clinic['jam'];

    // Ganti dengan hitungan real-time:
    final statusData = _getRealTimeStatus(clinic['jam']);
    final String statusText = statusData['text'];
    final Color statusColor = statusData['color'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.25),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ListTile(
          contentPadding: EdgeInsets.all(16),
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(16.0),
            child: Container(
              width: 70,
              height: 180,
              child: Image.asset(
                clinic['image'],
                width: 60,
                height: 140,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 100,
                    height: 140,
                    color: Colors.grey.shade200,
                    child: const Icon(
                      Icons.local_hospital,
                      color: Colors.grey,
                      size: 45,
                    ),
                  );
                },
              ),
            ),
          ),
          title: Text(
            clinic['nama'],
            style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: Colors.black,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    "~$distance km • $jam • ",
                    style: TextStyle(
                      fontFamily: 'Istok Web',
                      fontWeight: FontWeight.w400,
                      fontSize: 13,
                      color: Colors.black,
                    ),
                  ),
                  Text(
                    statusText,
                    style: TextStyle(
                      fontFamily: 'Istok Web',
                      fontSize: 13,
                      color: statusColor,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                clinic['alamat'],
                style: TextStyle(
                  fontFamily: 'Instrument Sans',
                  fontWeight: FontWeight.w400,
                  fontSize: 13,
                  color: Colors.black,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          trailing: null,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DateBookingScreen(clinicData: clinic),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(
            icon: Icons.home_outlined,
            label: 'Home',
            onTap: () {
              /* Navigasi ke Home */
            },
          ),
          _buildNavItem(
            icon: Icons.assignment_outlined,
            label: 'Konsultasi',
            onTap: () {
              /* Navigasi ke Konsultasi */
            },
          ),
          _buildActiveNavItem(
            icon: Icons.calendar_today_outlined,
            label: 'Booking',
          ),
          _buildNavItem(
            icon: Icons.school_outlined,
            label: 'Edukasi',
            onTap: () {
              /* Navigasi ke Edukasi */
            },
          ),
          _buildNavItem(
            icon: Icons.person_outline,
            label: 'Profil',
            onTap: () {
              /* Navigasi ke Profil */
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [Icon(icon, color: Colors.black, size: 26)],
        ),
      ),
    );
  }

  Widget _buildActiveNavItem({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2158A1), Color(0xFF4DAFFF)],
        ),
        borderRadius: BorderRadius.circular(15.0),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 26),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              fontFamily: 'Instrument Sans',
            ),
          ),
        ],
      ),
    );
  }
} // Penutup _KlinikListScreenState

// Class untuk membuat pola polkadot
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

// Widget untuk header dengan polkadot
class HeaderWithPolkaDots extends StatelessWidget {
  // --- REVISI 1: Hapus onBackButtonPressed ---
  final VoidCallback onFilterPressed;
  final TextEditingController? searchController;

  const HeaderWithPolkaDots({
    super.key,
    // --- REVISI 1: Hapus required this.onBackButtonPressed ---
    required this.onFilterPressed,
    this.searchController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(25.0),
          bottomRight: Radius.circular(25.0),
        ),
        gradient: LinearGradient(
          colors: [
            Color(0xFF2158A1), // Biru tua
            Color.fromARGB(255, 127, 184, 248), // Biru muda
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.0, 1.0],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(40.0),
                bottomRight: Radius.circular(40.0),
              ),
              child: CustomPaint(
                size: Size(double.infinity, 200),
                painter: PolkaDotPainter(),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- REVISI 1: Hapus Row tombol kembali ---
              const SizedBox(height: 17),
              Text(
                "Booking Klinik",
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // --- REVISI 2: Gunakan Expanded agar tidak overflow di layar sempit ---
                    Expanded(
                      child: Container(
                        // width dihapus agar mengikuti Expanded
                        height: 37,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: searchController,
                                style: TextStyle(fontFamily: 'Instrument Sans'),
                                textAlignVertical: TextAlignVertical.center,
                                decoration: InputDecoration(
                                  hintText: "Search",
                                  hintStyle: TextStyle(
                                    fontFamily: 'Instrument Sans',
                                    fontWeight: FontWeight.w500,
                                    color: Colors.grey,
                                  ),
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.zero,
                                  prefixIcon: const Icon(
                                    Icons.search,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Container(
                      width: 37,
                      height: 37,
                      decoration: BoxDecoration(
                        color: Color.fromARGB(255, 249, 249, 249),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: IconButton(
                        onPressed: onFilterPressed,
                        icon: const Icon(Icons.filter_list, color: Colors.blue),
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
