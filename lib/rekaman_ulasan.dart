import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class RekamanUlasan extends StatefulWidget {
  const RekamanUlasan({super.key});

  @override
  State<RekamanUlasan> createState() => _RekamanUlasanState();
}

class _RekamanUlasanState extends State<RekamanUlasan> {
  final List<Map<String, dynamic>> dokterList = [
    {"nama": "dr. Bagas", "rating": 4, "foto": "assets/images/2.png"},
    {"nama": "dr. Bagas", "rating": 5, "foto": "assets/images/doctor.png"},
    {"nama": "dr. Bagas", "rating": 5, "foto": "assets/images/doctor.png"},
    {"nama": "dr. Bagas", "rating": 5, "foto": "assets/images/doctor.png"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F9FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F9FF),
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          "Rekaman Ulasan",
          style: GoogleFonts.poppins(
            color: const Color(0xFF2158A1),
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            size: 20,
            color: Color(0xFF2158A1),
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            // 🔍 SEARCH BAR
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: Colors.grey),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: "Search",
                        hintStyle: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.filter_list,
                      color: Color(0xFF2158A1),
                    ),
                    onPressed: () {},
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // LIST REKAMAN
            Expanded(
              child: ListView.builder(
                itemCount: dokterList.length,
                itemBuilder: (context, index) {
                  final dokter = dokterList[index];
                  return _buildCard(dokter);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 📌 CARD REKAMAN DOKTER
  Widget _buildCard(Map<String, dynamic> dokter) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          // FOTO DOKTER
          CircleAvatar(radius: 28, backgroundImage: AssetImage(dokter["foto"])),

          const SizedBox(width: 14),

          // NAMA + RATING
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dokter["nama"],
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                RichText(
                  text: TextSpan(
                    text: "Rating anda : ",
                    style: GoogleFonts.poppins(
                      color: Colors.grey[700],
                      fontSize: 13,
                    ),
                    children: [
                      TextSpan(
                        text: "${dokter['rating']}/5",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2158A1),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // IKON PANAH
          const Icon(
            Icons.arrow_forward_ios,
            color: Color(0xFF2158A1),
            size: 18,
          ),
        ],
      ),
    );
  }
}
