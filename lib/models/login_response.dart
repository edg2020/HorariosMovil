class LoginResponse {
  final bool status;
  final String mensaje;
  final String? token;

  LoginResponse({
    required this.status,
    required this.mensaje,
    this.token,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      status: json['status'] == true,
      mensaje: (json['mensaje'] ?? '').toString(),
      token: json['token']?.toString(),
    );
  }
}
