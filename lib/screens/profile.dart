import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:horariosmovil/services/api_client.dart';
import 'package:http/http.dart' as http;
import 'package:horariosmovil/screens/login.dart' show sessionCookie;
import 'package:horariosmovil/theme/colors.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = _cargarPerfil();
  }

  Future<Map<String, dynamic>> _cargarPerfil() async {
    final res = await ApiClient.get("/api/profesor/profile");

    print("PROFILE SCREEN HIT!");
    debugPrint(res.statusCode.toString());

    return jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Mi perfil'),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('${snapshot.error}'));
          }

          final data = snapshot.data!;
          final p = (data['profesor'] as Map<String, dynamic>?) ?? {};

          final usuario = (data['username'] ?? '').toString();
          final rol = (data['role'] ?? '').toString();
          final nombre = '${p['nombre'] ?? ''} ${p['apellidos'] ?? ''}'.trim();
          final email = (p['email'] ?? '').toString();
          final titulo = nombre.isNotEmpty ? nombre : usuario;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const SizedBox(height: 16),
                CircleAvatar(
                  radius: 48,
                  backgroundColor: AppColors.yellow,
                  child: Text(
                    titulo.isNotEmpty ? titulo[0].toUpperCase() : '?',
                    style: const TextStyle(
                      color: AppColors.blue,
                      fontWeight: FontWeight.w900,
                      fontSize: 40,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  titulo,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Chip(
                  label: Text(rol),
                  backgroundColor: AppColors.blue.withOpacity(0.1),
                  labelStyle: const TextStyle(
                    color: AppColors.blue,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      _Fila(
                          icon: Icons.person_outline,
                          label: 'Usuario',
                          value: usuario),
                      _Fila(
                          icon: Icons.email_outlined,
                          label: 'Email',
                          value: email,
                          ultima: true),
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

class _Fila extends StatelessWidget {
  const _Fila({
    Key? key,
    required this.icon,
    required this.label,
    required this.value,
    this.ultima = false,
  }) : super(key: key);

  final IconData icon;
  final String label;
  final String value;
  final bool ultima;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        border: ultima
            ? null
            : const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.blue, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style:
                        const TextStyle(color: AppColors.muted, fontSize: 12)),
                const SizedBox(height: 2),
                Text(value.isEmpty ? '—' : value,
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
