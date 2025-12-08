import 'package:flutter/material.dart';
import '../constants/colors.dart';

class CustomBottomNavigationBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<CustomBottomNavigationBarItem> items;

  const CustomBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(26),
              spreadRadius: 1,
              blurRadius: 10,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: SizedBox(
            height: kBottomNavigationBarHeight + 4,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(items.length, (index) {
                final item = items[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6.0),
                  child: NavItem(
                    icon: item.icon,
                    label: item.label,
                    isSelected: index == currentIndex,
                    onTap: () => onTap(index),
                    customIcon: item.customIcon,
                    // Tambahkan ini: Mengirim status red dot ke NavItem
                    showRedDot: item.showRedDot,
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class CustomBottomNavigationBarItem {
  final IconData icon;
  final String label;
  final Image? customIcon;
  // Properti baru: Apakah item ini punya notifikasi?
  final bool showRedDot;

  CustomBottomNavigationBarItem({
    required this.icon,
    required this.label,
    this.customIcon,
    this.showRedDot = true, // Default false (mati)
  });
}

class NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Image? customIcon;
  final bool showRedDot; // Terima data di sini

  const NavItem({
    super.key,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.customIcon,
    required this.showRedDot,
  });

  @override
  Widget build(BuildContext context) {
    const double iconSize = 22;
    const Color activeColor = Colors.white;
    const Color inactiveColor = Colors.black;

    // --- Helper untuk membuat Icon + Red Dot ---
    Widget buildIconWithBadge(double size) {
      // Tentukan warna icon berdasarkan status selected
      final Color iconColor = isSelected ? activeColor : inactiveColor;
      
      // 1. Tentukan Widget Icon dasarnya
      Widget baseIcon = (customIcon != null)
          ? SizedBox(
              width: size,
              height: size,
              child: ImageIcon(
                customIcon!.image,
                color: iconColor,
                size: size,
              ),
            )
          : Icon(icon, color: iconColor, size: size + 4);

      // 2. Jika showRedDot false, kembalikan icon biasa
      if (!showRedDot) return baseIcon;

      // 3. Jika true, tumpuk dengan titik merah
      return Stack(
        clipBehavior: Clip.none, // Agar titik bisa keluar sedikit dari area icon
        children: [
          baseIcon,
          Positioned(
            right: -2, // Geser ke kanan atas
            top: -2,
            child: Container(
              width: 10, // Ukuran titik merah
              height: 10,
              decoration: BoxDecoration(
                color: Colors.red, // Warna merah
                shape: BoxShape.circle,
                border: Border.all(
                  // Kasih border putih/biru supaya kontras
                  color: isSelected ? AppColors.darkBlue : Colors.white,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: isSelected
          // TAMPILAN SAAT DIPILIH (SELECTED)
          ? Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: const LinearGradient(
                  colors: [AppColors.darkBlue, AppColors.lightBlue],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Panggil helper icon (ukuran 18 untuk selected)
                    buildIconWithBadge(18),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        height: 1.1,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          // TAMPILAN SAAT TIDAK DIPILIH (UNSELECTED)
          : Container(
              padding: const EdgeInsets.symmetric(
                vertical: 4.0,
                horizontal: 6.0,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.transparent,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Panggil helper icon (ukuran 22 untuk unselected)
                  buildIconWithBadge(22),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 11,
                      height: 1.1,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
    );
  }
}