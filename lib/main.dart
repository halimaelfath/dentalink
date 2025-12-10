import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dentalink/features/doctor/splash_screen.dart';
import 'package:dentalink/features/doctor/home_screen.dart';
import 'package:dentalink/features/patient/app/patient_routes.dart';
import 'package:dentalink/core/services/chat_service.dart';
import 'package:dentalink/core/services/notification_tracker_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi layanan chat
  await ChatService.initialize();

  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      // Aplikasi di background, kita biarkan koneksi tetap aktif
    } else if (state == AppLifecycleState.detached) {
      // Aplikasi benar-benar ditutup
      ChatService.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => NotificationTrackerService(),
      child: MaterialApp(
        title: 'DentaLink',
        debugShowCheckedModeBanner: false,
        routes: {
          ...PatientRoutes.routes,
          '/doctor-home': (context) => const DoctorHomeScreen(),
          '/splash': (context) => const Splash_Screen(),
        },
        home: const Splash_Screen(),
      ),
    );
  }
}