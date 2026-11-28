import 'package:flutter/material.dart';
import 'package:dentalink/core/constants/resep_model.dart';
import 'package:dentalink/core/services/resep_service.dart';
import 'package:dentalink/core/services/auth_service.dart';
import 'resep_detail_screen.dart';

class ResepDokterPage extends StatefulWidget {
  const ResepDokterPage({super.key});

  @override
  State<ResepDokterPage> createState() => _ResepDokterPageState();
}

class _ResepDokterPageState extends State<ResepDokterPage> {
  late Future<List<Resep>> _resepListFuture;
  final AuthService _authService = AuthService();
  final ResepService _resepService = ResepService();

  @override
  void initState() {
    super.initState();
    _resepListFuture = _fetchResepData();
  }

  Future<List<Resep>> _fetchResepData() async {
    try {
      final token = _authService.getAccessToken();
      final resepList = await _resepService.getAllResep(token: token);
      return resepList;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal memuat data resep: $e')));
      }
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        top: true,
        bottom: true,
        left: false,
        right: false,
        child: Column(
          children: [
            // ---------------- HEADER ----------------
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 25, 20, 35),
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: const AssetImage("assets/images/Gradient_Dot.png"),
                  fit: BoxFit.fill,
                  alignment: Alignment.topCenter,
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Icon(
                          Icons.arrow_back_ios_new,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        "Kembali",
                        style: TextStyle(
                          fontFamily: "Poppins",
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    "Resep Dokter",
                    style: TextStyle(
                      fontFamily: "Poppins",
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Resep yang anda peroleh dari dokter",
                    style: TextStyle(
                      fontFamily: "InstrumentSans",
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            // ---------------- LIST ----------------
            Expanded(
              child: FutureBuilder<List<Resep>>(
                future: _resepListFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 60,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Terjadi kesalahan: ${snapshot.error}',
                            style: const TextStyle(fontSize: 16),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _resepListFuture = _fetchResepData();
                              });
                            },
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    );
                  } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                    final resepList = snapshot.data!;
                    return ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: resepList.length,
                      itemBuilder: (context, index) {
                        return _buildResepCard(resepList[index], context);
                      },
                    );
                  } else {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.inbox_outlined,
                            size: 60,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Tidak ada resep ditemukan',
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        ],
                      ),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResepCard(Resep resep, BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ResepDetailPage(resep: resep),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFF3092E9).withValues(alpha: 0.5),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ---------------------------------------------
                // BAGIAN FOTO DOKTER (DIPERBAIKI)
                // ---------------------------------------------
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: 55,
                    height: 55,
                    decoration: BoxDecoration(
                      color:
                          Colors.blue[50], // Background biru muda biar cantik
                    ),
                    child: Image.network(
                      // LOGIKA: Jika fotoDokter null, pakai link Flaticon
                      resep.fotoDokter ??
                          'https://cdn-icons-png.flaticon.com/512/3774/3774299.png',
                      fit: BoxFit.cover,

                      // Loading State
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        );
                      },

                      // Error State (Jika link gambar rusak/tidak ada internet)
                      errorBuilder: (context, error, stackTrace) {
                        // Fallback terakhir jika gambar internet pun gagal loading
                        return const Icon(
                          Icons.person,
                          color: Color(0xFF1F74D9),
                        );
                      },
                    ),
                  ),
                ),

                // ---------------------------------------------
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        resep.namaDokter,
                        style: const TextStyle(
                          fontFamily: "InstrumentSans",
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        resep.spesialisasi,
                        style: const TextStyle(
                          fontFamily: "IstokWeb",
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  resep.tanggal,
                  style: const TextStyle(
                    fontFamily: "InstrumentSans",
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: const LinearGradient(
                  colors: [Color(0xFF1F74D9), Color(0xFF5AAFF7)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                resep.judulResep,
                style: const TextStyle(
                  fontFamily: "InstrumentSans",
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
