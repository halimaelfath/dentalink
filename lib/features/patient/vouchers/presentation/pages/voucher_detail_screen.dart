// lib/features/vouchers/presentation/pages/voucher_detail_screen.dart

import 'package:flutter/material.dart';

// Pastikan path ini benar
import '../../../../../core/models/voucher_model.dart';
import '../../../../../core/services/voucher_service.dart';

class VoucherDetailScreen extends StatefulWidget {
  final Voucher voucher;

  const VoucherDetailScreen({
    super.key,
    required this.voucher,
  });

  @override
  State<VoucherDetailScreen> createState() => _VoucherDetailScreenState();
}

class _VoucherDetailScreenState extends State<VoucherDetailScreen> {
  // [Kode _getGradientForVoucherType dan _getMainColorForVoucherType DIBIARKAN SAMA]

  LinearGradient _getGradientForVoucherType(String type) {
    // ... (Kode Gradien) ...
    switch (type.toLowerCase()) {
      case 'discount':
        return const LinearGradient(
          colors: [Color(0xFF002E6A), Color(0xFF4DAFFF)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        );
      case 'cashback':
        return const LinearGradient(
          colors: [Color(0xFF002E6A), Color(0xFF4DAFFF)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        );
      default:
        return const LinearGradient(
          colors: [Color(0xFF002E6A), Color(0xFF4DAFFF)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        );
    }
  }

  Color _getMainColorForVoucherType(String type) {
    switch (type.toLowerCase()) {
      case 'discount':
        return const Color(0xFF002E6A);
      case 'cashback':
        return const Color(0xFF002E6A);
      default:
        return const Color(0xFF6B8E23);
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final Color voucherMainColor = _getMainColorForVoucherType(widget.voucher.type);

    return Scaffold(
      // [Kode AppBar DIBIARKAN SAMA]
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        toolbarHeight: 90,
        leading: Padding(
          padding: const EdgeInsets.only(top: 30.0),
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios, size: 20, color: Color(0xFF2196F3)),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: Padding(
          padding: const EdgeInsets.only(top: 30.0),
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Text(
              'Kembali',
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0047AB),
                  fontSize: 20),
            ),
          ),
        ),
        titleSpacing: 0,
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            children: [
              const Text(
                'Detail Voucher',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black),
              ),
              const SizedBox(height: 16),

              // --- Kartu Header ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0),
                decoration: BoxDecoration(
                  gradient: _getGradientForVoucherType(widget.voucher.type),
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.voucher.title,
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${widget.voucher.pointsRequired} Poin',
                      style: const TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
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
                      widget.voucher.title,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Butuh ${widget.voucher.pointsRequired} Poin',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: voucherMainColor),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.voucher.description ?? 'Deskripsi tidak tersedia.',
                      style: TextStyle(fontSize: 14, color: Colors.grey[800], height: 1.4),
                    ),
                    const SizedBox(height: 12),
                    if (widget.voucher.value > 0) ...[
                      Text(
                        'Nilai keuntungan: ${widget.voucher.value} ${widget.voucher.valueFormat == 'percentage' ? '%' : 'Rupiah'}',
                        style: TextStyle(fontSize: 14, color: Colors.grey[800], height: 1.4),
                      ),
                      const SizedBox(height: 12),
                    ],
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
                      '1. ${widget.voucher.expirationDays != null ? 'Berlaku selama ${widget.voucher.expirationDays} hari setelah ditukarkan.' : 'Berlaku selamanya.'}',
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    const Text(
                      '2. Tidak dapat diuangkan.\n3. Gunakan saat melakukan pembayaran.',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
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
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12.0),
                    onTap: () {
                      _showRedeemConfirmation(context);
                    },
                    child: const Center(
                      child: Text(
                        'Tukarkan Sekarang',
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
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

  // --- LOGIC REDEEM TERBARU ---
  void _showRedeemConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi'),
        content: Text(
            'Tukar ${widget.voucher.pointsRequired} poin untuk "${widget.voucher.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0062E4)),
            onPressed: () async {
              // 1. Tutup Dialog Konfirmasi
              Navigator.pop(context);

              // 2. Tampilkan Loading Indicator
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (BuildContext context) {
                  return const Center(child: CircularProgressIndicator());
                },
              );

              try {
                // 3. Panggil Service
                final voucherService = VoucherService();
                await voucherService.redeemVoucher(widget.voucher.voucherId);

                if (mounted) {
                  // 4. Tutup Loading (PENTING AGAR TIDAK STUCK)
                  Navigator.pop(context); 

                  // 5. Kembali ke halaman sebelumnya dengan result 'true'
                  Navigator.pop(context, true);

                  // 6. Tampilkan Sukses
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Berhasil! Voucher telah ditambahkan ke akun Anda.'),
                      backgroundColor: Colors.green,
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              } catch (e) {
                // Handle Error
                if (mounted) {
                  Navigator.pop(context); // Tutup Loading (PENTING AGAR TIDAK STUCK)
                  
                  // Tampilkan Error (Pesan yang Lebih Bersih)
                  String errorMessage = e.toString().replaceAll('Exception: ', '');
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(errorMessage),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Ya, Tukar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}