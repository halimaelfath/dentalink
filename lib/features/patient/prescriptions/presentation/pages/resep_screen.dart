import 'package:flutter/material.dart';
import 'resep_detail_screen.dart';

class ResepDokterPage extends StatefulWidget {
  const ResepDokterPage({super.key});

  @override
  State<ResepDokterPage> createState() => _ResepDokterPageState();
}

class _ResepDokterPageState extends State<ResepDokterPage> {
  final resepList = [
    {
      'nama': 'dr. Bagas Sumanto',
      'spesialis': 'Spesialis Konservasi Gigi',
      'tanggal': '21/10/2025',
      'judul': 'Resep Digital untuk Gigi Berlubang',
    },
    {
      'nama': 'dr. Sudirmo Jonoyoso',
      'spesialis': 'Spesialis Behel',
      'tanggal': '21/10/2025',
      'judul': 'Resep Digital untuk Nyeri Gigi',
    },
    {
      'nama': 'dr. Sudirmo Jonoyoso',
      'spesialis': 'Spesialis Behel',
      'tanggal': '21/10/2025',
      'judul': 'Resep Digital untuk Nyeri Gigi',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 34),
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF4DAFFF),
                    Color(0xFF3D8FE5),
                    Color(0xFF2158A1),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: DotPatternPainter()),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(width: 4),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              "Resep Dokter",
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 30,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              "Anda mendapatkan resep dari dokter",
                              style: TextStyle(
                                fontFamily: 'InstrumentSans',
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        padding: const EdgeInsets.all(10),
                        child: const Icon(
                          Icons.note_alt_outlined,
                          color: Color(0xFF2158A1),
                          size: 25,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // LIST
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 20,
                ),
                separatorBuilder: (_, _) =>
                    const Divider(height: 36, color: Colors.black12),
                itemCount: resepList.length,
                itemBuilder: (context, index) {
                  final resep = resepList[index];
                  return _ResepCard(
                    nama: resep['nama']!,
                    spesialis: resep['spesialis']!,
                    tanggal: resep['tanggal']!,
                    judul: resep['judul']!,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ResepDetailPage(
                            nama: resep['nama']!,
                            spesialis: resep['spesialis']!,
                            judul: resep['judul']!,
                          ),
                        ),
                      );
                    },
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

// ===================================================================
// CARD UNTUK ITEM RESEP (sudah diperbarui tombolnya)
// ===================================================================
class _ResepCard extends StatelessWidget {
  final String nama;
  final String spesialis;
  final String tanggal;
  final String judul;
  final VoidCallback onTap;

  const _ResepCard({
    required this.nama,
    required this.spesialis,
    required this.tanggal,
    required this.judul,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 116, 172, 199),
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(6),
              child: const CircleAvatar(
                radius: 25,
                backgroundImage: NetworkImage(
                  'https://cdn-icons-png.flaticon.com/512/3774/3774299.png',
                ),
                backgroundColor: Colors.transparent,
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nama,
                    style: const TextStyle(
                      fontFamily: 'InstrumentSans',
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    spesialis,
                    style: const TextStyle(
                      fontFamily: 'IstokWeb',
                      fontWeight: FontWeight.w400,
                      fontSize: 16,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              tanggal,
              style: const TextStyle(
                fontFamily: 'InstrumentSans',
                fontWeight: FontWeight.w400,
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // ✅ Tombol sudah diseragamkan seperti di ResepDetailPage
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4DAFFF),
              minimumSize: const Size(double.infinity, 45),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: onTap,
            icon: const Icon(Icons.link, color: Colors.white, size: 18),
            label: Text(
              judul,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                fontFamily: 'InstrumentSans',
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ===================================================================
// POLA TITIK GRADIENT
// ===================================================================
class DotPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
          .withValues(alpha: 0.1) // titik lebih lembut
      ..style = PaintingStyle.fill;

    const double spacingX = 18; // jarak antar titik horizontal
    const double spacingY = 18; // jarak antar titik vertikal
    const double radius = 1.2; // ukuran titik

    // Geser sedikit biar pola tidak mulai di pojok kiri atas
    for (double y = spacingY / 2; y < size.height; y += spacingY) {
      for (double x = spacingX / 2; x < size.width; x += spacingX) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
