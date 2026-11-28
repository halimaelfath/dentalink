import 'package:dentalink/features/doctor/home_screen.dart';
import 'package:dentalink/core/providers/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _TestUserProvider extends UserProvider {
  @override
  Future<void> fetchDoctorProfile() async {}
}

void main() {
  setUpAll(() {
    dotenv.testLoad(fileInput: 'BASE_URL=http://127.0.0.1:8000/api');
  });

  testWidgets('DoctorHomeScreen builds without crashing', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<UserProvider>(
        create: (_) => _TestUserProvider(),
        child: const MaterialApp(home: DoctorHomeScreen()),
      ),
    );

    expect(find.text('Artikel DentaLink'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
