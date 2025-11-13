import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color darkBlue = Color(0xFF2158A1);
  static const Color lightBlue = Color(0xFF4DAFFF);
  static const Color accentBlue = Color(0xFF3B82F6);
}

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
    return Container(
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
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(items.length, (index) {
            final item = items[index];
            return NavItem(
              icon: item.icon,
              label: item.label,
              isSelected: index == currentIndex,
              onTap: () => onTap(index),
              customIcon: item.customIcon,
            );
          }),
        ),
      ),
    );
  }
}

class CustomBottomNavigationBarItem {
  final IconData icon;
  final String label;
  final Image? customIcon;

  CustomBottomNavigationBarItem({required this.icon, required this.label, this.customIcon});
}

class NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Image? customIcon;

  const NavItem({
    super.key,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.customIcon,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: isSelected
          ? Container(
              padding:
                  const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                colors: [
                    AppColors.darkBlue, // Warna gelap (atas)
                    AppColors.lightBlue,              // Warna terang (bawah)
                  ],
                  begin: Alignment.topCenter,    // Awal gradien dari atas
                  end: Alignment.bottomCenter,   // Akhir gradien di bawah
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  customIcon != null ? customIcon! : Icon(icon, color: Colors.white),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: GoogleFonts.istokWeb(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                customIcon != null ? customIcon! : Icon(icon, color: Colors.black),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: GoogleFonts.istokWeb(
                    color: Colors.black,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
    );
  }
}