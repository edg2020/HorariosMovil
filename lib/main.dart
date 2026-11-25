import 'package:flutter/material.dart';
import 'package:horariosmovil/screens/home_screen.dart';
import 'package:horariosmovil/screens/profile.dart';
import 'package:horariosmovil/screens/screens.dart';


void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      initialRoute: '/login',
      routes: {
        '/home': (context) => const HomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const SignUpScreen(),
        '/calendario': (context) => const CalendarioScreen(),
        '/profile': (context) => const ProfileScreen()
      }
    );
  }
}