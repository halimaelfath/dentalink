// lib/voucher_detail_screen.dart

import 'package:flutter/material.dart';
import '../../../points/presentation/pages/denta_point_screen.dart'; // Import untuk Model Voucher

class VoucherDetailScreen extends StatelessWidget {
  final Voucher voucher;

  const VoucherDetailScreen({
    super.key, 
    required this.voucher,
  }); 

  // Gradien konsisten berdasarkan tipe voucher
  LinearGradient _getGradientForVoucherType(String type) {
    switch (type) {
      case 'Diskon Persen':
        return const LinearGradient(
          colors: [Color(0xFF002E6A), Color(0xFF4DAFFF)], 
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        );
      case 'Diskon Rupiah':
        return const LinearGradient(
          colors: [Color(0xFF002E6A), Color(0xFF4DAFFF)], 
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        );
      case 'Cashback':
        return const LinearGradient(
          colors: [Color(0xFF002E6A), Color(0xFF4DAFFF)], 
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        );
      default:
        return const LinearGradient(
          colors: [Color(0xFF6B8E23), Color(0xFF8FBC8F)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        );
    }
  }

  // Warna utama konsisten berdasarkan tipe voucher
  Color _getMainColorForVoucherType(String type) {
    switch (type) {
      case 'Diskon Persen':
        return const Color(0xFF002E6A); // darkBlue
      case 'Diskon Rupiah':
        return const Color(0xFF123800); // darkGreen
      case 'Cashback':
        return const Color(0xFF6E7200); // darkOlive
      default:
        return const Color(0xFF6B8E23);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color voucherMainColor = _getMainColorForVoucherType(voucher.type); 
    
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        
        // 1. Menambah tinggi AppBar (Sama seperti halaman lain)
        toolbarHeight: 90,

        // 2. Posisi Tombol Back (Diturunkan 30px)
        leading: Padding(
          padding: const EdgeInsets.only(top: 30.0),
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios, size: 20, color: Color(0xFF2196F3)),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),

        // 3. Posisi Teks "Kembali" (Diturunkan 30px)
        title: Padding(
          padding: const EdgeInsets.only(top: 30.0),
          child: GestureDetector(
            onTap: () {
              Navigator.pop(context);
            },
            child: const Text(
              'Kembali', 
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                color: Color(0xFF0047AB), 
                fontSize: 20
              )
            ),
          ),
        ),
        
        // Rapatkan jarak
        titleSpacing: 0,
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            children: [
              // Judul Utama "Detail Voucher"
              const Text(
                'Detail Voucher',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black),
              ),
              const SizedBox(height: 16),

              // ... (SISA KODE SAMA SEPERTI SEBELUMNYA) ...
              
              // --- Kartu Header ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0),
                decoration: BoxDecoration(
                  gradient: _getGradientForVoucherType(voucher.type), 
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: Text(
                  voucher.title, 
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 16),

              // --- KARTU KONTEN UTAMA ---
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10.0),
                  border: Border.all(color: Colors.grey.shade300), 
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      voucher.title, 
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${voucher.points} Points',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: voucherMainColor),
                    ),
                    const SizedBox(height: 12),
                    
                    Text(
                      'Nikmati voucher diskon 25% dari DentaLink! Voucher ini memberikan potongan seperempat dari harga normal untuk layanan pemeriksaan gigi pilihan.',
                      style: TextStyle(fontSize: 14, color: Colors.grey[800], height: 1.4),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Gunakan kesempatan ini untuk menjaga kesehatan gigimu dengan harga yang lebih hemat – baik untuk dirimu sendiri maupun orang terdekat.',
                      style: TextStyle(fontSize: 14, color: Colors.grey[800], height: 1.4),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Selamat menikmati perawatan dengan senyum yang lebih cerah!',
                      style: TextStyle(fontSize: 14, color: Colors.grey[800], height: 1.4),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              
              // --- KARTU SYARAT & KETENTUAN ---
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10.0),
                  border: Border.all(color: Colors.grey.shade300), 
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Syarat dan Ketentuan',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const Divider(),
                    Text( 
                      '1. Voucher berlaku hingga tanggal ${voucher.expirationDate}.\n2. Tidak dapat digabungkan dengan promosi lain.\n3. Berlaku untuk layanan yang ditentukan.',
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 100), 
            ],
          ),

          // Tombol Redeem
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                width: double.infinity,
                height: 50,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4DAFFF), Color(0xFF0062E4)], 
                    begin: Alignment.centerRight,
                    end: Alignment.centerLeft,
                  ),
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12.0),
                    onTap: () {
                      _showRedeemConfirmation(context);
                    },
                    child: const Center(
                      child: Text('Redeem', style: TextStyle(color: Colors.white, fontSize: 18)),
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

  void _showRedeemConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Redeem'),
        content: Text('Anda yakin ingin menukarkan ${voucher.points} poin untuk voucher ${voucher.title}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              // Logika redeem di sini
              Navigator.pop(context);
            },
            child: const Text('Ya, Redeem'),
          ),
        ],
      ),
    );
  }
}