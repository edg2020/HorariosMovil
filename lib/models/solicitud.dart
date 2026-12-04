class Solicitud {
  final int id;
  final DateTime fecha_solicitud;
  final List<DateTime> fechas;
  final String estado;
  final String motivo;

  Solicitud(
      {required this.id,
      required this.fecha_solicitud,
      required this.fechas,
      required this.estado,
      required this.motivo});

  factory Solicitud.fromJson(Map<String, dynamic> json) {
    return Solicitud(
        id: json['id'],
        fecha_solicitud: DateTime.parse(json['fecha_solicitud'] as String),
        fechas: (json['fechas'] as List)
            .map((fecha) => DateTime.parse(fecha))
            .toList(),
        estado: json['estado'],
        motivo: json['motivo']);
  }
}
