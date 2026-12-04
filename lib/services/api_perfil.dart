import 'dart:convert';

import 'package:horariosmovil/models/perfil.dart';
import 'package:horariosmovil/services/api_client.dart';

class ApiPerfil {
  static Future<Perfil> getPerfil() async {
    try {
      final res = await ApiClient.get("/api/profesor/perfil");

      if (res.statusCode != 200) {
        throw Exception("Error al obtener el perfil");
      }

      final Map<String, dynamic> decoded = jsonDecode(res.body);
      final perfil = Perfil.fromJson(decoded['user']);

      return perfil;
    } catch (e) {
      print("Error obteniendo perfil: $e");
      throw e;
    }
  }
}
