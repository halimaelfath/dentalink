import 'dart:convert';
import 'dart:typed_data';
import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;

class OpenRouterService {
  // API Key untuk OpenRouter - Anda perlu mengganti ini dengan API key Anda sendiri
  // Dapatkan di: https://openrouter.ai/keys
  static const String _apiKey = 'YOUR_OPENROUTER_API_KEY_HERE';
  static const String _baseUrl = 'https://openrouter.ai/api/v1/chat/completions';
  static const String _model = 'google/gemma-3-27b-it:free';

  // Method untuk diagnosa dari gambar
  static Future<Map<String, dynamic>> diagnoseFromImage(
    dynamic imageFileOrBytes,
    List<String> symptoms,
  ) async {
    try {
      // Validasi API key
      if (_apiKey.isEmpty || _apiKey == 'YOUR_OPENROUTER_API_KEY_HERE') {
        throw Exception(
            'API Key belum diatur. Silakan set API key OpenRouter di openrouter_service.dart');
      }

      String prompt = _buildPrompt(symptoms);

      // Build messages array
      List<Map<String, dynamic>> messages = [];

      // Jika ada gambar, tambahkan gambar sebagai base64
      if (imageFileOrBytes != null) {
        Uint8List imageBytes;
        if (imageFileOrBytes is Uint8List) {
          // Untuk web, langsung gunakan bytes
          imageBytes = imageFileOrBytes;
        } else {
          // Untuk mobile, baca bytes dari File
          imageBytes = await imageFileOrBytes.readAsBytes();
        }

        // Convert to base64
        String base64Image = base64Encode(imageBytes);

        // Build message with image (OpenRouter supports vision through content array)
        messages.add({
          'role': 'user',
          'content': [
            {
              'type': 'text',
              'text': prompt,
            },
            {
              'type': 'image_url',
              'image_url': {
                'url': 'data:image/jpeg;base64,$base64Image',
              },
            },
          ],
        });
      } else {
        // Jika tidak ada gambar, gunakan text content saja
        messages.add({
          'role': 'user',
          'content': prompt,
        });
      }

      // Make API call with timeout
      http.Response response;
      try {
        response = await http
            .post(
              Uri.parse(_baseUrl),
              headers: {
                'Authorization': 'Bearer $_apiKey',
                'Content-Type': 'application/json',
                'HTTP-Referer': 'https://dentalink.app', // Optional: for analytics
              },
              body: json.encode({
                'model': _model,
                'messages': messages,
                'reasoning': {'enabled': true},
              }),
            )
            .timeout(
              const Duration(seconds: 60),
              onTimeout: () {
                throw TimeoutException(
                  'Request timeout: Tidak ada response dari server setelah 60 detik',
                  const Duration(seconds: 60),
                );
              },
            );
      } on SocketException catch (e) {
        throw Exception('Tidak dapat terhubung ke server OpenRouter: ${e.message}');
      } on TimeoutException catch (e) {
        throw Exception('Request timeout: ${e.message}');
      } on FormatException catch (e) {
        throw Exception('Error format data: ${e.message}');
      } catch (e) {
        throw Exception('Error koneksi: ${e.toString()}');
      }

      // Handle response status code
      if (response.statusCode != 200) {
        Map<String, dynamic>? errorBody;
        String errorMessage = 'Unknown error';
        
        try {
          errorBody = json.decode(response.body) as Map<String, dynamic>;
          if (errorBody['error'] != null) {
            if (errorBody['error'] is Map) {
              errorMessage = errorBody['error']?['message']?.toString() ?? 
                           errorBody['error']?.toString() ?? 
                           response.body;
            } else {
              errorMessage = errorBody['error'].toString();
            }
          } else {
            errorMessage = response.body;
          }
        } catch (e) {
          errorMessage = response.body;
        }

        // Map HTTP status codes to specific error messages
        switch (response.statusCode) {
          case 400:
            throw Exception('Bad Request: $errorMessage');
          case 401:
            throw Exception('Unauthorized: API key tidak valid. Silakan periksa API key Anda.');
          case 403:
            throw Exception('Forbidden: Akses ditolak. Pastikan API key memiliki izin yang cukup.');
          case 404:
            throw Exception('Not Found: Endpoint tidak ditemukan.');
          case 429:
            throw Exception('Rate Limit: Terlalu banyak request. Silakan tunggu beberapa saat.');
          case 500:
            throw Exception('Server Error: Terjadi kesalahan pada server OpenRouter.');
          case 502:
          case 503:
          case 504:
            throw Exception('Service Unavailable: Server OpenRouter sedang tidak tersedia.');
          default:
            throw Exception(
                'OpenRouter API Error (${response.statusCode}): $errorMessage');
        }
      }

      // Parse response body
      Map<String, dynamic> responseBody;
      try {
        responseBody = json.decode(response.body) as Map<String, dynamic>;
      } on FormatException catch (e) {
        throw Exception('Error parsing response: ${e.message}');
      } catch (e) {
        throw Exception('Error membaca response: ${e.toString()}');
      }
      
      // Validate response structure
      if (responseBody['choices'] == null) {
        throw Exception('Response tidak valid: tidak ada field "choices"');
      }
      
      if (responseBody['choices'] is! List || responseBody['choices'].isEmpty) {
        throw Exception('Response tidak valid: tidak ada pilihan response dari OpenRouter API');
      }

      final choice = responseBody['choices'][0] as Map<String, dynamic>;
      
      if (choice['message'] == null) {
        throw Exception('Response tidak valid: tidak ada field "message"');
      }
      
      final message = choice['message'] as Map<String, dynamic>;
      
      if (message['content'] == null) {
        throw Exception('Response kosong: tidak ada konten dari OpenRouter API');
      }

      // Extract content safely
      String responseText;
      try {
        if (message['content'] is String) {
          responseText = (message['content'] as String).trim();
        } else if (message['content'] is List) {
          responseText = (message['content'] as List)
              .map((e) => e.toString())
              .join(' ')
              .trim();
        } else {
          responseText = message['content'].toString().trim();
        }
      } catch (e) {
        throw Exception('Error membaca konten response: ${e.toString()}');
      }

      if (responseText.isEmpty) {
        throw Exception('Response kosong: OpenRouter API tidak mengembalikan teks');
      }

      return _parseResponse(responseText);
    } catch (e) {
      // Comprehensive error handling
      return _handleError(e, 'diagnosa');
    }
  }

