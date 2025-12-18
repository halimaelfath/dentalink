// ignore_for_file: unnecessary_underscores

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
    // Padding bawah untuk menghindari ketabrak navbar
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: bottomPadding + 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- HEADER & JADWAL (pola seperti pasien: Stack + Transform.translate) ---
            Column(
              children: [
                Hero(tag: "header_gradient", child: _buildHeader()),
                // Jadwal naik ke atas seperti DentaPointCard di pasien
                Transform.translate(
                  offset: const Offset(0, -40),
                  child: _buildSchedule(),
                ),
              ],
            ),

            // --- ARTIKEL DENTALINK (langsung mengisi ruang di bawah, seperti menu/promosi di pasien) ---
            const SizedBox(
              height: 12,
            ), // spacing kecil seperti di homescreen pasien
            _buildDoctorArticlesSection(),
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

  /// Section artikel DentaLink (mirip milik pasien) tepat di bawah jadwal.
  Widget _buildDoctorArticlesSection() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Artikel DentaLink',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkBlue,
                  ),
                ),
                TextButton(
                  onPressed: () {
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
                  child: const Text(
                    'Lihat Semua',
                    style: TextStyle(color: AppColors.darkBlue),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 258, // sama seperti homescreen pasien
            child: FutureBuilder<List<_DoctorArticle>>(
              future: _fetchDummyArticles(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const _ArticleSkeletonList();
                }
                if (snapshot.hasError || !snapshot.hasData) {
                  return const Center(child: Text('Tidak ada artikel'));
                }
                final articles = snapshot.data!;
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: articles.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (_, index) {
                    final article = articles[index];
                    return _DoctorArticleCard(article: article);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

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
                          color: Colors.white.withValues(alpha: 0.9),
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
              const SizedBox(
                height: 50,
              ), // dikurangi agar nama dokter lebih turun dan seimbang dengan detail pasien
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Selamat Datang,',
                    style: TextStyle(color: Colors.white, fontSize: 18),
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

  Widget _buildSchedule() {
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

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: List.generate(schedules.length, (index) {
          final bottomSpacing = index == schedules.length - 1 ? 0.0 : 20.0;
          return Padding(
            padding: EdgeInsets.only(bottom: bottomSpacing),
            child: _ScheduleCard(data: schedules[index], order: index + 1),
          );
        }),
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
    final dividerColor = Colors.white.withValues(alpha: 0.35);
    final subtleTextColor = Colors.white.withValues(alpha: 0.85);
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
            color: Colors.black.withValues(alpha: 0.12),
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
                backgroundColor: Colors.white.withValues(alpha: 0.25),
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
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _DoctorArticleCard extends StatelessWidget {
  final _DoctorArticle article;

  const _DoctorArticleCard({required this.article});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.8,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 10,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Gambar Artikel (format sama seperti homescreen pasien)
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(16.0),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 150,
              child: Container(
                color: Colors.grey.shade200,
                child: const Icon(Icons.image_not_supported),
              ),
            ),
          ),
          // Konten Teks
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: article.tags
                      .map(
                        (tag) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.lightBlue.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(40),
                          ),
                          child: Text(
                            tag,
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.darkBlue,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 6),
                Text(
                  article.title,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ArticleSkeletonList extends StatelessWidget {
  const _ArticleSkeletonList();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      scrollDirection: Axis.horizontal,
      itemCount: 2,
      separatorBuilder: (_, __) => const SizedBox(width: 14),
      itemBuilder: (_, __) {
        return Container(
          width: MediaQuery.of(context).size.width * 0.8,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16.0),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 16,
                      width: 80,
                      color: Colors.grey.shade200,
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 18,
                      width: double.infinity,
                      color: Colors.grey.shade200,
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 18,
                      width: double.infinity,
                      color: Colors.grey.shade200,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DoctorArticle {
  final String title;
  final String author;
  final String date;
  final List<String> tags;

  const _DoctorArticle({
    required this.title,
    required this.author,
    required this.date,
    required this.tags,
  });
}

Future<List<_DoctorArticle>> _fetchDummyArticles() async {
  await Future.delayed(const Duration(milliseconds: 600));
  return const [
    _DoctorArticle(
      title: 'Strategi Menangani Kasus Gigi Sensitif pada Pasien Dewasa',
      author: 'drg. Trisna',
      date: '15 Nov 2025',
      tags: ['Tips Klinis', 'Kasus Harian'],
    ),
    _DoctorArticle(
      title: 'Update Protokol Sterilisasi Klinik 2025',
      author: 'drg. Bagus',
      date: '10 Nov 2025',
      tags: ['Protokol', 'Klinik'],
    ),
  ];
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
              color: Colors.white.withValues(alpha: 0.75),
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
