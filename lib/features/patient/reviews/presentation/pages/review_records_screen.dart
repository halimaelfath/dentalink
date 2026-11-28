import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'review_records_detail_screen.dart';

class RekamanUlasanPage extends StatelessWidget {
  const RekamanUlasanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final doctors = [
      {
        'name': 'dr. Bagas',
        'rating': '4/5',
        'image': 'assets/images/dokter1.png',
      },
      {
        'name': 'dr. Citra',
        'rating': '5/5',
        'image': 'assets/images/dokter2.png',
      },
      {
        'name': 'dr. Rendi',
        'rating': '5/5',
        'image': 'assets/images/dokter2.png',
      },
      {
        'name': 'dr. Bunga',
        'rating': '5/5',
        'image': 'assets/images/dokter2.png',
      },
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔙 Tombol kembali (hanya ikon)
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.arrow_back_ios,
                      color: Color(0xFF2158A1),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    "Rekaman Ulasan",
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF2158A1),
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // 🔍 Search bar + filter
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFF4DAFFF)),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.search, color: Colors.grey.shade400),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              decoration: InputDecoration(
                                hintText: "Search",
                                hintStyle: TextStyle(
                                  color: Colors.grey.shade400,
                                ),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    height: 45,
                    width: 45,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F2FD),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.filter_list,
                        color: Color(0xFF2158A1),
                      ),
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // 🧑‍⚕️ List Dokter
              Expanded(
                child: ListView.builder(
                  itemCount: doctors.length,
                  itemBuilder: (context, index) {
                    final doc = doctors[index];
                    return _DoctorCard(
                      name: doc['name']!,
                      rating: doc['rating']!,
                      imagePath: doc['image']!,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ReviewSummaryScreen(
                              name: doc['name']!,
                              rating: doc['rating']!,
                              imagePath: doc['image']!,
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
      ),
    );
  }
}

class _DoctorCard extends StatelessWidget {
  final String name;
  final String rating;
  final String imagePath;
  final VoidCallback onTap;

  const _DoctorCard({
    required this.name,
    required this.rating,
    required this.imagePath,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 7,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Foto dokter rounded square
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.asset(
              imagePath,
              height: 60,
              width: 60,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 16),

          // Info dokter
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xDD000000),
                  ),
                ),
                const SizedBox(height: 4),
                RichText(
                  text: TextSpan(
                    text: "Rating anda : ",
                    style: GoogleFonts.instrumentSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xDD000000),
                    ),
                    children: [
                      TextSpan(
                        text: rating,
                        style: GoogleFonts.instrumentSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF2158A1),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Tombol panah kanan
          GestureDetector(
            onTap: onTap,
            child: const Icon(
              Icons.chevron_right,
              color: Color(0xFF2158A1),
              size: 28,
            ),
          ),
        ],
      ),
    );
  }
}
