import 'package:flutter/material.dart';
import 'features/patient/education/presentation/pages/edukasi_general.dart';

void main() {
  runApp(DentalinkApp());
}

class DentalinkApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dentalink - Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Color(0xFFF5F7FA),
      ),
      home: EdukasiGeneralPage(),    
    );
  }
}

