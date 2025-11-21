import 'package:flutter/material.dart';
import 'package:dentalink/features/patient/auth/presentation/pages/update_password_page.dart';
import 'package:dentalink/features/patient/auth/presentation/pages/reset_password_page.dart';
import 'package:dentalink/features/patient/auth/presentation/pages/forgot_password_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DentaLink',
      debugShowCheckedModeBanner: false,

      // langsung arahkan ke UpdatePasswordPage
      home: ResetPasswordPage(),
    );
  }
}
