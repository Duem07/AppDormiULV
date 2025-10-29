import 'dart:convert';
import 'package:gestion_dormitorios/config/api_config.dart';
import 'package:http/http.dart' as http;

class AuthService {
  static const String _baseUrl =  '${ApiConfig.baseUrl}/auth/login';

  Future<Map<String, dynamic>> login(String usuarioID, String password) async {
    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'usuarioID': usuarioID, 'password': password}),
      );

    if (response.statusCode == 200) {
      return jsonDecode(response.body); 
    } else {
        return {'success': false, 'message': 'Credenciales incorrectas'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }
}