  // Method untuk diagnosa hanya dari gejala (tanpa gambar)
  static Future<Map<String, dynamic>> diagnoseFromSymptoms(
    List<String> symptoms,
  ) async {
    return diagnoseFromImage(null, symptoms);
  }

  // Store conversation history with reasoning_details
  static List<Map<String, dynamic>> _conversationHistory = [];

  // Method untuk chat dengan context hasil diagnosa
  static Future<String> chatWithContext(
    String userMessage,
    Map<String, dynamic> diagnosisResult,
  ) async {
    try {
      if (_apiKey.isEmpty || _apiKey == 'YOUR_OPENROUTER_API_KEY_HERE') {
        throw Exception('API Key belum diatur');
      }

      final diagnosis = diagnosisResult['diagnosis'] ?? 'Konsultasi diperlukan';
      final severity = diagnosisResult['severity'] ?? 'sedang';
      final description = diagnosisResult['description'] ?? '';
      final suggestions =
          diagnosisResult['suggestions'] as List<dynamic>? ?? [];

      // Build system context dengan hasil diagnosa
      final systemContext =
          '''Kamu adalah asisten dokter gigi AI yang membantu menjawab pertanyaan pasien tentang diagnosa mereka.

HASIL DIAGNOSA SEBELUMNYA:
- Diagnosis: $diagnosis
- Tingkat Keparahan: $severity
- Penjelasan: $description
- Saran: ${suggestions.join(', ')}

INSTRUKSI:
- Jawab pertanyaan dengan singkat dan mudah dipahami (maksimal 3 kalimat)
- Gunakan bahasa yang ramah dan profesional
- Berikan informasi yang relevan berdasarkan diagnosa di atas
- Jika pertanyaan tidak terkait dengan diagnosa, arahkan kembali ke topik kesehatan gigi
- Jangan memberikan diagnosa baru, fokus pada penjelasan diagnosa yang sudah ada''';

      // Build messages array
      List<Map<String, dynamic>> messages = [];

      // If this is the first message in the conversation, add system context as first user message
      if (_conversationHistory.isEmpty) {
        messages.add({
          'role': 'user',
          'content': systemContext + '\n\nPERTANYAAN PASIEN: $userMessage\n\nJawab dengan singkat dan jelas:',
        });
      } else {
        // Add previous conversation history (including preserved reasoning_details)
        messages.addAll(_conversationHistory);
        // Add new user message
        messages.add({
          'role': 'user',
          'content': userMessage,
        });
      }

      // Make API call with reasoning enabled and timeout
      http.Response response;
      try {
        response = await http
            .post(
              Uri.parse(_baseUrl),
              headers: {
                'Authorization': 'Bearer $_apiKey',
                'Content-Type': 'application/json',
                'HTTP-Referer': 'https://dentalink.app', // Optional: for analytics
              },
              body: json.encode({
                'model': _model,
                'messages': messages,
                'reasoning': {'enabled': true},
              }),
            )
            .timeout(
              const Duration(seconds: 60),
              onTimeout: () {
                throw TimeoutException(
                  'Request timeout: Tidak ada response dari server setelah 60 detik',
                  const Duration(seconds: 60),
                );
              },
            );
      } on SocketException catch (e) {
        throw Exception('Tidak dapat terhubung ke server OpenRouter: ${e.message}');
      } on TimeoutException catch (e) {
        throw Exception('Request timeout: ${e.message}');
      } on FormatException catch (e) {
        throw Exception('Error format data: ${e.message}');
      } catch (e) {
        throw Exception('Error koneksi: ${e.toString()}');
      }

      // Handle response status code
      if (response.statusCode != 200) {
        Map<String, dynamic>? errorBody;
        String errorMessage = 'Unknown error';
        
        try {
          errorBody = json.decode(response.body) as Map<String, dynamic>;
          if (errorBody['error'] != null) {
            if (errorBody['error'] is Map) {
              errorMessage = errorBody['error']?['message']?.toString() ?? 
                           errorBody['error']?.toString() ?? 
                           response.body;
            } else {
              errorMessage = errorBody['error'].toString();
            }
          } else {
            errorMessage = response.body;
          }
        } catch (e) {
          errorMessage = response.body;
        }

        // Map HTTP status codes to specific error messages
        switch (response.statusCode) {
          case 400:
            throw Exception('Bad Request: $errorMessage');
          case 401:
            throw Exception('Unauthorized: API key tidak valid. Silakan periksa API key Anda.');
          case 403:
            throw Exception('Forbidden: Akses ditolak. Pastikan API key memiliki izin yang cukup.');
          case 404:
            throw Exception('Not Found: Endpoint tidak ditemukan.');
          case 429:
            throw Exception('Rate Limit: Terlalu banyak request. Silakan tunggu beberapa saat.');
          case 500:
            throw Exception('Server Error: Terjadi kesalahan pada server OpenRouter.');
          case 502:
          case 503:
          case 504:
            throw Exception('Service Unavailable: Server OpenRouter sedang tidak tersedia.');
          default:
            throw Exception(
                'OpenRouter API Error (${response.statusCode}): $errorMessage');
        }
      }

      // Parse response body
      Map<String, dynamic> responseBody;
      try {
        responseBody = json.decode(response.body) as Map<String, dynamic>;
      } on FormatException catch (e) {
        throw Exception('Error parsing response: ${e.message}');
      } catch (e) {
        throw Exception('Error membaca response: ${e.toString()}');
      }
      
      // Validate response structure
      if (responseBody['choices'] == null) {
        throw Exception('Response tidak valid: tidak ada field "choices"');
      }
      
      if (responseBody['choices'] is! List || responseBody['choices'].isEmpty) {
        throw Exception('Response tidak valid: tidak ada pilihan response dari OpenRouter API');
      }

      final choice = responseBody['choices'][0] as Map<String, dynamic>;
      
      if (choice['message'] == null) {
        throw Exception('Response tidak valid: tidak ada field "message"');
      }
      
      final assistantMessage = choice['message'] as Map<String, dynamic>;
      
      if (assistantMessage['content'] == null) {
        throw Exception('Response kosong: tidak ada konten dari OpenRouter API');
      }

      // Extract content - OpenRouter returns content as string or list
      String responseText;
      try {
        if (assistantMessage['content'] is String) {
          responseText = (assistantMessage['content'] as String).trim();
        } else if (assistantMessage['content'] is List) {
          // Handle list content (shouldn't happen with text models, but just in case)
          responseText = (assistantMessage['content'] as List)
              .map((e) => e.toString())
              .join(' ')
              .trim();
        } else {
          responseText = assistantMessage['content'].toString().trim();
        }
      } catch (e) {
        throw Exception('Error membaca konten response: ${e.toString()}');
      }

      if (responseText.isEmpty) {
        throw Exception('Response kosong: OpenRouter API tidak mengembalikan teks');
      }

      // Preserve the assistant message with reasoning_details for next call
      // This matches the user's example pattern - pass back reasoning_details unmodified
      Map<String, dynamic> assistantMessageWithReasoning = {
        'role': 'assistant',
        'content': responseText,
      };
      
      // Preserve reasoning_details if present (pass back unmodified)
      if (assistantMessage['reasoning_details'] != null) {
        assistantMessageWithReasoning['reasoning_details'] = assistantMessage['reasoning_details'];
      }

      // Update conversation history
      if (_conversationHistory.isEmpty) {
        // First message - add the user message with system context
        _conversationHistory.add(messages.first);
      } else {
        // Previous messages already in history, add the new user message
        _conversationHistory.add({
          'role': 'user',
          'content': userMessage,
        });
      }
      
      // Add assistant response with reasoning_details (for next call)
      _conversationHistory.add(assistantMessageWithReasoning);

      return responseText.trim();
    } catch (e) {
      // Handle error and return user-friendly message
      final errorInfo = _handleError(e, 'chat');
      String errorMessage = errorInfo['description'] ?? 
          'Maaf, terjadi kesalahan saat memproses pertanyaan Anda. Silakan coba lagi.';
      
      // Return simple error message for chat (not full error object)
      return errorMessage;
    }
  }

