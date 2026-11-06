import 'package:flutter/material.dart';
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
      initialRoute: '/',
      routes: {
        '/': (context) => LoginScreen(),
        '/calendario': (context) => CalendarioScreen()
        home: const SplashScreen()
        '/home': (context) => const HomeScreen()

      }
    );
  }
}