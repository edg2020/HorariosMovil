class Perfil {
  final String username;
  final String dni;
  final String nombre;
  final String apellidos;
  final String email;
  final String centro;

  Perfil({
    required this.username,
    required this.dni,
    required this.nombre,
    required this.apellidos,
    required this.email,
    required this.centro,
  });

  factory Perfil.fromJson(Map<String, dynamic> json) {
    return Perfil(
      username: json['usuario']?['username']?.toString() ?? '',
      dni: json['dni']?.toString() ?? '',
      nombre: json['nombre']?.toString() ?? '',
      apellidos: json['apellidos']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      centro: json['centro']?.toString() ?? '',
    );
  }
}
