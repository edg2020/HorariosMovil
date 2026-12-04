<<<<<<< HEAD
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:horariosmovil/theme/colors.dart';
import 'package:horariosmovil/services/api_client.dart';

class User {
  final String username;
  final String role;

  const User({
    required this.username,
    required this.role,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      username: (json['username'] ?? '').toString(),
      role: (json['role'] ?? json['rol'] ?? '').toString(),
    );
  }

  String get displayName => username;

  String get initial => username.isNotEmpty ? username[0].toUpperCase() : '?';
}
=======
import 'package:flutter/material.dart';
import 'package:horariosmovil/screens/calendario.dart';
import 'package:horariosmovil/screens/profile.dart';
import 'package:horariosmovil/screens/solicitudes_screen.dart';
import 'package:horariosmovil/services/local_backend.dart';
import 'package:horariosmovil/theme/colors.dart';
>>>>>>> 0c4fda1c742049a1c2a81781308cddac8b9d891e

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
<<<<<<< HEAD
  late Future<User> _future;

  @override
  void initState() {
    super.initState();
    _future = _fetchProfile();
  }

  // Obtener perfil del usuario autenticado
  Future<User> _fetchProfile() async {
    final response = await ApiClient.get('/api/usuario/profile');

    final decoded = jsonDecode(
      utf8.decode(response.bodyBytes),
    );

    if (response.statusCode != 200) {
      throw Exception(
        decoded is Map
            ? decoded['mensaje'] ?? 'Error ${response.statusCode}'
            : 'Error ${response.statusCode}',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Respuesta del servidor no válida');
    }

    if (decoded['status'] != true) {
      throw Exception(
        decoded['mensaje'] ?? 'No se pudo obtener el perfil',
      );
    }

    if (decoded['user'] == null || decoded['user'] is! Map) {
      throw Exception('El servidor no ha devuelto el usuario');
    }

    final userJson = Map<String, dynamic>.from(decoded['user']);

    return User.fromJson(userJson);
  }

  // Actualizar perfil
  Future<void> _refresh() async {
    setState(() {
      _future = _fetchProfile();
    });

    await _future;
  }
=======
  int _index = 0;
  int _solicitudesTick = 0;
>>>>>>> 0c4fda1c742049a1c2a81781308cddac8b9d891e

  // Cerrar sesión
  Future<void> _logout() async {
    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/',
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final titles = ['Inicio', 'Solicitudes', 'Perfil'];

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        elevation: 0,
<<<<<<< HEAD
        title: const Text('Mi perfil'),
        actions: [
          IconButton(
            tooltip: 'Calendario',
            icon: const Icon(Icons.calendar_today),
            onPressed: () {
              Navigator.pushNamed(context, '/calendario');
            },
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: FutureBuilder<User>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _refresh,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            );
          }

          final user = snapshot.data;

          if (user == null) {
            return const Center(
              child: Text('No se ha encontrado el perfil'),
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 30),

                // Avatar
                Center(
                  child: CircleAvatar(
                    radius: 48,
                    backgroundColor: AppColors.yellow,
                    child: Text(
                      user.initial,
                      style: const TextStyle(
                        color: AppColors.blue,
                        fontWeight: FontWeight.w900,
                        fontSize: 40,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Username
                Center(
                  child: Text(
                    user.username,
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // Role
                Center(
                  child: Chip(
                    label: Text(
                      user.role.isNotEmpty ? user.role : 'Sin rol',
                    ),
                    backgroundColor: AppColors.blue.withOpacity(0.1),
                    labelStyle: const TextStyle(
                      color: AppColors.blue,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // Información del usuario
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.border,
                    ),
                  ),
                  child: Column(
                    children: [
                      _InfoRow(
                        icon: Icons.person_outline,
                        label: 'Usuario',
                        value: user.username,
                      ),
                      _InfoRow(
                        icon: Icons.admin_panel_settings_outlined,
                        label: 'Rol',
                        value: user.role,
                        isLast: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// Fila de información
class _InfoRow extends StatelessWidget {
  const _InfoRow({
    Key? key,
    required this.icon,
    required this.label,
    required this.value,
    this.isLast = false,
  }) : super(key: key);

  final IconData icon;
  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(
                bottom: BorderSide(
                  color: AppColors.border,
                ),
              ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppColors.blue,
            size: 22,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value.isEmpty ? '—' : value,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
=======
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
>>>>>>> 0c4fda1c742049a1c2a81781308cddac8b9d891e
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
