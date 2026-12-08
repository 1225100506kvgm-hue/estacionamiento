import 'package:flutter/material.dart';

const azul = Color(0xFF1F2A6B);
const ambar = Color(0xFFFFB300);
const fondo = Color(0xFFF3F4FA);
const textoSuave = Color(0xFF6B6F85);

ThemeData temaEstacionamiento() {
  final colores = ColorScheme.fromSeed(seedColor: azul)
      .copyWith(primary: azul, onPrimary: Colors.white, surface: fondo);

  return ThemeData(
    useMaterial3: true,
    colorScheme: colores,
    scaffoldBackgroundColor: fondo,
    appBarTheme: const AppBarTheme(
      backgroundColor: fondo,
      surfaceTintColor: Colors.transparent,
      centerTitle: true,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    ),
  );
}

/// Tarjeta blanca redondeada que se usa en todas las pantallas.
BoxDecoration caja() => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      boxShadow: const [
        BoxShadow(
          color: Color(0x14000000),
          blurRadius: 12,
          offset: Offset(0, 4),
        ),
      ],
    );
