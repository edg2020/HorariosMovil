import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class AppColors {
static const navy = Color(0xFF0B1B3F);
  static const blue = Color(0xFF0B63CE);
  static const yellow = Color(0xFFFFD000);
  static const bg = Color(0xFFF5F7FA);
  static const border = Color(0xFFD9DFE8);
  static const muted = Color(0xFF6B7280);
  static const weekendBg = Color(0xFFF1F4F8);
  static const fillerBg = Color(0xFFDDE3EC);
  static const disabledText = Color(0xFFB8C0CC);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Marcos Zaragoza',
      theme: ThemeData(
        useMaterial13: true,
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.blue),
        
      ),

      ),
    );
  }
}