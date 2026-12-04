import 'package:flutter/material.dart';
import 'package:horariosmovil/screens/calendario.dart';
import 'package:horariosmovil/screens/profile.dart';
import 'package:horariosmovil/models/solicitud.dart';
import 'package:horariosmovil/services/api_solicitud.dart';
import 'package:horariosmovil/theme/colors.dart';

class ProfesorHomeScreen extends StatefulWidget {
  const ProfesorHomeScreen({Key? key}) : super(key: key);

  @override
  State<ProfesorHomeScreen> createState() => _ProfesorHomeScreenState();
}

class _ProfesorHomeScreenState extends State<ProfesorHomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final titles = ['Calendario', 'Solicitud', 'Perfil'];

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(titles[_index]),
      ),
      body: IndexedStack(
        index: _index,
        children: const [
          CalendarioScreen(),
          _SolicitudTab(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) {
          setState(() {
            _index = i;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Calendario',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment),
            label: 'Solicitud',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}

class _SolicitudTab extends StatefulWidget {
  const _SolicitudTab({Key? key}) : super(key: key);

  @override
  State<_SolicitudTab> createState() => _SolicitudTabState();
}

class _SolicitudTabState extends State<_SolicitudTab> {
  final TextEditingController _motivo = TextEditingController();

  late Future<List<Solicitud>> _solicitudesFuture;

  final List<DateTime> _fechasSeleccionadas = [];

  bool _enviando = false;

  final int _idCurso = 1;

  @override
  void initState() {
    super.initState();
    _loadSolicitudes();
  }

  @override
  void dispose() {
    _motivo.dispose();
    super.dispose();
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

  Future<void> _seleccionarFecha() async {
    final hoy = DateTime.now();

    final fecha = await showDatePicker(
      context: context,
      initialDate: DateTime(hoy.year, hoy.month, hoy.day),
      firstDate: DateTime(hoy.year, hoy.month, hoy.day),
      lastDate: DateTime(hoy.year + 1, hoy.month, hoy.day),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.blue,
            ),
          ),
          child: child!,
        );
      },
    );

    if (fecha != null) {
      final fechaNormalizada = DateTime(
        fecha.year,
        fecha.month,
        fecha.day,
      );

      final existe = _fechasSeleccionadas.any(
        (f) =>
            f.year == fechaNormalizada.year &&
            f.month == fechaNormalizada.month &&
            f.day == fechaNormalizada.day,
      );

      if (!existe) {
        setState(() {
          _fechasSeleccionadas.add(fechaNormalizada);
          _fechasSeleccionadas.sort();
        });
      }
    }
  }

  void _eliminarFecha(DateTime fecha) {
    setState(() {
      _fechasSeleccionadas.remove(fecha);
    });
  }

  Future<void> _mostrar(String titulo, String texto) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(titulo),
        content: SingleChildScrollView(child: SelectableText(texto)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Future<void> _crear() async {
    if (_enviando) return;
    FocusScope.of(context).unfocus();

    final motivo = _motivo.text.trim();
    if (_fechasSeleccionadas.isEmpty || motivo.isEmpty) {
      await _mostrar('Faltan datos', 'Añade al menos una fecha y un motivo.');
      return;
    }

    setState(() => _enviando = true);

    try {
      final res = await ApiSolicitud.enviarSolicitud(
        _idCurso,
        List<DateTime>.of(_fechasSeleccionadas),
        motivo,
      ).timeout(const Duration(seconds: 15));

      if (!mounted) return;

      if (res.status) {
        _motivo.clear();
        setState(() {
          _fechasSeleccionadas.clear();
          _loadSolicitudes();
        });
      }

      await _mostrar(
        res.status ? 'Solicitud enviada' : 'Rechazada por el servidor',
        '${res.mensaje}',
      );
    } catch (e, st) {
      debugPrint('ERROR AL ENVIAR: $e\n$st');
      if (mounted) await _mostrar('Error al enviar', '$e');
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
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
    return RefreshIndicator(
      onRefresh: _refreshSolicitudes,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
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
                const Text(
                  'Nueva solicitud',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _motivo,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Motivo de la solicitud',
                    hintText: 'Ej. Día moscoso, asuntos propios...',
                    filled: true,
                    fillColor: AppColors.bg,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Fechas solicitadas',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _enviando ? null : _seleccionarFecha,
                  icon: const Icon(Icons.calendar_month),
                  label: const Text('Seleccionar fecha'),
                ),
                const SizedBox(height: 8),
                if (_fechasSeleccionadas.isEmpty)
                  const Text(
                    'No has seleccionado ninguna fecha',
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: 13,
                    ),
                  ),
                ..._fechasSeleccionadas.map(
                  (fecha) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.event,
                      color: AppColors.blue,
                    ),
                    title: Text(_formatDate(fecha)),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.close,
                        color: Colors.red,
                      ),
                      onPressed: _enviando ? null : () => _eliminarFecha(fecha),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _enviando ? null : _crear,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.blue,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(_enviando ? 'Enviando...' : 'Enviar solicitud'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Mis solicitudes',
            style: TextStyle(
              color: AppColors.navy,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          FutureBuilder<List<Solicitud>>(
            future: _solicitudesFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.blue,
                    ),
                  ),
                );
              }

              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    children: [
                      const Text(
                        'Error al cargar las solicitudes',
                      ),
                      TextButton(
                        onPressed: _refreshSolicitudes,
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                );
              }

              final solicitudes = snapshot.data ?? [];

              if (solicitudes.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(
                    child: Text(
                      'Todavía no tienes solicitudes',
                      style: TextStyle(
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                );
              }

              return Column(
                children: solicitudes.map((s) {
                  final statusColor = _getStatusColor(s.estado);

                  return Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.border,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Solicitud',
                              style: TextStyle(
                                color: AppColors.navy,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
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
                        const SizedBox(height: 10),
                        Text(
                          'Motivo: ${s.motivo}',
                          style: const TextStyle(
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.calendar_month_outlined,
                              color: AppColors.blue,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Fechas: ${s.fechas.map(_formatDate).join(', ')}',
                                style: const TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Fecha de solicitud: ${_formatDate(s.fecha_solicitud)}',
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
