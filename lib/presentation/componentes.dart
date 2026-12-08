import 'package:flutter/material.dart';

import '../logica/servicio_estacionamiento.dart';
import '../modelos/auto.dart';
import 'tema.dart';

String formatoHora(int minutos) {
  final h = (minutos ~/ 60).toString().padLeft(2, '0');
  final m = (minutos % 60).toString().padLeft(2, '0');
  return '$h:$m';
}

/// La hora del equipo, en bloques de 15 minutos y dentro del rango.
int horaDeAhora(int desde, int hasta) {
  final ahora = DateTime.now();
  final minutos = (ahora.hour * 60 + ahora.minute) ~/ 15 * 15;
  return minutos.clamp(desde, hasta);
}

class SelectorHora extends StatelessWidget {
  final String etiqueta;
  final int valor;
  final int desde;
  final int hasta;
  final ValueChanged<int> alCambiar;

  const SelectorHora({
    super.key,
    required this.etiqueta,
    required this.valor,
    required this.desde,
    required this.hasta,
    required this.alCambiar,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.schedule, color: azul),
        const SizedBox(width: 8),
        Text(etiqueta),
        const Spacer(),
        DropdownButton<int>(
          value: valor,
          items: [
            for (var m = desde; m <= hasta; m += 15)
              DropdownMenuItem(value: m, child: Text(formatoHora(m))),
          ],
          onChanged: (m) => alCambiar(m!),
        ),
      ],
    );
  }
}

/// Dibujo de los cajones: los ocupados muestran la placa.
class Cajones extends StatelessWidget {
  final ServicioEstacionamiento servicio;
  final ValueChanged<Auto>? alTocar;
  final bool mostrarPlacas;

  const Cajones({
    super.key,
    required this.servicio,
    this.alTocar,
    this.mostrarPlacas = true,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, limites) => Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (var i = 0; i < servicio.capacidad; i++)
            SizedBox(
              width: (limites.maxWidth - 20) / 3,
              height: 100,
              child: _cajon(
                i,
                i < servicio.autos.length ? servicio.autos[i] : null,
              ),
            ),
        ],
      ),
    );
  }

  Widget _cajon(int numero, Auto? auto) {
    final ocupado = auto != null;
    return GestureDetector(
      onTap: ocupado && alTocar != null ? () => alTocar!(auto) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        decoration: BoxDecoration(
          color: ocupado ? azul : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: ocupado ? azul : Colors.green,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              ocupado ? Icons.directions_car : Icons.local_parking,
              size: 34,
              color: ocupado ? ambar : Colors.green,
            ),
            const SizedBox(height: 4),
            Text(
              !ocupado
                  ? 'Libre'
                  : mostrarPlacas
                      ? auto.placa
                      : 'Ocupado',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: ocupado ? Colors.white : Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
