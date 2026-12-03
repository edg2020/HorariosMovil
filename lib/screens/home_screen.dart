import 'package:flutter/material.dart';
import 'package:horariosmovil/screens/calendario.dart';
import 'package:horariosmovil/screens/profile.dart';
import 'package:horariosmovil/screens/solicitudes_screen.dart';
import 'package:horariosmovil/services/local_backend.dart';
import 'package:horariosmovil/theme/colors.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;
  int _solicitudesTick = 0;

  @override
  Widget build(BuildContext context) {
    final titles = ['Inicio', 'Solicitudes', 'Perfil'];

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
        children: [
          CalendarioScreen(
            onSolicitudCreada: () => setState(() {
              _solicitudesTick++;
              _index = 1;
            }),
          ),
          KeyedSubtree(
            key: ValueKey(_solicitudesTick),
            child: const SolicitudesScreen(),
          ),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() {
          if (i == 1) _solicitudesTick++;
          _index = i;
        }),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'Solicitudes'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}