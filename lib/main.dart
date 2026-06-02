// lib/main.dart
import 'package:flutter/material.dart';
import 'package:ldrt/widgets/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lista de Doenças Relacionadas ao Trabalho - Buscador',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const SplashScreen(), // Usando a splash screen personalizada
      debugShowCheckedModeBanner: false, // Remove o banner de debug
    );
  }
}