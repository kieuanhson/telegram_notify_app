import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Android Emulator localhost: 10.0.2.2
  // Real device: Use your computer's local IP (e.g., 192.168.1.x) or public URL
  static const String _baseUrl = 'http://10.0.2.2:8000'; 
  
  static Future<void> registerToken(String token) async {
    final url = Uri.parse('$_baseUrl/webhook');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'fcm_token': token}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('Token registered successfully');
      } else {
        print('Failed to register token: ${response.statusCode} ${response.body}');
      }
    } catch (e) {
      print('Error sending token to server: $e');
    }
  }
}
