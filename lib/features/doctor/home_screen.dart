import 'package:flutter/material.dart';
import 'package:dentalink/core/constants/colors.dart';
import 'konsultasi.dart';
import 'notification.dart';
import 'dokter_artikel.dart';
import 'profil_dokter.dart';
import 'package:dentalink/core/widgets/custom_bottom_navigation_bar.dart';

class DoctorHomeScreen extends StatefulWidget {
  const DoctorHomeScreen({super.key});

  @override
  State<DoctorHomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<DoctorHomeScreen> {
  int _currentIndex = 0;

  void _onItemTapped(int index) {
    if (_currentIndex == index) return;

    if (!mounted) return; // Guard untuk memastikan widget masih mounted

    setState(() => _currentIndex = index);

    switch (index) {
      case 0:
        break;
      case 1:
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation1, animation2) =>
                const ArticleListScreen(),
            transitionDuration: Duration.zero,
            reverseTransitionDuration: Duration.zero,
          ),
        );
        break;
      case 2:
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation1, animation2) =>
                const Konsultasi(),
            transitionDuration: Duration.zero,
            reverseTransitionDuration: Duration.zero,
          ),
        );
        break;
      case 3:
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation1, animation2) =>
                const ProfilDokterScreen(),
            transitionDuration: Duration.zero,
            reverseTransitionDuration: Duration.zero,
          ),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Mendapatkan padding bottom untuk menghindari area navbar
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final navbarHeight = 90.0; // Tinggi navbar

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: EdgeInsets.only(
          bottom:
              navbarHeight +
              bottomPadding +
              20, // Navbar height + safe area padding + extra space
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- MODIFIKASI: HERO TETAP DI SINI ---
            Hero(
              tag: "header_gradient",
              // Child-nya adalah _buildHeader() yang strukturnya sudah diubah
              child: _buildHeader(),
            ),

            // --- AKHIR MODIFIKASI ---
            const SizedBox(height: 16),
            _buildSchedule(verticalOffset: -80),
            const SizedBox(height: 0),
            _buildExploreArticleButton(),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onItemTapped,
        items: [
          CustomBottomNavigationBarItem(icon: Icons.home_filled, label: 'Home'),
          CustomBottomNavigationBarItem(
            icon: Icons.query_stats,
            label: 'Statistik',
          ),
          CustomBottomNavigationBarItem(
            icon: Icons.local_hospital,
            label: 'Konsultasi',
            customIcon: Image.asset(
              'assets/navbar/tooth_outline.png',
              width: 20.0,
              height: 20.0,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.medical_services_outlined, size: 20.0);
              },
            ),
          ),
          CustomBottomNavigationBarItem(
            icon: Icons.account_circle_outlined,
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  // --- MODIFIKASI: STRUKTUR WIDGET DIUBAH ---
  // Diubah dari Stack menjadi Container agar sama dengan notification.dart
  Widget _buildHeader() {
    return Container(
      width: MediaQuery.of(context).size.width,
      height: 269,
      decoration: BoxDecoration(
        image: const DecorationImage(
          image: AssetImage('assets/images/Gradient_Dot.png'),
          fit: BoxFit.fill,
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(40)),
      ),
      child: SafeArea(
        bottom: false, // SafeArea hanya untuk top dan sides
        child: Padding(
          padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(6.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15.0),
                    ),
                    child: Image.asset(
                      'assets/images/logo.png',
                      width: 29,
                      height: 29,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Graha Dental App",
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const Text(
                        "DentaLink",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        PageRouteBuilder(
                          pageBuilder: (context, animation1, animation2) =>
                              const NotificationScreen(),
                          transitionDuration: Duration.zero,
                          reverseTransitionDuration: Duration.zero,
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.notifications_outlined,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 45),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Selamat Datang,',
                    style: TextStyle(color: Colors.white70, fontSize: 18),
                  ),
                  Text(
                    'dr. Bagas Sumanto',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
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
  // --- AKHIR MODIFIKASI ---

  Widget _buildSchedule({double verticalOffset = 0}) {
    final schedules = <_ScheduleData>[
      const _ScheduleData(
        patientName: 'Thomas Shelbien',
        scheduleTime: '19:00',
        scheduleDate: '11 November 2025',
        fullName: 'Thomas Shelbito Dermawan Putra',
        birthDate: '20 Oktober 2005',
        age: '21',
        gender: 'Laki - Laki',
        services: [
          'Pembersihan Gigi',
          'Pemasangan Gigi Buatan',
          'Pencopotan Gigi Bungsu',
          'Pemasangan Kawat Gigi',
        ],
        notes:
            'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Fusce ut elementum orci. Nullam malesuada tincidunt nisi vel sagittis.',
      ),
      const _ScheduleData(
        patientName: 'Thomas Shelbien',
        scheduleTime: '18:00',
        scheduleDate: '11 November 2025',
        fullName: 'Thomas Shelbito Dermawan Putra',
        birthDate: '20 Oktober 2005',
        age: '21',
        gender: 'Laki - Laki',
        services: [
          'Pembersihan Gigi',
          'Pemasangan Gigi Buatan',
          'Pencopotan Gigi Bungsu',
          'Pemasangan Kawat Gigi',
        ],
        notes:
            'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Fusce ut elementum orci. Nullam malesuada tincidunt nisi vel sagittis.',
      ),
    ];

    return Transform.translate(
      offset: Offset(0, verticalOffset),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            ...List.generate(schedules.length, (index) {
              final bottomSpacing = index == schedules.length - 1 ? 0.0 : 20.0;
              return Padding(
                padding: EdgeInsets.only(bottom: bottomSpacing),
                child: _ScheduleCard(data: schedules[index], order: index + 1),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildExploreArticleButton() {
    return Transform.translate(
      offset: const Offset(0, -8),
      child: Container(
        height: 47,
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.darkBlue, width: 1),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder: (context, animation1, animation2) =>
                      const ArticleListScreen(),
                  transitionDuration: Duration.zero,
                  reverseTransitionDuration: Duration.zero,
                ),
              );
            },
            borderRadius: BorderRadius.circular(10),
            splashColor: AppColors.darkBlue.withOpacity(0.2),
            highlightColor: Colors.grey.withOpacity(0.3),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.darkBlue, AppColors.lightBlue],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(10),
                      bottomLeft: Radius.circular(10),
                      topRight: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                  child: const Icon(Icons.article, color: Colors.white),
                ),
                const Expanded(
                  child: Center(
                    child: Text(
                      'Jelajahi Artikel',
                      style: TextStyle(
                        color: AppColors.darkBlue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.darkBlue, AppColors.lightBlue],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(10),
                      bottomRight: Radius.circular(10),
                      topLeft: Radius.circular(30),
                      bottomLeft: Radius.circular(30),
                    ),
                  ),
                  child: const Icon(Icons.file_copy, color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScheduleData {
  final String patientName;
  final String scheduleTime;
  final String scheduleDate;
  final String fullName;
  final String birthDate;
  final String age;
  final String gender;
  final List<String> services;
  final String notes;

  const _ScheduleData({
    required this.patientName,
    required this.scheduleTime,
    required this.scheduleDate,
    required this.fullName,
    required this.birthDate,
    required this.age,
    required this.gender,
    required this.services,
    required this.notes,
  });
}

class _ScheduleCard extends StatelessWidget {
  final _ScheduleData data;
  final int order;

  const _ScheduleCard({required this.data, required this.order});

  @override
  Widget build(BuildContext context) {
    const borderColor = Colors.white;
    final dividerColor = Colors.white.withOpacity(0.35);
    final subtleTextColor = Colors.white.withOpacity(0.85);
    final splitIndex = (data.services.length / 2).ceil();
    final firstColumn = data.services.sublist(0, splitIndex);
    final secondColumn = data.services.sublist(splitIndex);

    Widget sectionTitle(String label) {
      return Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Container(height: 1, color: dividerColor)),
        ],
      );
    }

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF1B4FAA),
            Color(0xFF1F6DCF),
            Color(0xFF2A8EE7),
            Color(0xFF41B8FF),
            Color(0xFF66D5FF),
          ],
          stops: [0.0, 0.45, 0.8, 0.95, 1.0],
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 1.1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            offset: const Offset(0, 10),
            blurRadius: 22,
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: Colors.white.withOpacity(0.25),
                child: const Icon(Icons.person, color: Colors.white, size: 32),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.patientName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Jadwal: ${data.scheduleTime} | ${data.scheduleDate}',
                      style: TextStyle(color: subtleTextColor, fontSize: 13),
                    ),
                  ],
                ),
              ),
              _ScheduleBadge(order: order),
            ],
          ),
          const SizedBox(height: 18),
          sectionTitle('Informasi Lengkap'),
          const SizedBox(height: 14),
          Wrap(
            spacing: 18,
            runSpacing: 12,
            children: [
              _InfoRow(label: 'Nama Lengkap', value: data.fullName),
              _InfoRow(label: 'Tanggal Lahir', value: data.birthDate),
              _InfoRow(label: 'Umur', value: data.age),
              _InfoRow(label: 'Jenis Kelamin', value: data.gender),
            ],
          ),
          const SizedBox(height: 20),
          sectionTitle('Pelayanan Yang Di Pesan'),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _ServiceListColumn(items: firstColumn)),
              const SizedBox(width: 16),
              Expanded(child: _ServiceListColumn(items: secondColumn)),
            ],
          ),
          const SizedBox(height: 20),
          sectionTitle('Keluhan Pasien'),
          const SizedBox(height: 10),
          Text(
            data.notes,
            style: TextStyle(color: Colors.white.withOpacity(0.9), height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.75),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _ScheduleBadge extends StatelessWidget {
  final int order;

  const _ScheduleBadge({required this.order});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [Color(0xFF2158A1), Color(0xFF4DAFFF)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Container(
        width: 44,
        height: 44,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
        ),
        child: Center(
          child: Text(
            order.toString().padLeft(2, '0'),
            style: const TextStyle(
              color: AppColors.darkBlue,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _ServiceListColumn extends StatelessWidget {
  final List<String> items;

  const _ServiceListColumn({required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '• ',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              Expanded(
                child: Text(
                  item,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
