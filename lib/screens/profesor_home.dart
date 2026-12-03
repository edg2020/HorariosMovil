import 'package:flutter/material.dart';
import 'package:horariosmovil/screens/calendario.dart';
import 'package:horariosmovil/screens/profile.dart';
import 'package:horariosmovil/services/local_backend.dart';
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
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              LocalBackend.instance.logout();
              Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
            },
          ),
        ],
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
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Calendario'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Solicitud'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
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
  final _motivo = TextEditingController();

  @override
  void dispose() {
    _motivo.dispose();
    super.dispose();
  }

  void _crear() {
    final res = LocalBackend.instance.crearSolicitud(
      fechas: [DateTime.now()],
      motivo: _motivo.text.trim().isEmpty ? 'Día moscoso' : _motivo.text.trim(),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(res['message'].toString())),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final solicitudes = LocalBackend.instance.misSolicitudes();
    final solicitud = solicitudes.isNotEmpty ? solicitudes.last : null;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (solicitud != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Estado: ${solicitud.estado}',
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text('Motivo: ${solicitud.motivo}'),
                  Text('Días incluidos: ${solicitud.fechas.length}'),
                ],
              ),
            )
          else ...[
            TextField(
              controller: _motivo,
              decoration: const InputDecoration(
                labelText: 'Motivo de la solicitud',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _crear,
                child: const Text('Enviar solicitud'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}