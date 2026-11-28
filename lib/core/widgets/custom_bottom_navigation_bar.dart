import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../services/notification_tracker_service.dart';
import 'package:provider/provider.dart';

class CustomBottomNavigationBar extends StatefulWidget {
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
  State<CustomBottomNavigationBar> createState() => _CustomBottomNavigationBarState();
}

class _CustomBottomNavigationBarState extends State<CustomBottomNavigationBar> {
  @override
  Widget build(BuildContext context) {
    return Consumer<NotificationTrackerService>(
      builder: (context, notificationService, child) {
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
                  children: List.generate(widget.items.length, (index) {
                    final item = widget.items[index];
                    
                    bool showRedDot = item.showRedDot;
                    if (item.label == 'Konsultasi' || item.label == 'Consultation') {
                      showRedDot = notificationService.hasUnreadConsultations;
                    }
                    return Expanded(
                      child: NavItem(
                        icon: item.icon,
                        label: item.label,
                        isSelected: index == widget.currentIndex,
                        onTap: () => widget.onTap(index),
                        customIcon: item.customIcon,
                        showRedDot: showRedDot,
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class CustomBottomNavigationBarItem {
  final IconData icon;
  final String label;
  final Image? customIcon;
  final bool showRedDot;

  CustomBottomNavigationBarItem({
    required this.icon,
    required this.label,
    this.customIcon,
    this.showRedDot = false,
  });
}

class NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Image? customIcon;
  final bool showRedDot;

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
    const Color activeColor = Colors.white;
    const Color inactiveColor = Colors.black;

    // --- Helper untuk membuat Icon + Red Dot ---
    Widget buildIconWithBadge(double size) {
      final Color iconColor = isSelected ? activeColor : inactiveColor;
      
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

      if (!showRedDot) return baseIcon;

      return Stack(
        clipBehavior: Clip.none,
        children: [
          baseIcon,
          Positioned(
            right: -2,
            top: -2,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
                border: Border.all(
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
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        child: isSelected
            // TAMPILAN SAAT DIPILIH (SELECTED)
            ? Container(
                width: 60,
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
                color: Colors.transparent,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    buildIconWithBadge(22),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      style: const TextStyle(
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
      ),
    );
  }
}