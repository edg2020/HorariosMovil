import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  static const storage = FlutterSecureStorage();
  static const token_name = "token";

  static Future<void> saveToken(String token) async {
    await storage.write(key: token_name, value: token);
  }

  static Future<String?> getToken() async {
    return await storage.read(key: token_name);
  }

  static Future<void> removeToken() async {
    await storage.delete(key: token_name);
  }
}
