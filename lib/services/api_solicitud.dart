import 'dart:convert';

import 'package:horariosmovil/models/solicitud.dart';
import 'package:horariosmovil/services/api_client.dart';
import 'package:horariosmovil/models/solicitud_response.dart';

class ApiSolicitud {
  static Future<List<Solicitud>> getSolicitudes() async {
    try {
      final res = await ApiClient.get("/api/solicitud");

      if (res.statusCode != 200) {
        throw Exception("Error al obtener solicitudes");
      }

      final dynamic decoded = jsonDecode(res.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception("Respuesta del servidor inválida");
      }

      final response = SolicitudResponse.fromJson(decoded);

      if (!response.status) {
        throw Exception(response.mensaje);
      }

      return response.solicitudes ?? [];
    } catch (e) {
      print("Error obteniendo solicitudes: $e");
      return [];
    }
  }

  static Future<SolicitudResponse> enviarSolicitud(
    int idCurso,
    List<DateTime> fechas,
    String motivo,
  ) async {
    try {
      final res = await ApiClient.post(
        "/api/solicitud/crear",
        {
          "id_curso": idCurso,
          "fechas": fechas.map((fecha) {
            return "${fecha.year}-"
                "${fecha.month.toString().padLeft(2, '0')}-"
                "${fecha.day.toString().padLeft(2, '0')}";
          }).toList(),
          "motivo": motivo,
        },
      );

      if (res.statusCode != 200) {
        throw Exception(
          "El servidor respondió ${res.statusCode}"
          "${res.statusCode == 404 ? ' (el curso $idCurso no existe)' : ''}"
          "${res.body.isNotEmpty ? ': ${res.body}' : ''}",
        );
      }

      final dynamic decoded = jsonDecode(res.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception("Respuesta del servidor inválida");
      }

      return SolicitudResponse.fromJson(decoded);
    } catch (e) {
      print("Error creando solicitud: $e");
      rethrow;
    }
  }
}
