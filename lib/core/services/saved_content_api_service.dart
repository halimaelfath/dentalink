import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../models/saved_content_model.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Butuh token auth

class SavedContentApiService {
  
  // Helper untuk header token
  Future<Map<String, String>> _getHeaders() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('access_token'); 
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token', // Wajib ada karena pakai Auth::id()
    };
  }

  // GET ALL SAVED CONTENTS
  Future<List<SavedContentModel>> fetchSavedContents() async {
    final url = Uri.parse('${ApiConstants.baseUrl}/saved-contents');
    final headers = await _getHeaders();

    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      if (jsonResponse['success'] == true) {
        List data = jsonResponse['data'];
        return data.map((item) => SavedContentModel.fromJson(item)).toList();
      }
    }
    throw Exception('Gagal memuat konten tersimpan');
  }

  // Return boolean: True jika tersimpan, False jika terhapus
  Future<bool> toggleContent(int contentId, String contentType) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/saved-contents/toggle');
    final headers = await _getHeaders();
    
    final body = json.encode({
      'content_id': contentId,
      'content_type': contentType,
    });

    final response = await http.post(url, headers: headers, body: body);

    if (response.statusCode == 200) { // Toggle biasanya return 200 OK
      final jsonResponse = json.decode(response.body);
      // Backend mengirim status terbaru: true (tersimpan) atau false (terhapus)
      return jsonResponse['is_saved']; 
    } else {
      throw Exception('Gagal mengubah status simpan: ${response.body}');
    }
  }

  // DELETE (UNSAVE)
  Future<bool> unsaveContent(int savedId) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/saved-contents/$savedId');
    final headers = await _getHeaders();

    final response = await http.delete(url, headers: headers);

    if (response.statusCode == 200) {
      return true;
    }
    return false;
  }
}