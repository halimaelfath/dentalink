import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:dentalink/features/patient/app/patient_routes.dart';
import 'package:dentalink/features/patient/auth/presentation/pages/reset_password_page.dart';
import 'package:dentalink/features/patient/auth/presentation/pages/update_password_page.dart';
import 'package:dentalink/features/patient/booking/presentation/pages/booking_schedule.dart';
import 'package:dentalink/features/patient/consultation/presentation/pages/consultation_screen.dart';
import 'package:dentalink/features/patient/diagnosis/presentation/pages/diagnosis_screen.dart';
import 'package:dentalink/features/patient/layouts/navbar.dart';
import 'package:dentalink/features/patient/notifications/presentation/pages/notification_detail_screen.dart';
import 'package:dentalink/features/patient/notifications/presentation/pages/notification_screen.dart';
import 'package:dentalink/features/patient/points/presentation/pages/denta_point_screen.dart';
import 'package:dentalink/features/patient/prescriptions/presentation/pages/resep_screen.dart';
import 'package:dentalink/features/patient/reviews/presentation/pages/review_records_screen.dart';
import 'package:dentalink/features/patient/auth/presentation/pages/reset_password_page.dart';
import 'package:dentalink/features/patient/article/presentation/pages/artikel.dart';
import 'package:dentalink/features/patient/article/presentation/pages/article_show.dart';
import 'package:dentalink/features/patient/video/presentation/pages/video.dart';
import 'package:dentalink/features/patient/layouts/navbar.dart';
import 'features/patient/education/presentation/pages/edukasi_general.dart';
import 'package:dentalink/features/patient/app/patient_routes.dart';
import 'package:dentalink/core/services/chat_service.dart';
import 'package:dentalink/features/patient/vouchers/presentation/pages/voucher_page.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  late final AppLinks _appLinks;
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  Uri? _pendingUri;
  StreamSubscription<Uri>? _linkSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _appLinks = AppLinks();
    _handleInitialUri();
    _handleIncomingLinks();
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.detached) {
      // Aplikasi benar-benar ditutup
      ChatService.dispose();
    }
    // Untuk state lain (paused/resumed) kita biarkan koneksi tetap aktif
  }

  Future<void> _handleInitialUri() async {
    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        _handleDeepLink(initialUri);
      }
    } catch (e) {
      debugPrint('Error handling initial URI: $e');
    }
  }

  void _handleIncomingLinks() {
    _linkSubscription = _appLinks.uriLinkStream.listen(
      _handleDeepLink,
      onError: (err) => debugPrint('Error handling incoming links: $err'),
    );
  }

  void _handleDeepLink(Uri uri) {
    if (uri.scheme != 'dentalink' || uri.host != 'reset-password') {
      return;
    }

    final token = uri.queryParameters['token'];
    final email = uri.queryParameters['email'];
    if (token == null || email == null) {
      return;
    }

    if (_navigatorKey.currentState != null) {
      _navigateToUpdatePassword(token, email);
    } else {
      _pendingUri = uri;
      setState(() {});
    }
  }

  void _navigateToUpdatePassword(String token, String email) {
    _navigatorKey.currentState!.push(
      MaterialPageRoute(
        builder: (_) => UpdatePasswordPage(token: token, email: email),
      ),
    );
  }

  void _processPendingUri() {
    if (_pendingUri == null || _navigatorKey.currentState == null) {
      return;
    }

    final uri = _pendingUri!;
    _pendingUri = null;
    _handleDeepLink(uri);
  }
  @override
  Widget build(BuildContext context) {
    if (_pendingUri != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _processPendingUri());
    }

    return MaterialApp(
      navigatorKey: _navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'DentaLink',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'InstrumentSans',
        scaffoldBackgroundColor: Colors.white,
      ),
      initialRoute: '/',
      routes: {
        // core routes
        '/': (context) => const SplashScreen(),
        '/welcome': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),

        // patient/home routes used by the UI
        '/main': (context) => const MainPage(),
        '/patient_home': (context) => const MainPage(),
        '/diagnosis': (context) => const DiagnosisScreen(),
        '/booking-klinik': (context) => const MainPage(initialIndex: 2),
        '/booking-screen': (context) => const JadwalBookingScreen(),
        '/consultation': (context) => const ConsultationScreen(),
        '/education': (context) => const EdukasiGeneralPage(),
        '/artikel': (context) => ArtikelPage(),
        '/video': (context) => VideoPage(),
        '/education': (context) => const MainPage(initialIndex: 3),
        '/denta-points': (context) => const DentaPointScreen(),
        '/notifications': (context) => const NotificationScreen(),
        '/notification-detail': (context) => const NotificationDetail(),
        '/resep': (context) => const ResepDokterPage(),
        '/vouchers': (context) => const VoucherPenggunaPage(),
        '/rekaman-ulasan': (context) => const RekamanUlasanPage(),
        '/reset-password': (context) => const ResetPasswordPage(),
      },
      onGenerateRoute: (settings) {
        final routeBuilder = PatientRoutes.routes[settings.name];
        if (routeBuilder != null) {
          return MaterialPageRoute(builder: routeBuilder, settings: settings);
        }
        return null;
      },
      onUnknownRoute: (settings) {
        return MaterialPageRoute(
          builder: (context) => Scaffold(
            appBar: AppBar(title: const Text('Halaman Tidak Ditemukan')),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Route "${settings.name}" tidak ditemukan',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/',
                      (route) => false,
                    ),
                    child: const Text('Kembali ke Home'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}