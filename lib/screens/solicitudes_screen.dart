import 'package:flutter/material.dart';
import 'package:horariosmovil/services/local_backend.dart';
import 'package:horariosmovil/theme/colors.dart';

class SolicitudesScreen extends StatelessWidget {
  const SolicitudesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final items = LocalBackend.instance.misSolicitudes();

    if (items.isEmpty) {
      return const Center(child: Text('No tienes solicitudes'));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final s = items[i];
        final diasText = s.fechas.map((d) => '${d.day}/${d.month}/${d.year}').join(', ');

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.motivo,
                style: const TextStyle(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                diasText,
                style: const TextStyle(color: AppColors.muted, fontSize: 13),
              ),
              const SizedBox(height: 6),
              Text(
                'Estado: ${s.estado}',
                style: const TextStyle(
                  color: AppColors.blue,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}