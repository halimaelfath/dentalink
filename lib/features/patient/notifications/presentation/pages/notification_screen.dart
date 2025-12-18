import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:dentalink/features/patient/notifications/presentation/controllers/notification_controller.dart';
import 'notification_detail_screen.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final NotificationController _controller = NotificationController();

  @override
  void initState() {
    super.initState();
    _controller.loadNotifications();
    _controller.addListener(_onControllerUpdate);
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerUpdate);
    _controller.dispose();
    super.dispose();
  }

  void _onControllerUpdate() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 180,
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(40),
                ),
                image: DecorationImage(
                  image: AssetImage('assets/images/frame.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: true,
            child: Column(
              children: [
                _buildHeader(context),
                const SizedBox(height: 55),
                _buildNotificationList(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Container(
        margin: const EdgeInsets.only(top: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Row(
                children: const [
                  Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
                  SizedBox(width: 4),
                  Text(
                    'Kembali',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Notifikasi',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          fontFamily: 'InstrumentSans',
                          fontSize: 14,
                          color: Colors.white,
                        ),
                        children: [
                          const TextSpan(text: 'Anda memiliki '),
                          TextSpan(
                            text: '${_controller.unreadCount} ',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const TextSpan(
                            text: 'notifikasi ',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const TextSpan(text: 'baru'),
                        ],
                      ),
                    ),
                  ],
                ),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _showFilterDialog(context),
                    borderRadius: BorderRadius.circular(50),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _controller.selectedFilter != null
                            ? Colors.white
                            : const Color(0xFFEFF6FF),
                        shape: BoxShape.circle,
                        border: _controller.selectedFilter != null
                            ? Border.all(color: Colors.white, width: 2)
                            : null,
                      ),
                      child: Stack(
                        children: [
                          Icon(
                            Icons.filter_list,
                            color: _controller.selectedFilter != null
                                ? const Color(0xFF1258E3)
                                : const Color(0xFF1258E3),
                            size: 24,
                          ),
                          if (_controller.selectedFilter != null)
                            Positioned(
                              right: 0,
                              top: 0,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationList(BuildContext context) {
    if (_controller.isLoading) {
      return const Expanded(child: Center(child: CircularProgressIndicator()));
    }

    if (_controller.error != null) {
      return Expanded(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _controller.error!,
                style: const TextStyle(color: Colors.red),
              ),
              ElevatedButton(
                onPressed: () => _controller.loadNotifications(),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (_controller.notifications.isEmpty) {
      return Expanded(
        child: Center(
          child: Text(
            _controller.selectedFilter != null
                ? 'Tidak ada notifikasi ${_controller.selectedFilter}'
                : 'Tidak ada notifikasi',
            style: const TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ),
      );
    }

    return Expanded(
      child: Container(
        color: Colors.white,
        child: RefreshIndicator(
          onRefresh: () => _controller.loadNotifications(),
          child: ListView.separated(
            padding: EdgeInsets.only(
              top: 8,
              bottom: 8 + MediaQuery.of(context).padding.bottom,
            ),
            itemCount: _controller.notifications.length,
            separatorBuilder: (context, index) =>
                const Divider(indent: 24, endIndent: 24, thickness: 0.5),
            itemBuilder: (context, index) {
              final notification = _controller.notifications[index];

              final id = notification['notification_id'];
              final title = notification['title'] ?? 'Info';
              final message = notification['message'] ?? '-';

              final isReadInt = notification['is_read'];
              final bool isRead = (isReadInt == 1 || isReadInt == true);

              final createdAt = notification['created_at'];

              String timeStr;
              try {
                final date = DateTime.parse(createdAt);
                final diff = DateTime.now().difference(date);
                if (diff.inMinutes < 60) {
                  timeStr = '${diff.inMinutes} Menit lalu';
                } else if (diff.inHours < 24) {
                  timeStr = '${diff.inHours} Jam lalu';
                } else {
                  timeStr = DateFormat('dd MMM yyyy').format(date);
                }
              } catch (e) {
                timeStr = 'Baru saja';
              }

              return _buildNotificationItem(
                context: context,
                title: title,
                subtitle: message,
                time: timeStr,
                hasRedDot: !isRead,
                notificationId: id,
                fullNotificationData: notification,
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationItem({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String time,
    required bool hasRedDot,
    int? notificationId,
    Map<String, dynamic>? fullNotificationData,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          if (notificationId != null && hasRedDot) {
            _controller.markAsRead(notificationId);
          }

          if (fullNotificationData != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    NotificationDetail(notification: fullNotificationData),
              ),
            );
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          color: hasRedDot
              ? Colors.blue.withValues(alpha: 0.05)
              : Colors.transparent,
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.notifications_outlined,
                  color: Color(0xFF2158A1),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (hasRedDot)
                          const CircleAvatar(
                            radius: 4,
                            backgroundColor: Colors.red,
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: 'InstrumentSans',
                        fontWeight: hasRedDot
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: Colors.black87,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      time,
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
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

  void _showFilterDialog(BuildContext context) {
    final filterOptions = [
      {
        'value': null,
        'label': 'Semua Notifikasi',
        'icon': Icons.notifications_outlined,
      },
      {'value': 'booking', 'label': 'Booking', 'icon': Icons.calendar_today},
      {'value': 'system', 'label': 'System', 'icon': Icons.settings},
      {'value': 'promo', 'label': 'Promo', 'icon': Icons.local_offer},
      {
        'value': 'consultation',
        'label': 'Consultation',
        'icon': Icons.chat_bubble_outline,
      },
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).padding.bottom,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle bar
                Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 8),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                // Title
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Filter Notifikasi',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                // Filter options
                ...filterOptions.asMap().entries.map((entry) {
                  final index = entry.key;
                  final option = entry.value;
                  final isSelected =
                      _controller.selectedFilter == option['value'];
                  final isLastItem = index == filterOptions.length - 1;

                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        _controller.setFilter(option['value'] as String?);
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: EdgeInsets.only(
                          left: 24,
                          right: 24,
                          top: 16,
                          bottom: isLastItem ? 32 : 16,
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFFEFF6FF)
                                    : Colors.grey[100],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                option['icon'] as IconData,
                                color: isSelected
                                    ? const Color(0xFF1258E3)
                                    : Colors.grey[600],
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                option['label'] as String,
                                style: TextStyle(
                                  fontFamily: 'InstrumentSans',
                                  fontSize: 16,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                  color: isSelected
                                      ? const Color(0xFF1258E3)
                                      : Colors.black87,
                                ),
                              ),
                            ),
                            if (isSelected)
                              const Icon(
                                Icons.check_circle,
                                color: Color(0xFF1258E3),
                                size: 24,
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }
}
