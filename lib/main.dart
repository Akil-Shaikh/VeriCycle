import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import 'retailer_screen.dart';
import 'service_screen.dart';
import 'consumer_screen.dart';

// --- TECH THEME CONSTANTS ---
const Color cyberCyan = Color(0xFF06B6D4);
const Color cyberIndigo = Color(0xFF4F46E5);
const Color deepSpace = Color(0xFF0F172A); // The dark blockchain background

// CHANGED: Default is now ThemeMode.dark so you get the Cyber vibe immediately!
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.dark);

void main() {
  runApp(const VeriCycleApp());
}

class VeriCycleApp extends StatelessWidget {
  const VeriCycleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, mode, __) {
        return MaterialApp(
          title: 'VeriCycle Blockchain',
          debugShowCheckedModeBanner: false,
          
          // --- LIGHT MODE (Just in case they toggle it) ---
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: cyberCyan, brightness: Brightness.light),
            scaffoldBackgroundColor: const Color(0xFFF8FAFC),
            useMaterial3: true,
            fontFamily: 'Roboto', // Default font, we use monospace for hashes in the screens
          ),
          
          // --- DARK CYBER MODE (The Default) ---
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: cyberCyan, 
              brightness: Brightness.dark,
              primary: cyberCyan,
              secondary: cyberIndigo,
              surface: const Color(0xFF1E293B), // Card colors
            ),
            scaffoldBackgroundColor: deepSpace, // Forces the deep space background globally
            useMaterial3: true,
          ),
          
          themeMode: mode, // Uses the ValueNotifier (Defaults to Dark now)
          
          initialRoute: '/login',
          routes: {
            '/login': (context) => const LoginScreen(),
            '/register': (context) => const RegisterScreen(),
            '/retailer': (context) => const RetailerScreen(),
            '/service': (context) => const ServiceScreen(),
            '/consumer': (context) => const ConsumerScreen(),
          },
        );
      },
    );
  }
}