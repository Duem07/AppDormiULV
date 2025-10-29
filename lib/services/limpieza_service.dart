import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:gestion_dormitorios/config/api_config.dart';
import 'package:gestion_dormitorios/Estudiantes/models/limpieza_model.dart'; 
import 'package:gestion_dormitorios/Administrador/Monitor/models/criterio_limpieza_model.dart'; 
import 'package:gestion_dormitorios/Administrador/Monitor/models/cuarto_para_evaluar_model.dart'; 

class LimpiezaService {
  final String _baseUrl = "${ApiConfig.baseUrl}/limpieza";

  Future<LimpiezaReporte?> obtenerUltimaLimpieza(int idCuarto) async {
    final url = Uri.parse("$_baseUrl/detalle/$idCuarto");
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final Map<String, dynamic> body = json.decode(response.body);
        if (body['success'] == true && body['data'] != null) {
          return LimpiezaReporte.fromJson(body['data']);
        } else if (body['success'] == true && body['data'] == null) {
            return null; 
        } else {
          print("API error en obtenerUltimaLimpieza: ${body['message']}");
          return null; 
        }
      } else {
        print("HTTP Error en obtenerUltimaLimpieza: ${response.statusCode}");
        return null; 
      }
    } catch (e) {
      print("Exception en obtenerUltimaLimpieza: $e");
       return null; 
    }
  }

  Future<List<CriterioLimpieza>> obtenerCriterios() async {
    final url = Uri.parse("$_baseUrl/criterios");
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final Map<String, dynamic> body = json.decode(response.body);
        if (body['success'] == true && body['data'] is List) {
          final List<dynamic> data = body['data'];
          // Aseguramos usar el fromJson del modelo importado de Monitor
          return data.map((json) => CriterioLimpieza.fromJson(json)).toList();
        } else {
          throw Exception(body['message'] ?? 'Respuesta inesperada al obtener criterios');
        }
      } else {
        throw Exception('Error del servidor [${response.statusCode}] al obtener criterios');
      }
    } catch (e) {
       print("Error en obtenerCriterios: $e");
      throw Exception('No se pudieron obtener los criterios: $e');
    }
  }

  Future<Map<String, dynamic>> registrarLimpieza({
    required int idCuarto,
    required String evaluadoPorMatricula,
    required List<CriterioLimpieza> criterios, 
    required int ordenGeneral,
    required int disciplina,
    String? observaciones, 
  }) async {
    final url = Uri.parse("$_baseUrl/registrar");
    final body = json.encode({
      'idCuarto': idCuarto,
      'evaluadoPor': evaluadoPorMatricula, 
      'detallesMatutinos': criterios.map((c) => {
        'idCriterio': c.idCriterio,
        'calificacion': c.calificacion 
      }).toList(),
      'ordenGeneral': ordenGeneral,
      'disciplina': disciplina,
      'observaciones': observaciones ?? '', 
    });

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'}, 
        body: body,
      ).timeout(const Duration(seconds: 20)); 

      final Map<String, dynamic> responseBody = json.decode(response.body);

      if (response.statusCode == 201 && responseBody['success'] == true) {
        return responseBody; 
      } else {
        throw Exception(responseBody['message'] ?? 'Error desconocido al registrar la limpieza');
      }
    } catch (e) {
       print("Error en registrarLimpieza: $e");
      throw Exception('No se pudo registrar la limpieza: $e');
    }
  }

  Future<List<CuartoParaEvaluar>> obtenerCuartosConCalificacion() async {
    final url = Uri.parse("$_baseUrl/cuartos-con-calificacion");
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final Map<String, dynamic> body = json.decode(response.body);
        if (body['success'] == true && body['data'] is List) {
          final List<dynamic> data = body['data'];
          return data.map((json) => CuartoParaEvaluar.fromJson(json)).toList();
        } else {
          throw Exception(body['message'] ?? 'Error al obtener lista de cuartos API');
        }
      } else {
        throw Exception('Error del servidor [${response.statusCode}] al obtener cuartos');
      }
    } catch (e) {
       print("Error en obtenerCuartosConCalificacion: $e");
      throw Exception('No se pudo obtener la lista de cuartos: $e');
    }
  }
}

