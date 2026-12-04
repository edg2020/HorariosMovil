import 'package:flutter/material.dart';
import 'package:horariosmovil/theme/colors.dart';
import 'package:horariosmovil/models/perfil.dart';
import 'package:horariosmovil/services/api_perfil.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    Key? key,
    this.embedded = false,
  }) : super(key: key);

  final bool embedded;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<Perfil> _perfilFuture;

  @override
  void initState() {
    super.initState();
    _cargarPerfil();
  }

  void _cargarPerfil() {
    _perfilFuture = ApiPerfil.getPerfil();
  }

  void _recargarPerfil() {
    setState(() {
      _cargarPerfil();
    });
  }

  @override
  Widget build(BuildContext context) {
    final content = FutureBuilder<Perfil>(
      future: _perfilFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  color: Colors.red,
                  size: 48,
                ),
                const SizedBox(height: 12),
                const Text(
                  'No se pudo cargar el perfil',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _recargarPerfil,
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: Text('No hay datos del perfil'),
          );
        }

        final Perfil user = snapshot.data!;

        final fullName = '${user.nombre} ${user.apellidos}'.trim();
        final titulo = fullName.isNotEmpty ? fullName : user.username;

        return RefreshIndicator(
          onRefresh: () async {
            _recargarPerfil();
            await _perfilFuture;
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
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
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 24),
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
                      _Fila(
                        icon: Icons.person_outline,
                        label: 'Usuario',
                        value: user.username,
                      ),
                      _Fila(
                        icon: Icons.badge_outlined,
                        label: 'DNI',
                        value: user.dni,
                      ),
                      _Fila(
                        icon: Icons.email_outlined,
                        label: 'Email',
                        value: user.email,
                      ),
                      _Fila(
                        icon: Icons.apartment_outlined,
                        label: 'Centro',
                        value: user.centro,
                        ultima: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (widget.embedded) {
      return content;
    }

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Mi perfil'),
      ),
      body: content,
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
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        border: ultima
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
          ),
        ],
      ),
    );
  }
}