  // Clear conversation history (useful for starting new chat)
  static void clearConversationHistory() {
    _conversationHistory.clear();
  }

  // Build prompt untuk diagnosis
  static String _buildPrompt(List<String> symptoms) {
    String symptomsText = symptoms.isEmpty
        ? 'Tidak ada gejala spesifik yang dipilih'
        : symptoms.join(', ');

    return '''Kamu adalah dokter gigi AI yang berpengalaman. Analisislah kondisi gigi berdasarkan informasi berikut:

Gejala yang dipilih: $symptomsText

PERHATIAN PENTING:
1. Jika ada gambar: PERTAMA-TAMA pastikan gambar tersebut adalah gambar gigi/mulut. Jika bukan gambar gigi (misalnya tangan, wajah, benda lain), gunakan severity: "error" dan diagnosis: "Gambar bukan gigi"
2. Jika gambar menunjukkan gigi sehat tanpa masalah: gunakan severity: "sehat" atau "ringan" dan diagnosis: "Gigi sehat"
3. Jika ada masalah pada gigi: gunakan severity sesuai tingkat keparahan (ringan, sedang, berat, kritis)
4. Deskripsi harus SINGKAT, JELAS, dan MUDAH DIPAHAMI (maksimal 2 kalimat)

Berdasarkan informasi di atas (dan gambar gigi jika tersedia), berikan diagnosa dalam format JSON berikut:

{
  "diagnosis": "Nama penyakit/kondisi gigi yang terdiagnosa",
  "severity": "sehat|ringan|sedang|berat|kritis|error",
  "description": "Penjelasan singkat dan mudah dipahami (maksimal 2 kalimat)",
  "suggestions": ["Saran 1", "Saran 2", "Saran 3"],
  "recommendation": "ya|tidak|tidak mendesak"
}

ATURAN SEVERITY:
- "sehat": Gigi sehat tanpa masalah
- "ringan": Masalah kecil yang bisa ditangani sendiri
- "sedang": Perlu perawatan, sebaiknya ke dokter
- "berat": Perlu perawatan dokter segera
- "kritis": Perlu perawatan darurat
- "error": Gambar bukan gigi atau tidak bisa dianalisis

ATURAN DESCRIPTION:
- Maksimal 2 kalimat
- Gunakan bahasa sederhana dan mudah dipahami
- Jelaskan kondisi secara singkat

ATURAN SUGGESTIONS:
- Berikan 3 saran perawatan yang praktis
- Saran harus spesifik dan bisa dilakukan

Jawab HANYA dengan JSON tanpa teks tambahan apapun.
''';
  }

