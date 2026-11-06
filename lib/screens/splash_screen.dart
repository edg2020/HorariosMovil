import 'package:flutter/material.dart';
import 'login.dart';

class SplashScreen extends StatefulWidget {
    const SplashScreen({super.key});

    @override
    State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
    @override
    void initState() {
        super.initState();
        Future.delayed(const Duration(seconds: 3), () {
            Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
            );
        });
    }

    @override
    Widget build(BuildContext context) {
        return const Scaffold(
            backgroundColor : Colors.blue,
            body: Center(
                child: Column(
                    mainAxisAlignment: mainAxisAlignment.Center,
                    children: [
                        //logo
                        Icon(Icons.flutter_dash, size: 100, color: Colors.white),
                        SizedBox(height: 20),
                        Text(
                            'App',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: fontWeight.bold,
                            ),
                        ),
                        SizedBox(height: 20),
                        CircularProgressIndicator(color: Colors.white),
                   ],
                ),
            ),
        );
    }
}