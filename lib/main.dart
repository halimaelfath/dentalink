import 'package:flutter/material.dart';
import 'package:app_links/app_links.dart';
import 'package:dentalink/features/patient/auth/presentation/pages/reset_password_page.dart';
import 'package:dentalink/features/patient/auth/presentation/pages/update_password_page.dart';

void main() {
  runApp(const MyApp());
}
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late AppLinks _appLinks;
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  Uri? _pendingUri;

  @override
  void initState() {
    super.initState();
    _appLinks = AppLinks();
    _handleInitialUri();
    _handleIncomingLinks();
  }

  Future<void> _handleInitialUri() async {
    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        _handleDeepLink(initialUri);
      }
    } catch (e) {
      print('Error handling initial URI: $e');
    }
  }

  void _handleIncomingLinks() {
    _appLinks.uriLinkStream.listen(
      (Uri? uri) {
        if (uri != null) {
          _handleDeepLink(uri);
        }
      },
      onError: (err) {
        print('Error handling incoming links: $err');
      },
    );
  }

  void _handleDeepLink(Uri uri) {
    if (uri.scheme == 'dentalink' && uri.host == 'reset-password') {
      final token = uri.queryParameters['token'];
      final email = uri.queryParameters['email'];

      if (token != null && email != null) {
        // Jika navigator sudah ready, navigate langsung
        if (_navigatorKey.currentState != null) {
          _navigatorKey.currentState!.pushReplacement(
            MaterialPageRoute(
              builder: (context) =>
                  UpdatePasswordPage(token: token, email: email),
            ),
          );
        } else {
          // Simpan untuk navigate nanti
          setState(() {
            _pendingUri = uri;
          });
        }
      }
    }
  }

  //! Ganti Halaman Screen DIsini
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DentaLink',
      debugShowCheckedModeBanner: false,
      navigatorKey: _navigatorKey,
      home: _pendingUri != null ? _buildDeepLinkPage() : ResetPasswordPage(), //? Ganti Halaman Awal Disini
    );
  }

  //? Halaman Akan Berganti Jika ClicK URL links (untuk updatePassword)
  Widget _buildDeepLinkPage() {
    final uri = _pendingUri!;
    final token = uri.queryParameters['token'];
    final email = uri.queryParameters['email'];

    //! Reset pending URI
    _pendingUri = null;

    return UpdatePasswordPage(token: token!, email: email!);
  }
}
