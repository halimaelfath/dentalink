import 'package:flutter/material.dart';
import '../../../../../core/models/voucher_model.dart';
import '../../../../../core/services/voucher_service.dart';
import '../../../points/presentation/pages/denta_point_screen.dart'; // Untuk FilterDentaPointSheet
import 'voucher_detail_screen.dart';

// --- PALET WARNA KONSISTEN ---
const Color darkBlue = Color(0xFF002E6A);
const Color lightBlue = Color(0xFF4DAFFF);
const Color darkGreen = Color(0xFF1B5E20);
const Color lightGreen = Color(0xFF4CAF50);
const Color darkOlive = Color(0xFF6E7200);
const Color lightOlive = Color(0xFFDFE364);

// ------------------------------------------
// 1. KOMPONEN VOUCHER CARD
// ------------------------------------------
class VoucherCard extends StatelessWidget {
  final Voucher voucher;
  final bool isCategoryCard;

  const VoucherCard({
    super.key,
    required this.voucher,
    this.isCategoryCard = false,
  });

  // Mendapatkan gradien berdasarkan jenis voucher
  LinearGradient _getGradientForVoucherType(String type) {
    switch (type.toLowerCase()) {
      case 'discount':
      case 'diskon persen':
        return const LinearGradient(
          colors: [darkBlue, lightBlue],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        );
      case 'cashback':
        return const LinearGradient(
          colors: [darkBlue, lightBlue],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        );
      case 'diskon rupiah':
        return const LinearGradient(
          colors: [darkBlue, lightBlue], // Sesuaikan jika perlu
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        );
      default:
        return const LinearGradient(
          colors: [darkBlue, lightBlue],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Format teks kadaluarsa
    String expirationText = '';

    if (voucher.expiresAt != null) {
      try {
        // 1. Ubah String dari database menjadi DateTime
        final DateTime date = DateTime.parse(voucher.expiresAt!);

        // 2. Format manual ke "DD-MM-YYYY" (tanpa perlu package intl)
        // .padLeft(2, '0') gunanya agar tanggal '5' jadi '05'
        final String formattedDate =
            "${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}";

        expirationText = 'Berlaku s/d $formattedDate';
      } catch (e) {
        // Fallback jika parsing tanggal gagal
        expirationText = 'Tgl. Kedaluarsa tidak valid';
      }
    }

    return Container(
      height: 120,
      margin: const EdgeInsets.only(bottom: 16.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.3),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10.0),
          // onTap ditangani di ListView.builder agar logic navigasi terpusat
          // Tapi jika ingin di sini juga bisa, pastikan parameter navigasi lengkap
          onTap: null,
          child: Column(
            children: [
              // Bagian ATAS: Gradien & Judul
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 12.0,
                  ),
                  decoration: BoxDecoration(
                    gradient: _getGradientForVoucherType(voucher.type),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(10.0),
                      topRight: Radius.circular(10.0),
                    ),
                  ),
                  alignment: Alignment.bottomLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        voucher.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${voucher.pointsRequired} Poin',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Bagian BAWAH: Info Kadaluarsa
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 10.0,
                ),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(10.0),
                    bottomRight: Radius.circular(10.0),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Kedaluarsa :',
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                    Text(
                      expirationText,
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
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
}

// ------------------------------------------
// 2. HALAMAN UTAMA: VOUCHER PENGGUNA (PAGE)
// ------------------------------------------
class VoucherPenggunaPage extends StatefulWidget {
  const VoucherPenggunaPage({super.key});

  @override
  State<VoucherPenggunaPage> createState() => _VoucherPenggunaPageState();
}

class _VoucherPenggunaPageState extends State<VoucherPenggunaPage> {
  final TextEditingController _searchController = TextEditingController();

  List<Voucher> _allVouchers = [];
  List<Voucher> _filteredVouchers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadVouchers();
  }

  Future<void> _loadVouchers() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final service = VoucherService();

      // Mengambil daftar voucher MILIK user
      final vouchers = await service.getUserVouchers();

      if (mounted) {
        setState(() {
          _allVouchers = vouchers;
          _filteredVouchers = vouchers;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal memuat voucher: $e')));
      }
    }
  }

  void _performSearch(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredVouchers = _allVouchers;
      });
    } else {
      setState(() {
        _filteredVouchers = _allVouchers
            .where(
              (voucher) =>
                  voucher.title.toLowerCase().contains(query.toLowerCase()) ||
                  (voucher.description?.toLowerCase().contains(
                        query.toLowerCase(),
                      ) ??
                      false),
            )
            .toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        elevation: 0,
        toolbarHeight: 90,
        // --- Header Konsisten ---
        leading: Padding(
          padding: const EdgeInsets.only(top: 30.0),
          child: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios,
              size: 20,
              color: Color(0xFF0047AB),
            ),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
        title: Padding(
          padding: const EdgeInsets.only(top: 30.0),
          child: const Text(
            'Voucher Saya',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
              color: Color(0xFF0047AB),
              fontSize: 20,
            ),
          ),
        ),
        titleSpacing: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // --- Search Bar & Filter ---
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Cari voucher...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25.0),
                        borderSide: BorderSide(
                          color: Colors.blue.shade200,
                          width: 1.5,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25.0),
                        borderSide: BorderSide(
                          color: Colors.blue.shade200,
                          width: 1.5,
                        ),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 0.0),
                    ),
                    onChanged: (value) {
                      _performSearch(value);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () async {
                    // Menampilkan Filter Sheet (reuse dari DentaPointScreen)
                    await showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      builder: (context) =>
                          FilterDentaPointSheet(currentSelectedType: null),
                    );
                  },
                  icon: const Icon(Icons.filter_list),
                  color: const Color(0xFF0047AB),
                  iconSize: 28,
                ),
              ],
            ),
            const SizedBox(height: 20),

            // --- Daftar Voucher ---
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _filteredVouchers.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.confirmation_number_outlined,
                            size: 60,
                            color: Colors.grey.shade300,
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Belum ada voucher',
                            style: TextStyle(color: Colors.grey, fontSize: 16),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: _filteredVouchers.length,
                      itemBuilder: (context, index) {
                        final voucher = _filteredVouchers[index];
                        return GestureDetector(
                          onTap: () {
                            // --- INI BAGIAN PENTING YANG DITAMBAHKAN ---
                            // Navigasi ke Detail dengan mengirim uniqueCode
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => VoucherDetailScreen(
                                  voucher: voucher,
                                  isOwned: true,
                                  // Kirim kode unik dari database (VCR-XXX)
                                  // Ini akan menyembunyikan tombol Redeem di halaman detail
                                  uniqueCode: voucher.code,
                                ),
                              ),
                            );
                          },
                          child: VoucherCard(
                            voucher: voucher,
                            isCategoryCard: false,
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
