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
      status: json['status'] as bool,
      mensaje: json['mensaje'] as String,
      token: json['status'] == true ? json['token'] as String? : null,
    );
  }
}
