import 'package:flutter/material.dart';
import 'package:horariosmovil/models/solicitud.dart';
import 'package:horariosmovil/services/api_solicitud.dart';
import 'package:horariosmovil/theme/colors.dart';

class SolicitudesScreen extends StatefulWidget {
  const SolicitudesScreen({Key? key}) : super(key: key);

  @override
  State<SolicitudesScreen> createState() => _SolicitudesScreenState();
}

class _SolicitudesScreenState extends State<SolicitudesScreen> {
  late Future<List<Solicitud>> _solicitudesFuture;

  @override
  void initState() {
    super.initState();
    _loadSolicitudes();
  }

  void _loadSolicitudes() {
    _solicitudesFuture = ApiSolicitud.getSolicitudes();
  }

  Future<void> _refreshSolicitudes() async {
    final future = ApiSolicitud.getSolicitudes();

    setState(() {
      _solicitudesFuture = future;
    });

    await future;
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Color _getStatusColor(String estado) {
    switch (estado.toLowerCase()) {
      case 'aprobada':
      case 'aprobado':
        return Colors.green;

      case 'rechazada':
      case 'rechazado':
        return Colors.red;

      case 'pendiente':
        return Colors.orange;

      default:
        return AppColors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Solicitud>>(
      future: _solicitudesFuture,
      builder: (context, snapshot) {
        // CARGANDO
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.blue,
            ),
          );
        }

        // ERROR
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 50,
                  color: Colors.red,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Error al cargar las solicitudes',
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _refreshSolicitudes,
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }

        final items = snapshot.data ?? [];

        // SIN SOLICITUDES
        if (items.isEmpty) {
          return RefreshIndicator(
            onRefresh: _refreshSolicitudes,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 250),
                Center(
                  child: Text(
                    'El profesor no tiene solicitudes',
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          );
        }

        // LISTA DE SOLICITUDES
        return RefreshIndicator(
          onRefresh: _refreshSolicitudes,
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final s = items[index];

              final diasText = s.fechas.map(_formatDate).join(', ');

              final statusColor = _getStatusColor(s.estado);

              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.border,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // MOTIVO Y ESTADO
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            s.motivo,
                            style: const TextStyle(
                              color: AppColors.navy,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            s.estado,
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // FECHAS SOLICITADAS
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.calendar_month_outlined,
                          color: AppColors.blue,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Fechas solicitadas',
                                style: TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                diasText,
                                style: const TextStyle(
                                  color: AppColors.navy,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // FECHA DE SOLICITUD
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time,
                          color: AppColors.muted,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Fecha de solicitud: ',
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            _formatDate(s.fecha_solicitud),
                            style: const TextStyle(
                              color: AppColors.navy,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
