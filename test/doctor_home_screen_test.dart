import 'package:dentalink/features/doctor/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('DoctorHomeScreen builds without crashing', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: DoctorHomeScreen()));

    await tester.pumpAndSettle(const Duration(milliseconds: 100));
  });
}



