// lib/voucher_pengguna_screen.dart (Sudah dirapikan dan diperbaiki)

import 'package:flutter/material.dart';
// Import files needed
import '../../../points/presentation/pages/denta_point_screen.dart';
import 'voucher_detail_screen.dart';

// --- WARNA DAN DATA DUMMY ---
const Color darkBlue = Color(0xFF002E6A);
const Color lightBlue = Color(0xFF4DAFFF);
const Color darkGreen = Color(0xFF123800);
const Color lightGreen = Color(0xFF57BE57);
const Color darkOlive = Color(0xFF6E7200);
const Color lightOlive = Color(0xFFDFE364);

// Data dummy
final List<Voucher> diskonPersenVouchers = [
  Voucher(
    type: 'Diskon Persen',
    title: 'Diskon 5% Pemeriksaan',
    description: 'Diskon 5% untuk pemeriksaan gigi',
    points: 1200,
    expirationDate: '27 Oktober 2026',
    backgroundColorHex: '#002E6A',
  ),
];

final List<Voucher> diskonHargaVouchers = [
  Voucher(
    type: 'Diskon Rupiah',
    title: 'Diskon Transaksi 200.000',
    description: 'Diskon Rp 200.000 untuk transaksi tertentu',
    points: 1500,
    expirationDate: '30 November 2026',
    backgroundColorHex: '#123800',
  ),
];

final List<Voucher> cashbackVouchers = [
  Voucher(
    type: 'Cashback',
    title: 'Cashback',
    description: 'Cashback untuk transaksi berikutnya',
    points: 1000,
    expirationDate: '30 Februari 2026',
    backgroundColorHex: '#6E7200',
  ),
];


// ------------------------------------------
// 2. KOMPONEN VOUCHER CARD (Digunakan di VoucherPenggunaPage)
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
    switch (type) {
      case 'Diskon Persen':
        return const LinearGradient(
          colors: [darkBlue, lightBlue],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        );
      case 'Diskon Rupiah':
        return const LinearGradient(
          colors: [darkGreen, lightGreen],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        );
      case 'Cashback':
        return const LinearGradient(
          colors: [darkOlive, lightOlive],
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

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      margin: const EdgeInsets.only(bottom: 16.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            // Logika Navigasi
            if (isCategoryCard) {
               Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DentaPointScreen(initialFilterType: voucher.type),
                ),
              );
            } else {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => VoucherDetailScreen(voucher: voucher),
                ),
              );
            }
          },
          borderRadius: BorderRadius.circular(10.0),
          child: Column(
            children: [
              // Bagian ATAS: Gradien
              Expanded(
                child: Container(
                  padding: const EdgeInsets.only(left: 16.0, right: 16.0),
                  decoration: BoxDecoration(
                    gradient: _getGradientForVoucherType(voucher.type),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(10.0),
                      topRight: Radius.circular(10.0),
                    ),
                  ),
                  alignment: Alignment.bottomLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Text(
                      voucher.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              // Bagian BAWAH: Background Putih (Kadaluarsa)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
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
                      'Kadaluarsa :',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      voucher.expirationDate,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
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
// 3. HALAMAN UTAMA: VOUCHER PENGGUNA (PAGE 1) - **DIPERBAIKI OVERFLOW DAN DICARIKAN**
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

  @override
  void initState() {
    super.initState();
    // Combine all vouchers into one list
    _allVouchers = [
      ...diskonPersenVouchers,
      ...diskonHargaVouchers,
      ...cashbackVouchers,
    ];
    _filteredVouchers = _allVouchers;
  }

  void _performSearch(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredVouchers = _allVouchers;
      });
    } else {
      setState(() {
        _filteredVouchers = _allVouchers
            .where((voucher) =>
                voucher.title.toLowerCase().contains(query.toLowerCase()) ||
                voucher.description.toLowerCase().contains(query.toLowerCase()))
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
        // --- START PERBAIKAN OVERFLOW ---
        // 1. Pindahkan ikon ke leading
        leading: Padding(
          padding: const EdgeInsets.only(top: 30.0), // Atur nilai ini untuk menurunkan posisi
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios, size: 20, color: Color(0xFF0047AB)),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
        // 2. Pindahkan teks ke title
        title: Padding(
          padding: const EdgeInsets.only(top: 30.0), // Samakan nilai top dengan leading
          child: const Text(
            'Voucher Pengguna',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600, 
              color: Color(0xFF0047AB), 
              fontSize: 20
            ),
          ),
        ),
        titleSpacing: 0,
        // --- END PERBAIKAN OVERFLOW ---
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Search Bar DAN Filter Icon - disamakan dengan denta_point_screen
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25.0),
                        borderSide: BorderSide(color:  Colors.blue.shade200, width: 1.5)
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 255, 255, 255),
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
                    // Menampilkan Filter Sheet
                    await showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      // Gunakan FilterDentaPointSheet dari denta_point_screen.dart
                      builder: (context) => FilterDentaPointSheet(currentSelectedType: null),
                    );
                  },
                  icon: const Icon(Icons.filter_list),
                  color: const Color(0xFF0047AB),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Daftar Kategori Voucher
            Expanded(
              child: _filteredVouchers.isEmpty
                  ? const Center(
                      child: Text('Tidak ada voucher yang ditemukan'),
                    )
                  : ListView.builder(
                      itemCount: _filteredVouchers.length,
                      itemBuilder: (context, index) {
                        final voucher = _filteredVouchers[index];
                        return VoucherCard(voucher: voucher, isCategoryCard: true);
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