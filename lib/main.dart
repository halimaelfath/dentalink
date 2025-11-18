/* ------------------------- main.dart ------------------------- */

import 'package:flutter/material.dart';
import 'edukasi_general.dart';
import 'artikel.dart';
import 'video.dart';
import 'simpan.dart';
import 'video_tampil.dart';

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
      initialRoute: '/',
      routes: {
        '/': (_) => EdukasiGeneralPage(),
        '/artikel': (_) => ArtikelPage(),
        '/video': (_) => VideoPage(),
        '/simpan': (_) => SimpanPage(),
        '/video_tampil': (_) => VideoTampilPage(),
      },
    );
  }
}

