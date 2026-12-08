import 'package:flutter/material.dart';

import 'presentation/pantalla_splash.dart';
import 'presentation/tema.dart';

void main() => runApp(const EstacionamientoApp());

class EstacionamientoApp extends StatelessWidget {
  const EstacionamientoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Estacionamiento',
      debugShowCheckedModeBanner: false,
      theme: temaEstacionamiento(),
      home: const PantallaSplash(),
    );
  }
}
