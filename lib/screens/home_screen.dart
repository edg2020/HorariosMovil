import 'package:flutter/material.dart';

import 'package:horariosmovil/screens/calendario.dart';
import 'package:horariosmovil/screens/profile.dart';
import 'package:horariosmovil/screens/solicitudes_screen.dart';
import 'package:horariosmovil/services/api_auth.dart';
import 'package:horariosmovil/theme/colors.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;
  int _solicitudesTick = 0;

  // Cerrar sesión
  void _logout() async {
    await ApiAuth.logout();
  }

  @override
  Widget build(BuildContext context) {
    final titles = [
      'Calendario',
      'Solicitudes',
      'Mi perfil',
    ];

    return Scaffold(
      backgroundColor: AppColors.bg,

      // APP BAR
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(titles[_index]),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),

      // CONTENIDO PRINCIPAL
      body: IndexedStack(
        index: _index,
        children: [
          CalendarioScreen(
            onSolicitudCreada: () {
              setState(() {
                _solicitudesTick++;
                _index = 1;
              });
            },
          ),
          KeyedSubtree(
            key: ValueKey(_solicitudesTick),
            child: const SolicitudesScreen(),
          ),
          const ProfileScreen(
            embedded: true,
          ),
        ],
      ),

      // NAVEGACIÓN INFERIOR
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) {
          setState(() {
            if (i == 1) {
              _solicitudesTick++;
            }

            _index = i;
          });
        },
        selectedItemColor: AppColors.blue,
        unselectedItemColor: AppColors.muted,
        backgroundColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: 'Solicitudes',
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
