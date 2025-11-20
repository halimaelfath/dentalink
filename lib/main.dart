/* ------------------------- main.dart ------------------------- */

import 'package:flutter/material.dart';
import 'features/patient/education/presentation/pages/edukasi_general.dart';
import 'features/patient/education/presentation/pages/artikel.dart';
import 'features/patient/education/presentation/pages/video.dart';
import 'features/patient/education/presentation/pages/simpan.dart';
import 'features/patient/education/presentation/pages/video_show.dart';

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

