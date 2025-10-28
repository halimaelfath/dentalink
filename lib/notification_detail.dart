import 'package:flutter/material.dart';

class NotificationDetail extends StatelessWidget {
  const NotificationDetail({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF84BCEA),
            borderRadius: BorderRadius.circular(8),
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: const Text(
          'Kembali',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade300),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'Booking Berhasil',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2158A1),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2158A1),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              buildInfoRow('Tanggal', '10 Oktober 2025, 10:30 AM'),
              const SizedBox(height: 8),
              buildInfoRow('Status', 'Berhasil'),
              const SizedBox(height: 24),
              RichText(
                text: const TextSpan(
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black87,
                    height: 1.5,
                  ),
                  children: [
                    TextSpan(text: 'Hai '),
                    TextSpan(
                      text: 'Username235547',
                      style: TextStyle(color: Color(0xFF84BCEA)),
                    ),
                    TextSpan(text: ', Booking kamu berhasil dibuat'),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              buildDetailRow(
                Icons.home_outlined,
                'Klinik',
                'Nama Klinik DentaLink',
              ),
              const SizedBox(height: 12),
              buildDetailRow(
                Icons.location_on_outlined,
                'Alamat',
                'Jl. Mijen Utara Selatan Barat Daya',
              ),
              const SizedBox(height: 12),
              buildDetailRow(
                Icons.access_time,
                'Waktu',
                '12 Oktober 2025, pukul 10:00 WIB',
              ),
              const SizedBox(height: 24),
              const Text(
                'Terima kasih telah melakukan pemesanan melalui aplikasi kami. Kami sangat menghargai kepercayaan Anda terhadap layanan DentaLink. Diharapkan hadir 30 menit sebelum waktu yang telah dijadwalkan untuk proses registrasi dan persiapan pemeriksaan.',
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 24),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Best Regard',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                  const Text(
                    'DentaLink',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF84BCEA),
                    ),
                  ),
                  const SizedBox(height: 80),
                  RichText(
                    text: const TextSpan(
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                        height: 1.5,
                      ),
                      children: [
                        TextSpan(
                          text: 'Tim DentaLink siap membantu Anda! Jika ada kendala atau pertanyaan seputar pemesanan, silakan hubungi kami langsung melalui aplikasi atau email ke help ',
                        ),
                        TextSpan(
                          text: '@dentalink.id',
                          style: TextStyle(color: Color(0xFF84BCEA)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              color: Colors.black87,
            ),
          ),
        ),
        const Text(
          ': ',
          style: TextStyle(
            fontSize: 15,
            color: Colors.black87,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  Widget buildDetailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.black87),
        const SizedBox(width: 12),
        SizedBox(
          width: 60,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              color: Colors.black87,
            ),
          ),
        ),
        const Text(
          ': ',
          style: TextStyle(
            fontSize: 15,
            color: Colors.black87,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }
}