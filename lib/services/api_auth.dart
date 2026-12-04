import 'dart:convert';

import 'package:horariosmovil/models/login_response.dart';
import 'package:horariosmovil/services/api_client.dart';

class ApiAuth {
  static Future<LoginResponse> login(String username, String password) async {
    try {
      final res = await ApiClient.post(
          "/api/auth/login", {"username": username, "password": password});

      final dynamic decoded = jsonDecode(res.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception("Invalid server response");
      }

      final loginResponse = LoginResponse.fromJson(decoded);

      if (res.statusCode == 200) {
        if (loginResponse.status == true) {
          final token = loginResponse.token;
          if (token == null || token.isEmpty) {
            throw Exception("Token is missing from response");
          }

          return LoginResponse(
              status: true, mensaje: loginResponse.mensaje, token: token);
        } else {
          return LoginResponse(status: false, mensaje: loginResponse.mensaje);
        }
      } else {
        return LoginResponse(status: false, mensaje: loginResponse.mensaje);
      }
    } catch (e) {
      return LoginResponse(status: false, mensaje: e.toString());
    }
  }

  static Future<bool> logout() async {
    try {
      await ApiClient.post("/api/auth/logout", {});
      return true;
    } catch (e) {
      return false;
    }
  }
}
