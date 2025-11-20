// lib/denta_point_screen.dart

import 'package:flutter/material.dart';
import '../../../vouchers/presentation/pages/voucher_detail_screen.dart'; 

// ------------------------------------------
// A. VOUCHER MODEL (Digunakan oleh semua file)
// ------------------------------------------
class Voucher {
  final String type; 
  final String title;
  final String description;
  final int points;
  final String expirationDate;
  final String backgroundColorHex;

  Voucher({
    required this.type,
    required this.title,
    required this.description,
    required this.points,
    required this.expirationDate,
    required this.backgroundColorHex,
  });

  Color get backgroundColor => Color(int.parse(backgroundColorHex.substring(1, 7), radix: 16) + 0xFF000000);
}

// ------------------------------------------
// B. VOUCHER CARD WIDGET
// ------------------------------------------
class VoucherCard extends StatelessWidget {
  final Voucher voucher;
  final bool isSelectable;

  const VoucherCard({
    super.key, 
    required this.voucher,
    this.isSelectable = false,
  });

  // Mendapatkan gradien berdasarkan jenis voucher
  LinearGradient _getGradientForVoucherType(String type) {
    switch (type) {
      case 'Diskon Persen':
        return const LinearGradient(
          colors: [Color(0xFF002E6A), Color(0xFF4DAFFF)], // darkBlue to lightBlue
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        );
      case 'Diskon Rupiah':
        return const LinearGradient(
          colors: [Color(0xFF123800), Color(0xFF57BE57)], // darkGreen to lightGreen
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        );
      case 'Cashback':
        return const LinearGradient(
          colors: [Color(0xFF6E7200), Color(0xFFDFE364)], // darkOlive to lightOlive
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // --- BAGIAN ATAS DENGAN GRADIEN (HEADER) ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                gradient: _getGradientForVoucherType(voucher.type),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(10.0),
                  topRight: Radius.circular(10.0),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    voucher.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),

                  if (isSelectable)
                    Text(
                      '${voucher.points} Points',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),

            // --- BAGIAN BAWAH PUTIH (FOOTER) ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(10.0),
                  bottomRight: Radius.circular(10.0),
                ),
                border: Border(
                  top: BorderSide(color: voucher.backgroundColor, width: 2),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Kedaluarsa :',
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    voucher.expirationDate,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------
// C. DENTA POINT SCREEN (Layar 2) - **DIPERBAIKI OVERFLOW**
// ------------------------------------------
class DentaPointScreen extends StatefulWidget {
  final String? initialFilterType; 

  const DentaPointScreen({
    super.key, 
    this.initialFilterType,
  });

  @override
  State<DentaPointScreen> createState() => _DentaPointScreenState();
}

class _DentaPointScreenState extends State<DentaPointScreen> {
  int availablePoints = 1200;
  int vouchersAvailable = 5;

  String? currentFilterType;
  int? currentMinPoint;
  int? currentMaxPoint;
  late List<Voucher> _allRedeemableVouchers;
  late List<Voucher> _filteredVouchers;

  final List<Voucher> _initialRedeemableData = [
      Voucher(type: 'Diskon Persen', title: 'Diskon 5% Pemeriksaan', description: 'Detail Diskon 5%', points: 1200, expirationDate: '27 Oktober 2026', backgroundColorHex: '#002E6A'),
      Voucher(type: 'Diskon Persen', title: 'Diskon 2%', description: 'Detail Diskon 2%', points: 1000, expirationDate: '30 November 2026', backgroundColorHex: '#002E6A'),
      Voucher(type: 'Diskon Persen', title: 'Diskon 50%', description: 'Detail Diskon 50%', points: 3000, expirationDate: '30 November 2026', backgroundColorHex: '#002E6A'),
      Voucher(type: 'Diskon Persen', title: 'Diskon 40%', description: 'Detail Diskon 40%', points: 2500, expirationDate: '30 November 2026', backgroundColorHex: '#002E6A'),
      Voucher(type: 'Diskon Persen', title: 'Diskon 36%', description: 'Detail Diskon 36%', points: 2200, expirationDate: '30 November 2026', backgroundColorHex: '#002E6A'),

      Voucher(type: 'Diskon Rupiah', title: 'Diskon Transaksi 200.000', description: 'Detail Diskon Rupiah', points: 1500, expirationDate: '30 November 2026', backgroundColorHex: '#123800'),
      Voucher(type: 'Diskon Rupiah', title: 'Potongan 50.000', description: 'Detail Potongan 50k', points: 800, expirationDate: '01 Jan 2027', backgroundColorHex: '#123800'),

      Voucher(type: 'Cashback', title: 'Cashback 100.000', description: 'Detail Cashback 100k', points: 1000, expirationDate: '30 Februari 2026', backgroundColorHex: '#6E7200'),
      Voucher(type: 'Cashback', title: 'Cashback 20.000', description: 'Detail Cashback 20k', points: 500, expirationDate: '30 Des 2026', backgroundColorHex: '#6E7200'),
  ];

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    currentFilterType = widget.initialFilterType;
    _allRedeemableVouchers = _initialRedeemableData;

    _applyFilter();
  }

  void _applyFilter() {
    setState(() {
      _filteredVouchers = _allRedeemableVouchers;

      // Apply search filter first
      String searchQuery = _searchController.text.toLowerCase();
      if (searchQuery.isNotEmpty) {
        _filteredVouchers = _filteredVouchers
            .where((v) =>
                v.title.toLowerCase().contains(searchQuery) ||
                v.description.toLowerCase().contains(searchQuery))
            .toList();
      }

      // Apply type filter
      if (currentFilterType != null && currentFilterType != 'Semua') {
        _filteredVouchers = _filteredVouchers
            .where((v) => v.type == currentFilterType)
            .toList();
      }

      // Apply min point filter
      if (currentMinPoint != null) {
        _filteredVouchers = _filteredVouchers
            .where((v) => v.points >= currentMinPoint!)
            .toList();
      }

      // Apply max point filter
      if (currentMaxPoint != null) {
        _filteredVouchers = _filteredVouchers
            .where((v) => v.points <= currentMaxPoint!)
            .toList();
      }
    });
  }

  void _showFilterSheet() async {
    final newFilter = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return FilterDentaPointSheet(
          currentSelectedType: currentFilterType,
          currentMinPoint: currentMinPoint,
          currentMaxPoint: currentMaxPoint,
        );
      },
    );

    if (newFilter != null && newFilter is Map<String, dynamic>) {
      setState(() {
        currentFilterType = newFilter['type'];
        currentMinPoint = newFilter['minPoint'];
        currentMaxPoint = newFilter['maxPoint'];
        _applyFilter();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        
        // 1. Menambah tinggi AppBar agar muat saat diturunkan
        toolbarHeight: 90, 

        // 2. Menurunkan posisi tombol kembali (Leading)
        leading: Padding(
          padding: const EdgeInsets.only(top: 30.0), 
          child: IconButton(
            // Menggunakan warna asli Denta Point (0xFF2196F3)
            icon: const Icon(Icons.arrow_back_ios, size: 20, color: Color(0xFF2196F3)),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),

        // 3. Menurunkan posisi teks judul (Title)
        title: Padding(
          padding: const EdgeInsets.only(top: 30.0),
          child: const Text(
            'Denta Point',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600, 
              color: Color(0xFF0047AB), // Warna asli Denta Point
              fontSize: 20
            ),
          ),
        ),
        
        // Rapatkan jarak antara leading dan title
        titleSpacing: 0,
      ),
      body: Column(
        children: [
          _buildPointHeader(),
          _buildSearchBarWithFilter(),
          Expanded(
            child: ListView.builder(
              itemCount: _filteredVouchers.length,
              itemBuilder: (context, index) {
                final voucher = _filteredVouchers[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => VoucherDetailScreen(voucher: voucher),
                      ),
                    );
                  },
                  child: VoucherCard(voucher: voucher, isSelectable: true),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Header Poin dengan Gradient
  Widget _buildPointHeader() {
    // Definisi Warna Gradient
    final Color startColor = const Color(0xFF2158A1); // 2158A1 (Biru Tua)
    final Color endColor = const Color(0xFF4DAFFF); // 4DAFFF (Biru Muda)
    
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          // Menerapkan Linear Gradient
          gradient: LinearGradient(
            colors: [startColor, endColor],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(10.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Baris 1: DP 1.200 Points + Point Details
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Text(
                      'DP',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$availablePoints Points',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: () {
                    // Aksi untuk melihat detail poin
                  },
                  child: const Text(
                    'Point Details',
                    style: TextStyle(
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),

            // Baris 2: Expiry Date
            Text(
              '$availablePoints points expiring on 31/12/2023',
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),

            // Baris 3: Vouchers Available
            Text(
              '$vouchersAvailable vouchers available',
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBarWithFilter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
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
                _applyFilter(); // Re-apply filters when text changes
              },
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: _showFilterSheet,
            icon: const Icon(Icons.filter_list),
            color: Colors.grey[700],
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------
// D. FILTER DENTA POINT SHEET (Layar 3)
// ------------------------------------------
class FilterDentaPointSheet extends StatefulWidget {
  final String? currentSelectedType;
  final int? currentMinPoint;
  final int? currentMaxPoint;
  const FilterDentaPointSheet({super.key, this.currentSelectedType, this.currentMinPoint, this.currentMaxPoint});
  @override
  State<FilterDentaPointSheet> createState() => _FilterDentaPointSheetState();
}
class _FilterDentaPointSheetState extends State<FilterDentaPointSheet> {
  String? _selectedVoucherType;
  String? _selectedMinPoint;
  String? _selectedMaxPoint;

  @override
  void initState() {
    super.initState();
    _selectedVoucherType = widget.currentSelectedType;
    _selectedMinPoint = widget.currentMinPoint?.toString();
    _selectedMaxPoint = widget.currentMaxPoint?.toString();
  }

  final List<String> _voucherTypes = [
    'Cashback', 'Diskon Persen', 'Diskon Rupiah'
  ];

  final List<String> _minPointOptions = ['0', '100', '500', '1000', '2000', '3000', '5000'];
  final List<String> _maxPointOptions = ['100', '500', '1000', '2000', '3000', '5000', '10000'];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Pilih Voucher', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const Divider(),
          ..._voucherTypes.map((type) => _buildCheckboxListTile(type)).toList(),
          const SizedBox(height: 16),
          const Text('Custom Point', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _buildPointDropdown('Min Point', _minPointOptions, _selectedMinPoint, (String? value) {
                setState(() {
                  _selectedMinPoint = value;
                });
              })),
              const SizedBox(width: 10),
              Expanded(child: _buildPointDropdown('Max Point', _maxPointOptions, _selectedMaxPoint, (String? value) {
                setState(() {
                  _selectedMaxPoint = value;
                });
              })),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal'),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: () {
                  // Return both the selected type and points
                  Navigator.pop(context, {
                    'type': _selectedVoucherType,
                    'minPoint': _selectedMinPoint != null ? int.tryParse(_selectedMinPoint!) : null,
                    'maxPoint': _selectedMaxPoint != null ? int.tryParse(_selectedMaxPoint!) : null,
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF007ACC),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Pilih'),
              ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _buildCheckboxListTile(String title) {
    return CheckboxListTile(
      title: Text(title),
      value: _selectedVoucherType == title,
      onChanged: (bool? newValue) {
        setState(() {
          _selectedVoucherType = newValue! ? title : null;
        });
      },
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
    );
  }
  Widget _buildPointDropdown(String label, List<String> items, String? selectedValue, Function(String?)? onChanged) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      ),
      value: selectedValue ?? items.first,
      items: items.map((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(value),
        );
      }).toList(),
      onChanged: onChanged,
      validator: (value) => null,
    );
  }
}