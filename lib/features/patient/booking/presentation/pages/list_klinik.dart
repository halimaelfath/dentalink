import 'dart:async';
import 'package:dentalink/core/services/clinic_service.dart';
import 'package:dentalink/core/services/api_service.dart';
import 'package:dentalink/core/models/clinic.dart';
// ignore_for_file: prefer_final_fields, deprecated_member_use, empty_catches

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
  String _loadingMessage = "Mencari lokasi dan memuat klinik...";
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  StreamSubscription<Position>? _positionStream;
  bool _isMapReady = false;

  // Filter states
  String _filterType = 'all';

  /// List utama data klinik (diisi dari API)
  List<Map<String, dynamic>> _klinikList = [];

  /// Hasil perhitungan jarak & sorting
  List<Map<String, dynamic>> _sortedKlinikList = [];

  /// List akhir yang sudah difilter (search + filter)
  List<Map<String, dynamic>> _filteredKlinikList = [];

  int _selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);

    // Mulai dengan load data klinik (API) terlebih dahulu
    Future.delayed(const Duration(milliseconds: 300), () {
      _loadClinics();
    });
  }

  /// =======================
  ///  BAGIAN API KLINIK
  /// =======================
  /// Implementasi sesuai dokumentasi:
  /// GET /api/clinics
  /// Menggunakan ClinicService.getClinics()

  Future<void> _loadClinics() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _loadingMessage = "Memuat data klinik...";
    });

    try {
      // Ambil data dari backend
      final List<Clinic> clinics = await ClinicService.getClinics();

      if (!mounted) return;

      // Mapping ke struktur Map<String, dynamic> yang sudah dipakai di UI
      _klinikList = clinics.map((c) {
        return {
          'id': c.clinicId,
          'nama': c.name ?? 'Klinik',
          'alamat': c.address ?? '-',
          'lat': c.latitude ?? -6.200000,
          'lng': c.longitude ?? 106.816666,
          'jam': '07:00-19:00',
        };
      }).toList();

      // Setelah data klinik ada, hitung jarak & sorting
      await _getUserLocationAndSortList();
      _startLocationStream();
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _loadingMessage = e.message;
        _sortedKlinikList = [];
        _filteredKlinikList = [];
      });

      // Tampilkan snackbar error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.message}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _loadingMessage =
            "Gagal memuat data klinik. Periksa koneksi internet Anda.";
        _sortedKlinikList = [];
        _filteredKlinikList = [];
      });

      // Tampilkan snackbar error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat data klinik: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  /// Refresh data klinik (untuk pull-to-refresh)
  Future<void> _refreshClinics() async {
    try {
      // Ambil data dari backend sesuai dokumentasi
      final List<Clinic> clinics = await ClinicService.getClinics();

      if (!mounted) return;

      // Mapping ke struktur Map<String, dynamic> yang sudah dipakai di UI
      _klinikList = clinics.map((c) {
        return {
          'id': c.clinicId,
          'nama': c.name ?? 'Klinik',
          'alamat': c.address ?? '-',
          'lat': c.latitude ?? -6.200000, // fallback kalau null
          'lng': c.longitude ?? 106.816666,
          'jam': '07:00-19:00',
        };
      }).toList();

      // Setelah data klinik ada, baru hitung jarak & sorting
      await _getUserLocationAndSortList();
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() {
        _sortedKlinikList = [];
        _filteredKlinikList = [];
      });

      // Tampilkan snackbar error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.message}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _sortedKlinikList = [];
        _filteredKlinikList = [];
      });

      // Tampilkan snackbar error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Gagal memperbarui data klinik. Periksa koneksi internet Anda.',
            ),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  /// =======================
  ///  LOGIKA STATUS BUKA
  /// =======================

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
        // Cek jika mau tutup (misal kurang dari 60 menit lagi)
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

  void _onSearchChanged() {
    _applyFilter();
  }

  /// =======================
  ///  LOKASI & JARAK
  /// =======================

  Future<void> _getUserLocationAndSortList() async {
    // jika belum ada data klinik sama sekali
    if (_klinikList.isEmpty) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _sortedKlinikList = [];
          _filteredKlinikList = [];
        });
      }
      return;
    }

    // 1. DEFAULT DATA (kalau GPS gagal, tetap pakai list apa adanya tanpa distance)
    // Pastikan setiap item punya distance null untuk menghindari error
    List<Map<String, dynamic>> defaultList = _klinikList.map((clinic) {
      var newClinic = Map<String, dynamic>.from(clinic);
      if (!newClinic.containsKey('distance')) {
        newClinic['distance'] = null; // Tidak ada distance jika GPS gagal
      }
      return newClinic;
    }).toList();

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

      _currentPosition = await _getAccurateCurrentPosition();

      if (_currentPosition != null) {
        // Hitung jarak tiap klinik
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

        // Sort berdasarkan jarak
        calculatedList.sort((a, b) {
          final distA = a['distance'] ?? double.infinity;
          final distB = b['distance'] ?? double.infinity;
          return distA.compareTo(distB);
        });

        if (mounted) {
          setState(() {
            _sortedKlinikList = calculatedList;
            _isLoading = false;
          });
          _applyFilter();
          // Hanya pindahkan kamera jika map sudah siap
          if (_isMapReady) {
            _moveCameraToUser();
          }
        }
      } else {
        throw Exception('Gagal mendapatkan posisi (null)');
      }
    } catch (e) {
      if (!mounted) return;

      // PASTIKAN data tetap tampil meskipun GPS gagal
      setState(() {
        _sortedKlinikList = defaultList;
        _isLoading = false;
      });

      _applyFilter();

      // Tampilkan pesan info bahwa GPS tidak tersedia (optional)
      if (mounted && _currentPosition == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Lokasi tidak tersedia. Menampilkan semua klinik.'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<Position?> _getAccurateCurrentPosition() async {
    try {
      // 1. Coba last known position dulu
      Position? lastKnownPosition = await Geolocator.getLastKnownPosition();

      if (lastKnownPosition != null) {
        return lastKnownPosition;
      }

      // 2. Kalau tidak ada, minta lokasi baru (dibatasi 5 detik)
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 5),
      );
    } catch (e) {
      return null;
    }
  }

  /// Fungsi untuk langsung fokus ke lokasi user tanpa recalculate jarak
  void _focusToUserLocation() {
    if (_currentPosition != null && _isMapReady) {
      try {
        // Langsung pindahkan kamera ke lokasi user dengan zoom yang pas
        _mapController.move(
          LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
          15.0,
        );
      } catch (e) {
        // Jika map belum siap, tunggu sebentar lalu coba lagi
        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted && _isMapReady && _currentPosition != null) {
            try {
              _mapController.move(
                LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
                15.0,
              );
            } catch (e2) {
              // Silently fail
            }
          }
        });
      }
    } else if (_currentPosition == null) {
      // Jika belum ada lokasi, coba ambil dulu
      _getUserLocationAndSortList().then((_) {
        if (_currentPosition != null && _isMapReady) {
          Future.delayed(const Duration(milliseconds: 300), () {
            if (mounted) {
              _focusToUserLocation();
            }
          });
        }
      });
    }
  }

  void _moveCameraToUser() {
    if (_currentPosition != null && _isMapReady) {
      try {
        // Cek apakah ada klinik terdekat
        if (_sortedKlinikList.isNotEmpty) {
          // Ambil klinik terdekat (index 0)
          final nearestClinic = _sortedKlinikList[0];
          final clinicLat = nearestClinic['lat'] as double;
          final clinicLng = nearestClinic['lng'] as double;

          // Hitung bounds yang mencakup user dan klinik terdekat
          final userLat = _currentPosition!.latitude;
          final userLng = _currentPosition!.longitude;

          // Tentukan min/max lat dan lng
          final minLat = userLat < clinicLat ? userLat : clinicLat;
          final maxLat = userLat > clinicLat ? userLat : clinicLat;
          final minLng = userLng < clinicLng ? userLng : clinicLng;
          final maxLng = userLng > clinicLng ? userLng : clinicLng;

          // Buat bounds dengan padding untuk memastikan marker terlihat
          final bounds = LatLngBounds(
            LatLng(minLat, minLng),
            LatLng(maxLat, maxLng),
          );

          // Fit camera dengan bounds, tambahkan padding
          _mapController.fitCamera(
            CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(50)),
          );
        } else {
          // Jika tidak ada klinik, hanya fokus ke user
          _mapController.move(
            LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
            15.0,
          );
        }
      } catch (e) {
        // Map belum siap, coba lagi setelah delay
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted && _isMapReady && _currentPosition != null) {
            try {
              // Cek apakah ada klinik terdekat
              if (_sortedKlinikList.isNotEmpty) {
                final nearestClinic = _sortedKlinikList[0];
                final clinicLat = nearestClinic['lat'] as double;
                final clinicLng = nearestClinic['lng'] as double;

                final userLat = _currentPosition!.latitude;
                final userLng = _currentPosition!.longitude;

                final minLat = userLat < clinicLat ? userLat : clinicLat;
                final maxLat = userLat > clinicLat ? userLat : clinicLat;
                final minLng = userLng < clinicLng ? userLng : clinicLng;
                final maxLng = userLng > clinicLng ? userLng : clinicLng;

                final bounds = LatLngBounds(
                  LatLng(minLat, minLng),
                  LatLng(maxLat, maxLng),
                );

                _mapController.fitCamera(
                  CameraFit.bounds(
                    bounds: bounds,
                    padding: const EdgeInsets.all(50),
                  ),
                );
              } else {
                _mapController.move(
                  LatLng(
                    _currentPosition!.latitude,
                    _currentPosition!.longitude,
                  ),
                  15.0,
                );
              }
            } catch (e2) {}
          }
        });
      }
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
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.best,
            distanceFilter: 5,
          ),
        ).listen((Position position) {
          _currentPosition = position;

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

          if (mounted) {
            setState(() {
              _sortedKlinikList = calculatedList;
            });
            _applyFilter();
            // Hanya pindahkan kamera jika map sudah siap
            if (_isMapReady) {
              _moveCameraToUser();
            }
          }
        }, onError: (error) {});
  }

  @override
  void dispose() {
    _searchController.dispose();
    _positionStream?.cancel();
    super.dispose();
  }

  /// =======================
  ///  FILTERING
  /// =======================

  List<Map<String, dynamic>> _filterOpenClinics(
    List<Map<String, dynamic>> clinics,
  ) {
    return clinics.where((clinic) {
      final statusData = _getRealTimeStatus(clinic['jam']);
      final String currentStatus = statusData['text'];
      return currentStatus == 'Buka' || currentStatus == 'Segera Tutup';
    }).toList();
  }

  List<Map<String, dynamic>> _filterNearestClinics(
    List<Map<String, dynamic>> clinics,
  ) {
    return List.from(clinics)..sort((a, b) {
      final distA = a['distance'] ?? double.infinity;
      final distB = b['distance'] ?? double.infinity;
      return distA.compareTo(distB);
    });
  }

  void _applyFilter() {
    List<Map<String, dynamic>> filteredList = List.from(_sortedKlinikList);

    final query = _searchController.text.toLowerCase().trim();
    if (query.isNotEmpty) {
      filteredList = filteredList.where((clinic) {
        final nama = clinic['nama']?.toString().toLowerCase() ?? '';
        final alamat = clinic['alamat']?.toString().toLowerCase() ?? '';
        return (nama.isNotEmpty && nama.contains(query)) ||
            (alamat.isNotEmpty && alamat.contains(query));
      }).toList();
    }

    switch (_filterType) {
      case 'open':
        filteredList = _filterOpenClinics(filteredList);
        break;
      case 'nearest':
        // Hanya sort berdasarkan distance jika ada distance
        filteredList = _filterNearestClinics(filteredList);
        break;
      default:
        break;
    }

    setState(() {
      _filteredKlinikList = filteredList;
    });
  }

  /// =======================
  ///  BUILD UI
  /// =======================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: _isLoading
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 12),
                    Text(_loadingMessage),
                  ],
                ),
              )
            : RefreshIndicator(
                onRefresh: _refreshClinics,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      _buildMapSection(),
                      _selectedTabIndex == 0
                          ? _buildBuatJadwalContent()
                          : _buildBookingTerjadwalContent(),
                    ],
                  ),
                ),
              ),
      ),
      floatingActionButton: !_isLoading
          ? FloatingActionButton(
              onPressed: _focusToUserLocation,
              child: const Icon(Icons.my_location),
            )
          : null,
    );
  }

  Widget _buildMapSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 0),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color.fromARGB(255, 104, 163, 241),
            width: 2,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 240,
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _currentPosition != null
                    ? LatLng(
                        _currentPosition!.latitude,
                        _currentPosition!.longitude,
                      )
                    : const LatLng(-6.200000, 106.816666),
                initialZoom: 12,
                onMapReady: () {
                  // Set flag bahwa map sudah siap
                  _isMapReady = true;
                  // Pindahkan kamera ke lokasi user jika ada
                  if (_currentPosition != null) {
                    Future.delayed(const Duration(milliseconds: 100), () {
                      if (mounted) {
                        _moveCameraToUser();
                      }
                    });
                  }
                },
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
    // Return empty list jika map belum siap untuk menghindari error di web
    if (!_isMapReady) {
      return [];
    }

    List<Marker> markers = [];

    if (_currentPosition != null) {
      try {
        final userMarker = Marker(
          point: LatLng(
            _currentPosition!.latitude,
            _currentPosition!.longitude,
          ),
          width: 30,
          height: 30,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFD32F2F), // merah untuk lokasi user
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: const Icon(
              Icons.location_pin,
              color: Colors.white,
              size: 20,
            ),
          ),
        );
        markers.add(userMarker);
      } catch (e) {
        // Silently fail untuk web compatibility
      }
    }

    for (var clinic in _sortedKlinikList) {
      try {
        // Validasi koordinat sebelum membuat marker
        final lat = clinic['lat'];
        final lng = clinic['lng'];

        // Skip jika koordinat null atau tidak valid
        if (lat == null || lng == null) continue;

        var latValue = lat is double
            ? lat
            : (lat is num ? lat.toDouble() : null);
        var lngValue = lng is double
            ? lng
            : (lng is num ? lng.toDouble() : null);

        if (latValue == null || lngValue == null) continue;

        // Deteksi dan perbaiki koordinat yang terbalik
        // Untuk Indonesia: lat valid range -11 to 6, lng valid range 95 to 141
        // Jika "lat" berada dalam range longitude Indonesia (95-141)
        // dan "lng" berada dalam range latitude Indonesia (-11 to 6),
        // maka koordinat kemungkinan terbalik
        final isLatInLngRange = latValue >= 95 && latValue <= 141;
        final isLngInLatRange = lngValue >= -11 && lngValue <= 6;
        final isLatInLatRange = latValue >= -11 && latValue <= 6;
        final isLngInLngRange = lngValue >= 95 && lngValue <= 141;

        // Jika koordinat terbalik (lat sebenarnya lng dan sebaliknya)
        if (isLatInLngRange &&
            isLngInLatRange &&
            !(isLatInLatRange && isLngInLngRange)) {
          // Swap koordinat
          final temp = latValue;
          latValue = lngValue;
          lngValue = temp;
        }

        // Validasi range koordinat final
        // Untuk Indonesia: lat sekitar -11 to 6, lng sekitar 95 to 141
        if (latValue < -90 ||
            latValue > 90 ||
            lngValue < -180 ||
            lngValue > 180) {
          continue;
        }

        final clinicMarker = Marker(
          point: LatLng(latValue, lngValue),
          width: 35,
          height: 35,
          child: Container(
            width: 35,
            height: 35,
            decoration: BoxDecoration(
              color: const Color(0xFF4AA3FF), // biru terang
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: const Icon(
              Icons.local_hospital,
              color: Colors.white,
              size: 18,
            ),
          ),
        );
        markers.add(clinicMarker);
      } catch (e) {
        // Silently fail untuk web compatibility
      }
    }

    return markers;
  }

  Widget _buildBuatJadwalContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [_buildClinicListView()],
    );
  }

  Widget _buildBookingTerjadwalContent() {
    return Container(
      padding: const EdgeInsets.all(50),
      child: const Center(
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
    if (_filteredKlinikList.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(50),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.local_hospital_outlined,
                size: 64,
                color: Colors.grey,
              ),
              const SizedBox(height: 16),
              Text(
                _klinikList.isEmpty
                    ? "Tidak ada klinik tersedia"
                    : "Tidak ada klinik yang sesuai dengan filter",
                style: const TextStyle(
                  fontFamily: 'Instrument Sans',
                  fontSize: 16,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: _filteredKlinikList.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 6),
      itemBuilder: (context, index) {
        final clinic = _filteredKlinikList[index];
        String distance;
        if (clinic.containsKey('distance') && clinic['distance'] != null) {
          distance = (clinic['distance'] / 1000).toStringAsFixed(1);
        } else {
          distance = '-';
        }
        return _buildClinicCard(clinic, distance);
      },
    );
  }

  Widget _buildClinicCard(Map<String, dynamic> clinic, String distance) {
    final jam = clinic['jam'];
    final statusData = _getRealTimeStatus(jam);
    final String statusText = statusData['text'];
    final Color statusColor = statusData['color'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DateBookingScreen(clinicData: clinic),
              ),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3F2FD), // biru muda
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.local_hospital,
                          color: Color(0xFF2158A1), // biru utama
                          size: 32,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            clinic['nama'],
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                distance != '-' ? "~$distance km • " : "",
                                style: const TextStyle(
                                  fontFamily: 'Istok Web',
                                  fontWeight: FontWeight.w400,
                                  fontSize: 13,
                                  color: Colors.black,
                                ),
                              ),
                              Text(
                                "$jam • ",
                                style: const TextStyle(
                                  fontFamily: 'Istok Web',
                                  fontWeight: FontWeight.w400,
                                  fontSize: 13,
                                  color: Colors.black,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  statusText,
                                  style: TextStyle(
                                    fontFamily: 'Istok Web',
                                    fontSize: 12,
                                    color: statusColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            clinic['alamat'],
                            style: const TextStyle(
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
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Class untuk membuat pola polkadot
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

/// Widget untuk header dengan polkadot
class HeaderWithPolkaDots extends StatelessWidget {
  final VoidCallback onFilterPressed;
  final TextEditingController? searchController;

  const HeaderWithPolkaDots({
    super.key,
    required this.onFilterPressed,
    this.searchController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 10),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(25.0),
          bottomRight: Radius.circular(25.0),
        ),
        gradient: LinearGradient(
          colors: [Color(0xFF2158A1), Color.fromARGB(255, 127, 184, 248)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.0, 1.0],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(40.0),
                bottomRight: Radius.circular(40.0),
              ),
              child: CustomPaint(
                size: const Size(double.infinity, 200),
                painter: PolkaDotPainter(),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 17),
              const Text(
                "Booking Klinik",
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Expanded(
                      child: Container(
                        height: 37,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: StatefulBuilder(
                          builder: (context, setState) {
                            return Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: searchController,
                                    onChanged: (value) {
                                      setState(() {});
                                    },
                                    style: const TextStyle(
                                      fontFamily: 'Instrument Sans',
                                    ),
                                    textAlignVertical: TextAlignVertical.center,
                                    decoration: InputDecoration(
                                      hintText: "Search",
                                      hintStyle: const TextStyle(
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
                                      suffixIcon:
                                          searchController != null &&
                                              searchController!.text.isNotEmpty
                                          ? IconButton(
                                              icon: const Icon(
                                                Icons.clear,
                                                size: 18,
                                              ),
                                              color: Colors.grey,
                                              onPressed: () {
                                                searchController!.clear();
                                                setState(() {});
                                              },
                                            )
                                          : null,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Container(
                      width: 37,
                      height: 37,
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 249, 249, 249),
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