  // Parse response dari OpenRouter menjadi structured data
  static Map<String, dynamic> _parseResponse(String responseText) {
    try {
      // Hapus markdown code blocks jika ada
      String cleaned =
          responseText.replaceAll('```json', '').replaceAll('```', '').trim();

      // Coba parse JSON langsung dulu
      try {
        final decoded = json.decode(cleaned) as Map<String, dynamic>;
        return {
          'diagnosis':
              decoded['diagnosis']?.toString() ?? 'Konsultasi diperlukan',
          'severity': decoded['severity']?.toString() ?? 'sedang',
          'description': decoded['description']?.toString() ??
              'Konsultasi dengan dokter gigi diperlukan untuk diagnosa yang lebih akurat',
          'suggestions': decoded['suggestions'] is List
              ? List<String>.from(
                  (decoded['suggestions'] as List).map((e) => e.toString()))
              : _getDefaultSuggestions(),
          'recommendation': decoded['recommendation']?.toString() ?? 'ya',
        };
      } catch (_) {
        // Jika parse langsung gagal, cari JSON dalam text
      }

      // Cari JSON object di dalam text menggunakan regex yang lebih robust
      final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(cleaned);
      if (jsonMatch != null) {
        final jsonString = jsonMatch.group(0);
        if (jsonString != null) {
          try {
            final decoded = json.decode(jsonString) as Map<String, dynamic>;
            return {
              'diagnosis':
                  decoded['diagnosis']?.toString() ?? 'Konsultasi diperlukan',
              'severity': decoded['severity']?.toString() ?? 'sedang',
              'description': decoded['description']?.toString() ??
                  'Konsultasi dengan dokter gigi diperlukan untuk diagnosa yang lebih akurat',
              'suggestions': decoded['suggestions'] is List
                  ? List<String>.from(
                      (decoded['suggestions'] as List).map((e) => e.toString()))
                  : _getDefaultSuggestions(),
              'recommendation': decoded['recommendation']?.toString() ?? 'ya',
            };
          } catch (_) {
            // Ignore parsing error
          }
        }
      }

      // Jika JSON parsing gagal, coba extract secara manual
      return {
        'diagnosis':
            _extractValue(cleaned, 'diagnosis', 'Konsultasi diperlukan'),
        'severity': _extractValue(cleaned, 'severity', 'sedang'),
        'description': _extractValue(cleaned, 'description',
            'Konsultasi dengan dokter gigi diperlukan untuk diagnosa yang lebih akurat'),
        'suggestions': _extractArray(cleaned, 'suggestions'),
        'recommendation': _extractValue(cleaned, 'recommendation', 'ya'),
      };
    } catch (_) {
      // Fallback jika parsing gagal
      return {
        'diagnosis': 'Konsultasi diperlukan',
        'severity': 'sedang',
        'description': responseText.isNotEmpty
            ? (responseText.length > 200
                ? responseText.substring(0, 200) + '...'
                : responseText)
            : 'Konsultasi dengan dokter gigi diperlukan untuk diagnosa yang lebih akurat',
        'suggestions': _getDefaultSuggestions(),
        'recommendation': 'ya',
      };
    }
  }

