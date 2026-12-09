import 'dart:async';

import 'package:flutter/material.dart';

import 'pantalla_estacionamiento.dart';
import 'tema.dart';

class PantallaSplash extends StatefulWidget {
  const PantallaSplash({super.key});

  @override
  State<PantallaSplash> createState() => _PantallaSplashState();
}

class _PantallaSplashState extends State<PantallaSplash> {
  Timer? _espera;

  @override
  void initState() {
    super.initState();
    _espera = Timer(const Duration(seconds: 3), () {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, _, _) => const PantallaEstacionamiento(),
          transitionsBuilder: (_, animacion, _, pantalla) =>
              FadeTransition(opacity: animacion, child: pantalla),
        ),
      );
    });
  }

  @override
  void dispose() {
    _espera?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: azul,
      body: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 1400),
          curve: Curves.easeOutBack,
          builder: (context, valor, hijo) => Opacity(
            opacity: valor.clamp(0.0, 1.0),
            child: Transform.scale(scale: valor, child: hijo),
          ),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 64,
                backgroundColor: ambar,
                child: Icon(Icons.local_parking, size: 80, color: azul),
              ),
              SizedBox(height: 28),
              Text(
                'Estacionamiento',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Tu auto en buen lugar',
                style: TextStyle(color: Colors.white70),
              ),
              SizedBox(height: 40),
              SizedBox(
                width: 120,
                child: LinearProgressIndicator(
                  color: ambar,
                  backgroundColor: Colors.white24,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
