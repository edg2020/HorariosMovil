class ApiConfig {
  static const String baseUrl = 'http://10.0.2.2:8080';

  static String? sessionCookie;
  static String? authToken;

  static Map<String, String> get headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (sessionCookie != null && sessionCookie!.isNotEmpty)
          'Cookie': sessionCookie!,
        if (authToken != null && authToken!.isNotEmpty)
          'Authorization': 'Bearer $authToken',
      };
}