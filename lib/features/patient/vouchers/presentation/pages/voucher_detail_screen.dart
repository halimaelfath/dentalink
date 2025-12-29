// lib/features/vouchers/presentation/pages/voucher_detail_screen.dart

import 'package:flutter/material.dart';

// Pastikan path ini benar
import '../../../../../core/models/voucher_model.dart';
import '../../../../../core/services/voucher_service.dart';

class VoucherDetailScreen extends StatefulWidget {
  final Voucher voucher;
  final String? uniqueCode;
  final bool isOwned;

  const VoucherDetailScreen({
    super.key,
    required this.voucher,
    this.uniqueCode,
    this.isOwned = false,
  });

  @override
  State<VoucherDetailScreen> createState() => _VoucherDetailScreenState();
}

class _VoucherDetailScreenState extends State<VoucherDetailScreen> {
  LinearGradient _getGradientForVoucherType(String type) {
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
    final Color voucherMainColor = _getMainColorForVoucherType(
      widget.voucher.type,
    );

    return Scaffold(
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
            icon: const Icon(
              Icons.arrow_back_ios,
              size: 20,
              color: Color(0xFF2196F3),
            ),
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
                fontSize: 20,
              ),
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
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 16),

              // --- Kartu Header ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 20.0,
                  horizontal: 16.0,
                ),
                decoration: BoxDecoration(
                  gradient: _getGradientForVoucherType(widget.voucher.type),
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.voucher.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${widget.voucher.pointsRequired} Poin',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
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
                  // [UBAH DI SINI] Border dihapus, diganti Shadow agar lebih bersih tapi tetap terlihat
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: 0.05,
                      ), // Shadow halus
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                  ],
                  // border: Border.all(color: Colors.grey.shade300), // <-- INI YANG DIHAPUS
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.voucher.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Butuh ${widget.voucher.pointsRequired} Poin',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: voucherMainColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.voucher.description ?? 'Deskripsi tidak tersedia.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[800],
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (widget.voucher.value > 0) ...[
                      Text(
                        'Nilai keuntungan: ${widget.voucher.value} ${widget.voucher.valueFormat == 'percentage' ? '%' : 'Rupiah'}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[800],
                          height: 1.4,
                        ),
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
                  // [UBAH DI SINI] Border dihapus, diganti Shadow
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: 0.05,
                      ), // Shadow halus
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                  ],
                  // border: Border.all(color: Colors.grey.shade300), // <-- INI YANG DIHAPUS
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Syarat dan Ketentuan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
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
          if (!widget.isOwned)
            SafeArea(
              minimum: const EdgeInsets.all(0),
              child: Align(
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
                          color: Colors.blue.withValues(alpha: 0.3),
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
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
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
  void _showRedeemConfirmation(BuildContext parentContext) {
    showDialog(
      context: parentContext,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Konfirmasi'),
        content: Text(
          'Tukar ${widget.voucher.pointsRequired} poin untuk "${widget.voucher.title}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0062E4),
            ),
            onPressed: () async {
              // 1. Close Confirmation Dialog
              Navigator.pop(dialogContext);

              // 2. Capture Context-dependent services BEFORE async gap
              // This is crucial to avoid "Looking up a deactivated widget's ancestor is unsafe"
              final scaffoldMessenger = ScaffoldMessenger.of(context);
              final navigator = Navigator.of(context);

              // 3. Show Loading Dialog
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (loadingContext) {
                  return const Center(child: CircularProgressIndicator());
                },
              );

              try {
                final voucherService = VoucherService();
                await voucherService.redeemVoucher(widget.voucher.voucherId);

                // 4. Close Loading Dialog
                navigator.pop();

                // 5. Show Success
                scaffoldMessenger.showSnackBar(
                  const SnackBar(
                    content: Text('Berhasil! Voucher ditambahkan.'),
                    backgroundColor: Colors.green,
                  ),
                );

                // 6. Close VoucherDetailScreen (Return true to refresh list)
                navigator.pop(true);
              } catch (e) {
                // Close Loading Dialog
                navigator.pop();

                String errorMessage = e.toString().replaceAll(
                  'Exception: ',
                  '',
                );

                // Show Error
                scaffoldMessenger.showSnackBar(
                  SnackBar(
                    content: Text("Gagal: $errorMessage"),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text(
              'Ya, Tukar',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
