// lib/features/patient/points/presentation/pages/denta_point_screen.dart

import 'package:flutter/material.dart';
// Pastikan path import ini sesuai dengan projectmu
import '../../../../../core/models/voucher_model.dart';
import '../../../../../core/services/voucher_service.dart';
import '../../../vouchers/presentation/pages/voucher_detail_screen.dart';

// ------------------------------------------
// B. VOUCHER CARD WIDGET
// ------------------------------------------
class VoucherCard extends StatelessWidget {
  final Voucher voucher;
  final bool isSelectable;
  final bool isClaimed; // [BARU] Status apakah sudah diklaim

  const VoucherCard({
    super.key,
    required this.voucher,
    this.isSelectable = false,
    this.isClaimed = false, // Default false
  });

  LinearGradient _getGradientForVoucherType(String type) {
    // [BARU] Jika sudah diklaim, paksa warna jadi Abu-abu
    if (isClaimed) {
      return const LinearGradient(
        colors: [Color(0xFFBDBDBD), Color(0xFF9E9E9E)], // Warna Abu-abu
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      );
    }

    switch (type.toLowerCase()) {
      case 'discount':
      case 'diskon persen':
        return const LinearGradient(
          colors: [Color(0xFF002E6A), Color(0xFF4DAFFF)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        );
      case 'diskon rupiah':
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
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // --- HEADER GRADIEN ---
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          voucher.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      // [BARU] Badge "Milik Anda" jika sudah diklaim
                      if (isClaimed)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            "Dimiliki",
                            style: TextStyle(color: Colors.white, fontSize: 10),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (isSelectable)
                    Text(
                      '${voucher.pointsRequired} Points',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),

            // --- FOOTER PUTIH ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12.0,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(10.0),
                  bottomRight: Radius.circular(10.0),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Kedaluarsa :',
                    style: TextStyle(color: Colors.black54, fontSize: 12),
                  ),
                  Text(
                    voucher.expirationDays != null
                        ? '${voucher.expirationDays} Hari'
                        : 'Selamanya',
                    style: TextStyle(
                      color: isClaimed
                          ? Colors.grey
                          : Colors.black, // Text jadi abu jika claimed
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
// C. DENTA POINT SCREEN
// ------------------------------------------
class DentaPointScreen extends StatefulWidget {
  final String? initialFilterType;

  const DentaPointScreen({super.key, this.initialFilterType});

  @override
  State<DentaPointScreen> createState() => _DentaPointScreenState();
}

class _DentaPointScreenState extends State<DentaPointScreen> {
  // Poin dimulai dari 0 dan akan diupdate dari API
  int availablePoints = 0;
  int vouchersAvailable = 0;

  String? currentFilterType;
  int? currentMinPoint;
  int? currentMaxPoint;

  List<Voucher> _allRedeemableVouchers = [];
  List<Voucher> _filteredVouchers = [];

  // [BARU] Set untuk menyimpan ID voucher yang sudah dimiliki user
  Set<int> _claimedVoucherIds = {};

  bool _isLoading = true;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    currentFilterType = widget.initialFilterType;
    _loadData(); // Memuat data saat inisialisasi
  }

  // --- FUNGSI LOAD DATA BARU (Parallel Fetching) ---
  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final service = VoucherService();

      // [BARU] Tambahkan request getUserVouchers (index 2)
      final results = await Future.wait([
        service.getPatientPoints(), // Index 0
        service.getAllVouchers(), // Index 1
        service.getUserVouchers(), // Index 2 (Voucher Saya)
      ]);

      if (mounted) {
        setState(() {
          // Update data dari hasil API
          availablePoints = results[0] as int;
          _allRedeemableVouchers = results[1] as List<Voucher>;

          // [BARU] Proses Voucher Saya untuk ambil ID-nya
          final myVouchers = results[2] as List<Voucher>;
          _claimedVoucherIds = myVouchers.map((v) => v.voucherId).toSet();

          vouchersAvailable = _allRedeemableVouchers.length;
          _isLoading = false;
        });
        _applyFilter(); // Terapkan filter awal
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal memuat data: $e')));
      }
    }
  }

  void _applyFilter() {
    setState(() {
      _filteredVouchers = _allRedeemableVouchers;

      // Filter Search
      String searchQuery = _searchController.text.toLowerCase();
      if (searchQuery.isNotEmpty) {
        _filteredVouchers = _filteredVouchers
            .where(
              (v) =>
                  v.title.toLowerCase().contains(searchQuery) ||
                  (v.description?.toLowerCase().contains(searchQuery) ?? false),
            )
            .toList();
      }

      // Filter Type
      if (currentFilterType != null && currentFilterType != 'Semua') {
        String filterKey = currentFilterType!.toLowerCase();
        if (filterKey.contains('diskon')) filterKey = 'discount';
        if (filterKey.contains('cashback')) filterKey = 'cashback';

        _filteredVouchers = _filteredVouchers
            .where((v) => v.type.toLowerCase().contains(filterKey))
            .toList();
      }

      // Filter Min Point
      if (currentMinPoint != null) {
        _filteredVouchers = _filteredVouchers
            .where((v) => v.pointsRequired >= currentMinPoint!)
            .toList();
      }

      // Filter Max Point
      if (currentMaxPoint != null) {
        _filteredVouchers = _filteredVouchers
            .where((v) => v.pointsRequired <= currentMaxPoint!)
            .toList();
      }
    });
  }

  void _showFilterSheet() async {
    final newFilter = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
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
          child: const Text(
            'Denta Point',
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
      body: Column(
        children: [
          _buildPointHeader(),
          _buildSearchBarWithFilter(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredVouchers.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 50,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Voucher tidak ditemukan',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _filteredVouchers.length,
                    itemBuilder: (context, index) {
                      final voucher = _filteredVouchers[index];

                      // [BARU] Cek apakah voucher ini sudah diklaim
                      final isClaimed = _claimedVoucherIds.contains(
                        voucher.voucherId,
                      );

                      return GestureDetector(
                        onTap: isClaimed
                            ? () {
                                // [BARU] Jika sudah diklaim, tampilkan info
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Anda sudah memiliki voucher ini',
                                    ),
                                  ),
                                );
                              }
                            : () async {
                                // Navigasi ke Detail Voucher
                                final bool? result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        VoucherDetailScreen(voucher: voucher),
                                  ),
                                );

                                // Jika berhasil redeem (result == true), refresh data
                                if (result == true) {
                                  _loadData(); // Reload poin dan voucher
                                }
                              },
                        child: VoucherCard(
                          voucher: voucher,
                          isSelectable: true,
                          isClaimed:
                              isClaimed, // [BARU] Kirim status claimed ke UI
                        ),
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

  Widget _buildPointHeader() {
    final Color startColor = const Color(0xFF2158A1);
    final Color endColor = const Color(0xFF4DAFFF);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [startColor, endColor],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(10.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                      '$availablePoints Points', // Menampilkan poin dari API
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text(
                    'Point Details',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '$availablePoints points expiring on 31/12/2023',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '$vouchersAvailable vouchers available',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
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
                hintText: 'Cari voucher...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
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
                _applyFilter();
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
// D. FILTER DENTA POINT SHEET
// ------------------------------------------
class FilterDentaPointSheet extends StatefulWidget {
  final String? currentSelectedType;
  final int? currentMinPoint;
  final int? currentMaxPoint;
  const FilterDentaPointSheet({
    super.key,
    this.currentSelectedType,
    this.currentMinPoint,
    this.currentMaxPoint,
  });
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
    'Cashback',
    'Diskon Persen',
    'Diskon Rupiah',
  ];

  final List<String> _minPointOptions = [
    '0',
    '100',
    '500',
    '1000',
    '2000',
    '3000',
    '5000',
  ];
  final List<String> _maxPointOptions = [
    '100',
    '500',
    '1000',
    '2000',
    '3000',
    '5000',
    '10000',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pilih Voucher',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const Divider(),
          ..._voucherTypes.map((type) => _buildCheckboxListTile(type)),
          const SizedBox(height: 16),
          const Text(
            'Custom Point',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildPointDropdown(
                  'Min Point',
                  _minPointOptions,
                  _selectedMinPoint,
                  (String? value) {
                    setState(() {
                      _selectedMinPoint = value;
                    });
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildPointDropdown(
                  'Max Point',
                  _maxPointOptions,
                  _selectedMaxPoint,
                  (String? value) {
                    setState(() {
                      _selectedMaxPoint = value;
                    });
                  },
                ),
              ),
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
                  Navigator.pop(context, {
                    'type': _selectedVoucherType,
                    'minPoint': _selectedMinPoint != null
                        ? int.tryParse(_selectedMinPoint!)
                        : null,
                    'maxPoint': _selectedMaxPoint != null
                        ? int.tryParse(_selectedMaxPoint!)
                        : null,
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF007ACC), // Warna Biru
                  foregroundColor: Colors.white, // Text Putih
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
      activeColor: const Color(0xFF2158A1),
    );
  }

  Widget _buildPointDropdown(
    String label,
    List<String> items,
    String? selectedValue,
    Function(String?)? onChanged,
  ) {
    return DropdownButtonFormField<String>(
      dropdownColor: Colors.white,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
      ),
      initialValue: selectedValue ?? items.first,
      items: items.map((String value) {
        return DropdownMenuItem<String>(value: value, child: Text(value));
      }).toList(),
      onChanged: onChanged,
      validator: (value) => null,
    );
  }
}
