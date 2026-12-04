import 'package:horariosmovil/models/solicitud.dart';

class SolicitudResponse {
  final bool status;
  final String mensaje;
  final List<Solicitud>? solicitudes;

  SolicitudResponse({
    required this.status,
    required this.mensaje,
    this.solicitudes,
  });

  factory SolicitudResponse.fromJson(Map<String, dynamic> json) {
    return SolicitudResponse(
      status: json['status'],
      mensaje: json['mensaje'],
      solicitudes: json['solicitudes'] != null
          ? (json['solicitudes'] as List)
              .map((item) => Solicitud.fromJson(item))
              .toList()
          : null,
    );
  }
}
