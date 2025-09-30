import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ApiService {
  // Dynamically resolve backend URL (works for emulator and real device with adb reverse)
  static String? _resolvedBaseUrl;

  static Future<String> _getBaseUrl() async {
    if (_resolvedBaseUrl != null) return _resolvedBaseUrl!;

    final List<String> candidates;
    if (Platform.isAndroid) {
      // Prefer 127.0.0.1 for adb reverse on physical devices; fallback to localhost and emulator host
      candidates = [
        'http://127.0.0.1:5000',
        'http://localhost:5000',
        'http://10.0.2.2:5000',
      ];
    } else if (Platform.isIOS) {
      candidates = ['http://localhost:5000'];
    } else {
      candidates = ['http://localhost:5000'];
    }

    for (final base in candidates) {
      try {
        final resp = await http
            .get(Uri.parse('$base/health'))
            .timeout(const Duration(seconds: 1));
        if (resp.statusCode == 200) {
          _resolvedBaseUrl = base;
          print('✅ Backend reachable at: $base');
          return base;
        }
      } catch (_) {
        // Try next candidate
      }
    }

    // Cache first candidate as a fallback to avoid repeated probing.
    _resolvedBaseUrl = candidates.first;
    print('⚠️ Using fallback backend URL: ${_resolvedBaseUrl}');
    return _resolvedBaseUrl!;
  }

  static Future<Map<String, dynamic>> classifyImage(File imageFile) async {
    try {
      final baseUrl = await _getBaseUrl();
      print('🔄 Starting image classification...');
      print('📡 API URL: $baseUrl/classify');
      
      var request = http.MultipartRequest(
        'POST',
  Uri.parse('$baseUrl/classify'),
      );

      request.files.add(
        await http.MultipartFile.fromPath('image', imageFile.path),
      );

      print('📤 Sending request...');
      
      // Set timeout
      var streamedResponse = await request.send().timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Request timeout - Backend may not be running');
        },
      );
      
  var response = await http.Response.fromStream(streamedResponse);
      
      print('📥 Response status: ${response.statusCode}');
      print('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        var jsonData = json.decode(response.body);
        return {
          'success': true,
          'data': jsonData,
        };
      } else {
        return {
          'success': false,
          'error': 'Server error: ${response.statusCode} - ${response.body}',
        };
      }
    } catch (e) {
      print('❌ API Error: $e');
      return {
        'success': false,
        'error': 'Network error: ${e.toString()}',
      };
    }
  }

  static Future<List<Map<String, dynamic>>> getCattleBreeds() async {
    try {
      final baseUrl = await _getBaseUrl();
      print('🔄 Fetching cattle breeds...');
      
      var response = await http.get(
        Uri.parse('$baseUrl/breeds'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));
      
      print('📥 Breeds response: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        var jsonData = json.decode(response.body);
        return List<Map<String, dynamic>>.from(jsonData['breeds'] ?? []);
      } else {
        print('❌ Failed to fetch breeds: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('❌ Error fetching breeds: $e');
      return [];
    }
  }

  static Future<bool> checkHealth() async {
    try {
      final baseUrl = await _getBaseUrl();
      var response = await http.get(
        Uri.parse('$baseUrl/health'),
      ).timeout(const Duration(seconds: 5));
      
      return response.statusCode == 200;
    } catch (e) {
      print('❌ Health check failed: $e');
      return false;
    }
  }
}
