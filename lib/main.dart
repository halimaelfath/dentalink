import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:dentalink/features/doctor/doctor_navbar.dart';
import 'package:dentalink/features/patient/app/patient_routes.dart';
import 'package:dentalink/features/patient/article/presentation/pages/article_show.dart';
import 'package:dentalink/features/patient/auth/presentation/pages/reset_password_page.dart';
import 'package:dentalink/features/patient/auth/presentation/pages/update_password_page.dart';
import 'package:dentalink/features/patient/booking/presentation/pages/booking_schedule.dart';
import 'package:dentalink/features/patient/consultation/presentation/pages/consultation_screen.dart';
import 'package:dentalink/features/patient/diagnosis/presentation/pages/diagnosis_screen.dart';
import 'package:dentalink/features/patient/education/presentation/pages/education_root.dart';
import 'package:dentalink/features/patient/layouts/navbar.dart';
import 'package:dentalink/features/patient/notifications/presentation/pages/notification_detail_screen.dart';
import 'package:dentalink/features/patient/notifications/presentation/pages/notification_screen.dart';
import 'package:dentalink/features/patient/points/presentation/pages/denta_point_screen.dart';
import 'package:dentalink/features/patient/prescriptions/presentation/pages/resep_screen.dart';
import 'package:dentalink/features/patient/reviews/presentation/pages/review_records_screen.dart';
import 'package:dentalink/features/patient/video/presentation/pages/video_show.dart';
import 'package:dentalink/core/services/chat_service.dart';
import 'package:dentalink/features/patient/vouchers/presentation/pages/voucher_page.dart';
import 'package:dentalink/core/services/notification_tracker_service.dart';
import 'package:dentalink/core/providers/user_provider.dart';

// Import screens
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';

// Import Service Deep Link
import 'core/services/deep_link_service.dart';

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
  final DeepLinkService _deepLinkService = DeepLinkService();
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
    _deepLinkService.init();
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _deepLinkService.dispose();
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

  // --- LOGIKA UTAMA DEEP LINK (GABUNGAN PASSWORD & CONTENT) ---
  void _handleDeepLink(Uri uri) {
    if (uri.scheme != 'dentalink') return;

    // KASUS 1: Reset Password
    if (uri.host == 'reset-password') {
      final token = uri.queryParameters['token'];
      final email = uri.queryParameters['email'];
      if (token == null || email == null) return;

      if (_navigatorKey.currentState != null) {
        _navigateToUpdatePassword(token, email);
      } else {
        _pendingUri = uri;
        setState(() {});
      }
    }
    // KASUS 2: Buka Konten (Artikel/Video)
    else if (uri.host == 'open') {
      final List<String> segments = uri.pathSegments;
      // segments[0] = tipe (article/video), segments[1] = id
      if (segments.length >= 2) {
        final String type = segments[0];
        final String id = segments[1];

        if (_navigatorKey.currentState != null) {
          _navigateToContent(type, id);
        } else {
          _pendingUri = uri;
          setState(() {});
        }
      }
    }
  }

  void _navigateToUpdatePassword(String token, String email) {
    _navigatorKey.currentState!.push(
      MaterialPageRoute(
        builder: (_) => UpdatePasswordPage(token: token, email: email),
      ),
    );
  }

  // Navigasi Khusus Konten Edukasi
  void _navigateToContent(String type, String id) {
    // Reset ke Tab Edukasi (Index 3)
    _navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const MainPage(initialIndex: 3)),
      (route) => false,
    );

    // Push Halaman Detail (dengan delay agar MainPage render dulu)
    Future.delayed(const Duration(milliseconds: 300), () {
      final int contentId = int.tryParse(id) ?? 0;
      if (contentId == 0) return;

      if (type == 'article') {
        _navigatorKey.currentState?.push(
          MaterialPageRoute(builder: (_) => DetailArtikelScreen(id: contentId)),
        );
      } else if (type == 'video') {
        _navigatorKey.currentState?.push(
          MaterialPageRoute(builder: (_) => VideoTampilPage(id: contentId)),
        );
      }
    });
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

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NotificationTrackerService()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
      ],
      child: MaterialApp(
        navigatorKey: DeepLinkService.navigatorKey,
        debugShowCheckedModeBanner: false,
        title: 'DentaLink',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          fontFamily: 'InstrumentSans',
          scaffoldBackgroundColor: Colors.white,
        ),
        initialRoute: '/',
        routes: {
          // Core Routes
          '/': (context) => const SplashScreen(),
          '/welcome': (context) => const WelcomeScreen(),
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),

          // Patient Routes
          '/main': (context) => const MainPage(),
          '/patient_home': (context) => const MainPage(),
          '/doctor-home': (context) => const DoctorMainPage(),
          '/diagnosis': (context) => const DiagnosisScreen(),
          '/booking-klinik': (context) => const MainPage(initialIndex: 2),
          '/booking-screen': (context) => const JadwalBookingScreen(),
          '/consultation': (context) => const ConsultationScreen(),
          '/education': (context) =>
              const EducationRootPage(), // Untuk Edukasi Cukup ini
          '/denta-points': (context) => const DentaPointScreen(),
          '/notifications': (context) => const NotificationScreen(),
          '/notification-detail': (context) {
            final args =
                ModalRoute.of(context)?.settings.arguments
                    as Map<String, dynamic>? ??
                {};
            return NotificationDetail(notification: args);
          },
          '/resep': (context) => const ResepDokterPage(),
          '/vouchers': (context) => const VoucherPenggunaPage(),
          '/rekaman-ulasan': (context) => const RekamanUlasanPage(),
          '/reset-password': (context) => const ResetPasswordPage(),
        },

        // --- INTERCEPTOR ROUTE (Mencegah Error Halaman Tidak Ditemukan) ---
        onGenerateRoute: (settings) {
          final name = settings.name;

          if (name != null) {
            final uri = Uri.parse(name);
            
            // Cek apakah ini Deep Link Path (/video/..., /article/...)
            if (uri.pathSegments.isNotEmpty) {
               if (uri.pathSegments[0] == 'video' || 
                   uri.pathSegments[0] == 'article' || 
                   uri.pathSegments[0] == 'open') {
                  return MaterialPageRoute(
                  builder: (context) => const MainPage(initialIndex: 3),
                  settings: settings,
                );
               }
            }

            // Cek Deep Link untuk Reset Password (/?token=...&email=...)
            // Flutter terkadang membaca deep link sebagai route "/" dengan query parameters
            if (uri.path == '/' && uri.queryParameters.containsKey('token') && uri.queryParameters.containsKey('email')) {
               final token = uri.queryParameters['token'];
               final email = uri.queryParameters['email'];
               
               if (token != null && email != null) {
                 return MaterialPageRoute(
                   builder: (context) => UpdatePasswordPage(token: token, email: email),
                   settings: settings,
                 );
               }
            }
          }

          // 2. Cek Patient Routes Lainnya
          final routeBuilder = PatientRoutes.routes[settings.name];
          if (routeBuilder != null) {
            return MaterialPageRoute(builder: routeBuilder, settings: settings);
          }

          return null; // Biarkan jatuh ke onUnknownRoute jika benar-benar salah
        },

        onUnknownRoute: (settings) {
          return MaterialPageRoute(
            builder: (context) => Scaffold(
              appBar: AppBar(title: const Text('Halaman Tidak Ditemukan')),
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red,
                    ),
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
      ),
    );
  }
}
