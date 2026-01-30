import 'package:flutter/material.dart';
import '../../loginScreen.dart';
import 'registerScreen.dart';
import 'homeScreen.dart';
void main() {
  runApp(VeriCycle());
}

class VeriCycle extends StatelessWidget {
  const VeriCycle({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Vericycle",
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/home': (context) => const HomeScreen(),
      },
    );
  }
}