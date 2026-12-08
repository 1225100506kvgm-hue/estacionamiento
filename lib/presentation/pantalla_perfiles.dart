import 'package:flutter/material.dart';

import '../logica/servicio_estacionamiento.dart';
import 'pantalla_encargado.dart';
import 'pantalla_estacionamiento.dart';
import 'tema.dart';

class PantallaPerfiles extends StatefulWidget {
  const PantallaPerfiles({super.key});

  @override
  State<PantallaPerfiles> createState() => _PantallaPerfilesState();
}

class _PantallaPerfilesState extends State<PantallaPerfiles> {
  // El mismo estacionamiento para los dos perfiles
  final _servicio = ServicioEstacionamiento();

  Widget _perfil(
    IconData icono,
    String titulo,
    String descripcion,
    Widget pantalla,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GestureDetector(
        onTap: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => pantalla)),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: caja(),
          child: Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: azul,
                child: Icon(icono, size: 32, color: ambar),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      descripcion,
                      style: const TextStyle(color: textoSuave),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 18, color: azul),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 32),
            const Icon(Icons.local_parking, size: 52, color: azul),
            const SizedBox(height: 16),
            const Text(
              'Bienvenido',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              '¿Cómo quieres entrar?',
              textAlign: TextAlign.center,
              style: TextStyle(color: textoSuave),
            ),
            const SizedBox(height: 36),
            _perfil(
              Icons.directions_car,
              'Conductor',
              'Busca lugar y ve tu boleto',
              PantallaConductor(servicio: _servicio),
            ),
            _perfil(
              Icons.badge,
              'Encargado',
              'Cobra salidas y ve el corte',
              PantallaEncargado(servicio: _servicio),
            ),
          ],
        ),
      ),
    );
  }
}
