import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ReviewSummaryScreen extends StatelessWidget {
  final String name;
  final String rating;
  final String imagePath;

  const ReviewSummaryScreen({
    super.key,
    required this.name,
    required this.rating,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔙 Header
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
                  const SizedBox(width: 8),
                  Text(
                    "Detail Ulasan",
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF2158A1),
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // 📦 Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFF4DAFFF), width: 1),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // === Title ===
                    Row(
                      children: [
                        Text(
                          'Rekap Ulasan',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF2158A1),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            height: 1.5,
                            color: const Color(0xFF2158A1),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // === Dokter Profile ===
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            imagePath,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 50,
                                height: 50,
                                color: const Color(0xFFD9D9D9),
                                child: const Icon(
                                  Icons.person,
                                  color: Colors.white,
                                  size: 26,
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          name,
                          style: GoogleFonts.poppins(
                            color: const Color(0xFF2158A1),
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // === Date ===
                    Text(
                      'Tanggal Review  :  10 Oktober 2025, 10:30 AM',
                      style: GoogleFonts.instrumentSans(
                        fontSize: 12,
                        color: Colors.black,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // === Description ===
                    Text(
                      'Setelah Anda melakukan Review, dapat dilihat bahwa dokter ini telah terkualifikasi dalam kategori berikut:',
                      style: GoogleFonts.instrumentSans(fontSize: 12),
                    ),
                    const SizedBox(height: 12),

                    _bulletPoint('Memberikan Respons yang Baik'),
                    _bulletPoint('Memberikan Pelayanan yang Memuaskan'),
                    _bulletPoint('Memberikan Diagnosis'),
                    _bulletPoint('Bersikap Ramah'),
                    _bulletPoint('Berperilaku Sopan dan Profesional'),
                    const SizedBox(height: 16),

                    // === Action Done ===
                    Text(
                      'Tindakan yang Dilakukan oleh Dokter:',
                      style: GoogleFonts.instrumentSans(fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    _bulletPoint('Konsultasi Online'),
                    const SizedBox(height: 16),

                    // === Rating ===
                    Row(
                      children: [
                        Text(
                          'Anda memberikan Bintang  :  ',
                          style: GoogleFonts.instrumentSans(fontSize: 12),
                        ),
                        Text(
                          rating,
                          style: GoogleFonts.instrumentSans(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF2158A1),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // === Star Icons ===
                    Row(
                      children: List.generate(5, (index) {
                        int ratingValue =
                            int.tryParse(rating.split('/')[0]) ?? 0;
                        bool isFilled = index < ratingValue;

                        return Padding(
                          padding: EdgeInsets.only(right: index < 4 ? 30.0 : 0),
                          child: isFilled
                              ? ShaderMask(
                                  shaderCallback: (Rect bounds) {
                                    return const LinearGradient(
                                      colors: [
                                        Color(0xFF2158A1),
                                        Color(0xFF4DAFFF),
                                      ],
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                    ).createShader(bounds);
                                  },
                                  child: const Icon(
                                    Icons.star,
                                    color: Colors.white,
                                    size: 32,
                                  ),
                                )
                              : Icon(
                                  Icons.star,
                                  color: Colors.grey.shade400,
                                  size: 32,
                                ),
                        );
                      }),
                    ),
                    const SizedBox(height: 20),

                    // === Notes ===
                    Text(
                      'Dengan Catatan :',
                      style: GoogleFonts.instrumentSans(fontSize: 12),
                    ),
                    const SizedBox(height: 10),

                    // 📝 Text Field With Border
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF6F6F6),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFFB8B8B8),
                          width: 1,
                        ),
                      ),
                      child: TextField(
                        maxLines: 5,
                        decoration: InputDecoration(
                          hintText: 'Isi Ulasan',
                          hintStyle: GoogleFonts.instrumentSans(
                            fontSize: 12,
                            color: Colors.grey.shade400,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                        style: GoogleFonts.instrumentSans(fontSize: 12),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // === Footer Text ===
                    Text(
                      'Tim DentalLink siap membantu Anda! Jika ada kendala atau pertanyaan seputar pemesanan, silakan hubungi kami melalui aplikasi atau email ke help@dentalink.id',
                      style: GoogleFonts.poppins(
                        color: const Color(0xFF9E9E9E),
                        fontSize: 10,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🔹 Bullet point helper
  Widget _bulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '•  ',
            style: TextStyle(
              color: Color(0xFF2158A1),
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          Expanded(
            child: Text(text, style: GoogleFonts.instrumentSans(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
