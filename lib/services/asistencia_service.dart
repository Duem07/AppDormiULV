import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:gestion_dormitorios/config/api_config.dart';
import 'package:gestion_dormitorios/Administrador/Monitor/models/asistencia_model.dart'; 

class AsistenciaService {
  
  final String _baseUrl = "${ApiConfig.baseUrl}/asistencia";

  Future<List<Asistencia>> getAsistenciasCulto({
    required int idTipoCulto,
    DateTime? fecha,
  }) async {
    String url = '$_baseUrl/culto?idTipoCulto=$idTipoCulto';
    if (fecha != null) {
      url += '&fecha=${fecha.toIso8601String().substring(0, 10)}';
    }

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = json.decode(response.body);
        if (body['success'] == true) {
          final List<dynamic> data = body['data'];
          return data.map((json) => Asistencia.fromJson(json)).toList();
        } else {
          throw Exception(body['message'] ?? 'Error al obtener datos del servidor');
        }
      } else {
        throw Exception('Fallo la conexión con el servidor: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión o al procesar la respuesta: $e');
    }
  }
}