  static String _extractValue(String text, String key, String defaultValue) {
    try {
      final regex = RegExp('"$key"\\s*:\\s*"([^"]+)"');
      final match = regex.firstMatch(text);
      return match?.group(1) ?? defaultValue;
    } catch (e) {
      return defaultValue;
    }
  }

  static List<String> _extractArray(String text, String key) {
    try {
      final regex = RegExp('"$key"\\s*:\\s*\\[([^\\]]+)\\]');
      final match = regex.firstMatch(text);
      if (match != null) {
        String arrayContent = match.group(1) ?? '';
        List<String> items = arrayContent
            .split(',')
            .map((e) => e.trim().replaceAll('"', ''))
            .where((e) => e.isNotEmpty)
            .toList();
        return items.isNotEmpty ? items : _getDefaultSuggestions();
      }
      return _getDefaultSuggestions();
    } catch (e) {
      return _getDefaultSuggestions();
    }
  }

  static List<String> _getDefaultSuggestions() {
    return [
      'Kunjungi dokter gigi untuk pemeriksaan lebih lanjut',
      'Jaga kebersihan gigi dan mulut dengan rutin',
      'Gunakan obat kumur antiseptik jika diperlukan'
    ];
  }

  // Comprehensive error handler
  static Map<String, dynamic> _handleError(dynamic error, String context) {
    String errorMessage = error.toString();
    String errorType = 'Unknown Error';
    String diagnosis = 'Tidak dapat melakukan diagnosa';
    String description = 'Terjadi kesalahan saat memproses $context.';
    List<String> suggestions = [];

    // Categorize errors
    if (error is TimeoutException) {
      errorType = 'Timeout';
      diagnosis = 'Timeout';
      description = 'Request timeout: Server tidak merespons dalam waktu yang ditentukan.';
      suggestions = [
        'Periksa koneksi internet Anda',
        'Pastikan server OpenRouter sedang online',
        'Coba lagi beberapa saat kemudian',
        'Jika masalah berlanjut, hubungi support'
      ];
    } else if (error is SocketException) {
      errorType = 'Network Error';
      diagnosis = 'Error Koneksi';
      description = 'Tidak dapat terhubung ke server OpenRouter. Periksa koneksi internet Anda.';
      suggestions = [
        'Periksa koneksi internet Anda',
        'Pastikan Anda terhubung ke internet',
        'Coba matikan dan nyalakan WiFi/mobile data',
        'Cek apakah firewall memblokir koneksi'
      ];
    } else if (error is FormatException) {
      errorType = 'Format Error';
      diagnosis = 'Error Format Data';
      description = 'Data yang diterima tidak dalam format yang diharapkan.';
      suggestions = [
        'Coba lagi dengan data yang berbeda',
        'Pastikan gambar yang diupload valid',
        'Coba refresh aplikasi',
        'Jika masalah berlanjut, hubungi support'
      ];
    } else if (errorMessage.contains('Unauthorized') ||
        errorMessage.contains('401') ||
        errorMessage.contains('API key tidak valid') ||
        errorMessage.contains('authentication')) {
      errorType = 'Authentication Error';
      diagnosis = 'Error Autentikasi API';
      description =
          'API key OpenRouter tidak valid atau tidak memiliki akses. Silakan periksa API key Anda di https://openrouter.ai/keys';
      suggestions = [
        'Periksa API key di file openrouter_service.dart',
        'Pastikan API key valid di https://openrouter.ai/keys',
        'Cek apakah API key memiliki izin untuk model yang digunakan',
        'Pastikan tidak ada spasi atau karakter tambahan pada API key'
      ];
    } else if (errorMessage.contains('Forbidden') ||
        errorMessage.contains('403') ||
        errorMessage.contains('permission') ||
        errorMessage.contains('access denied')) {
      errorType = 'Permission Error';
      diagnosis = 'Error Izin Akses';
      description =
          'Akses ditolak. Pastikan API key memiliki izin yang cukup untuk menggunakan model ini.';
      suggestions = [
        'Periksa izin API key di https://openrouter.ai/keys',
        'Pastikan API key memiliki akses ke model google/gemma-3-27b-it:free',
        'Cek saldo atau kuota API key Anda',
        'Hubungi support OpenRouter jika masalah berlanjut'
      ];
    } else if (errorMessage.contains('Rate Limit') ||
        errorMessage.contains('429') ||
        errorMessage.contains('rate limit') ||
        errorMessage.contains('too many requests')) {
      errorType = 'Rate Limit Error';
      diagnosis = 'Kuota Habis';
      description =
          'Terlalu banyak request dalam waktu singkat. Silakan tunggu beberapa saat sebelum mencoba lagi.';
      suggestions = [
        'Tunggu beberapa menit sebelum mencoba lagi',
        'Kurangi frekuensi request',
        'Cek kuota API di https://openrouter.ai/keys',
        'Pertimbangkan untuk upgrade paket jika diperlukan'
      ];
    } else if (errorMessage.contains('Bad Request') ||
        errorMessage.contains('400') ||
        errorMessage.contains('invalid request')) {
      errorType = 'Bad Request Error';
      diagnosis = 'Error Request';
      description =
          'Request yang dikirim tidak valid. Silakan coba lagi dengan data yang berbeda.';
      suggestions = [
        'Pastikan gambar yang diupload valid (format: JPEG, PNG)',
        'Coba lagi dengan gambar yang berbeda',
        'Pastikan gejala yang dipilih valid',
        'Coba refresh aplikasi'
      ];
    } else if (errorMessage.contains('Server Error') ||
        errorMessage.contains('500') ||
        errorMessage.contains('502') ||
        errorMessage.contains('503') ||
        errorMessage.contains('504') ||
        errorMessage.contains('Service Unavailable')) {
      errorType = 'Server Error';
      diagnosis = 'Error Server';
      description =
          'Terjadi kesalahan pada server OpenRouter. Silakan coba lagi beberapa saat kemudian.';
      suggestions = [
        'Coba lagi beberapa saat kemudian',
        'Cek status OpenRouter di https://status.openrouter.ai',
        'Pastikan model yang digunakan tersedia',
        'Jika masalah berlanjut, hubungi support'
      ];
    } else if (errorMessage.contains('quota') ||
        errorMessage.contains('insufficient') ||
        errorMessage.contains('balance')) {
      errorType = 'Quota Error';
      diagnosis = 'Kuota Habis';
      description =
          'Kuota atau saldo API OpenRouter telah habis. Silakan top up saldo atau upgrade paket.';
      suggestions = [
        'Cek saldo di https://openrouter.ai/keys',
        'Top up saldo jika diperlukan',
        'Pertimbangkan untuk upgrade paket',
        'Cek penggunaan API key Anda'
      ];
    } else {
      // Default error handling
      errorType = 'Unknown Error';
      diagnosis = 'Error Tidak Diketahui';
      description = 'Terjadi kesalahan yang tidak diketahui saat memproses $context.';
      suggestions = [
        'Periksa koneksi internet Anda',
        'Pastikan API key OpenRouter valid',
        'Coba lagi beberapa saat kemudian',
        'Jika masalah berlanjut, hubungi support'
      ];
    }

    return {
      'error': true,
      'errorType': errorType,
      'message': errorMessage,
      'diagnosis': diagnosis,
      'severity': 'sedang', // Gunakan 'sedang' bukan 'unknown' agar UI bisa handle
      'description': description,
      'suggestions': suggestions,
      'recommendation': 'ya',
    };
  }
}

