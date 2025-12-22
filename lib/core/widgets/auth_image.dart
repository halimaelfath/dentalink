import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AuthImage extends StatefulWidget {
  final String imageUrl;
  final String? authToken;
  final BoxFit fit;
  final double? width;
  final double? height;

  const AuthImage({
    Key? key,
    required this.imageUrl,
    this.authToken,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  }) : super(key: key);

  @override
  State<AuthImage> createState() => _AuthImageState();
}

class _AuthImageState extends State<AuthImage> {
  Future<Uint8List?>? _imageFuture;

  @override
  void initState() {
    super.initState();
    _imageFuture = _fetchImage();
  }

  @override
  void didUpdateWidget(AuthImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.imageUrl != oldWidget.imageUrl ||
        widget.authToken != oldWidget.authToken) {
      setState(() {
        _imageFuture = _fetchImage();
      });
    }
  }

  Future<Uint8List?> _fetchImage() async {
    try {
      final uri = Uri.parse(widget.imageUrl);
      final headers = <String, String>{
        if (widget.authToken != null && widget.authToken!.isNotEmpty)
          'Authorization': 'Bearer ${widget.authToken}',
        'Accept': 'application/json', // Avoid 302 login redirects
      };

      // print('🔍 [AuthImage] Fetching: ${widget.imageUrl}');

      final request = http.Request('GET', uri);
      request.headers.addAll(headers);

      // Gunakan send() bukan get() agar bisa kontrol redirect manual
      // Kita ingin follow redirect, tapi jika redirect ke file statis, kita mungkin perlu drop header Auth
      // Namun http.Request secara default tidak auto follow di level client, tergantung implementasi
      // Mari gunakan http.Client() yang bisa dikonfigurasi

      final client = http.Client();
      final streamedResponse = await client.send(request);
      final response = await http.Response.fromStream(streamedResponse);
      client.close();

      // Jika redirect (302/301), coba ikuti manual tanpa header Auth jika perlu
      if (response.statusCode == 302 || response.statusCode == 301) {
        final location = response.headers['location'];
        if (location != null) {
          debugPrint('↪️ [AuthImage] Redirected to: $location');
          debugPrint('   Following redirect without Auth header...');
          final newResponse = await http.get(Uri.parse(location));
          if (newResponse.statusCode == 200) {
            return newResponse.bodyBytes;
          }
        }
      }

      if (response.statusCode == 200) {
        return response.bodyBytes;
      } else {
        debugPrint(
          '❌ [AuthImage] Failed to load image. Status: ${response.statusCode}',
        );
        debugPrint('   URL: ${widget.imageUrl}');
        debugPrint(
          '   Response: ${response.body.substring(0, response.body.length > 200 ? 200 : response.body.length)}...',
        );

        // Retry without auth token if 403/401, maybe it's a public public file that dislikes headers?
        // (Unlikely for 403, but worth a shot for debug)
        if (response.statusCode == 403) {
          debugPrint('   Retrying without Auth header...');
          final retryResponse = await http.get(uri);
          if (retryResponse.statusCode == 200) {
            return retryResponse.bodyBytes;
          }
        }

        return null;
      }
    } catch (e) {
      debugPrint('❌ [AuthImage] Error fetching image: $e');
      if (e.toString().contains('Failed to fetch') ||
          e.toString().contains('XMLHttpRequest')) {
        debugPrint('⚠️ [AuthImage] This looks like a CORS error on Web.');
        debugPrint(
          '   Server MUST return "Access-Control-Allow-Origin: *" header.',
        );
        debugPrint(
          '   And allow "Authorization" in "Access-Control-Allow-Headers".',
        );
      }
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: _imageFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            width: widget.width ?? 100,
            height: widget.height ?? 100,
            child: const Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }

        if (snapshot.hasData && snapshot.data != null) {
          return Image.memory(
            snapshot.data!,
            fit: widget.fit,
            width: widget.width,
            height: widget.height,
            errorBuilder: (context, error, stackTrace) => _buildError(),
          );
        }

        return _buildError();
      },
    );
  }

  Widget _buildError() {
    return Container(
      width: widget.width ?? 100,
      height: widget.height ?? 100,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.broken_image, color: Colors.grey),
          const SizedBox(height: 4),
          Text(
            'Gagal memuat',
            style: TextStyle(fontSize: 10, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
