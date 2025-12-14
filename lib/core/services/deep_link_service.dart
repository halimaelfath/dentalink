import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import '../../features/patient/layouts/navbar.dart';
import '../../features/patient/article/presentation/pages/article_show.dart'; 
import '../../features/patient/video/presentation/pages/video_show.dart'; 

class DeepLinkService {
  static final DeepLinkService _instance = DeepLinkService._internal();
  factory DeepLinkService() => _instance;
  DeepLinkService._internal();

  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSubscription;

  // Global Key untuk navigasi tanpa Context
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  void init() {
    // Tangkap link saat aplikasi mati
    _checkInitialLink();
    // Tangkap link saat aplikasi berjalan di background/foreground
    _linkSubscription = _appLinks.uriLinkStream.listen((uri) {
      _handleDeepLink(uri);
    });
  }

  Future<void> _checkInitialLink() async {
    try {
      final Uri? uri = await _appLinks.getInitialLink();
      if (uri != null) {
        _handleDeepLink(uri);
      }
    } catch (e) {
      debugPrint('Error initial link: $e');
    }
  }

  void _handleDeepLink(Uri uri) {
    // Format Link: dentalink://open/article/123
    // Format Link: dentalink://open/video/456
    if (uri.scheme == 'dentalink' && uri.host == 'open') {
      final List<String> segments = uri.pathSegments; 
      // segments[0] = tipe (article/video), segments[1] = id
      if (segments.length >= 2) {
        final String type = segments[0];
        final String id = segments[1];
        _navigateToContent(type, id);
      }
    }
  }

  void _navigateToContent(String type, String id) {
    // Reset ke Navbar Edukasi (Index 3)
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => const MainPage(initialIndex: 3), // 3 = Edukasi
      ),
      (route) => false,
    );

    // Push ke Halaman Detail
    Future.delayed(const Duration(milliseconds: 200), () {
      final int contentId = int.tryParse(id) ?? 0;
      if (contentId == 0) return; // ID tidak valid
      if (type == 'article') {
        navigatorKey.currentState?.push(MaterialPageRoute(
          builder: (_) => DetailArtikelScreen(id: contentId) 
        ));
      } else if (type == 'video') {
        navigatorKey.currentState?.push(MaterialPageRoute(
          builder: (_) => VideoTampilPage(id: contentId)
        ));
      }
    });
  }

  void dispose() {
    _linkSubscription?.cancel();
  }
}