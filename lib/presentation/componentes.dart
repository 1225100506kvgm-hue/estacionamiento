import 'package:flutter/material.dart';

import '../logica/estado_lugar.dart';
import '../logica/servicio_estacionamiento.dart';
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

const asfalto = Color(0xFF3A3D45);

/// Plano del estacionamiento visto desde arriba: filas de cajones
/// pintados y carriles para circular.
class Plano extends StatelessWidget {
  final ServicioEstacionamiento servicio;
  final ValueChanged<String> alTocar;

  const Plano({super.key, required this.servicio, required this.alTocar});

  @override
  Widget build(BuildContext context) {
    const porFila = ServicioEstacionamiento.lugaresPorFila;
    final filas = [
      for (var i = 0; i < servicio.lugares.length; i += porFila)
        servicio.lugares.skip(i).take(porFila).toList(),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: asfalto,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          for (var i = 0; i < filas.length; i++) ...[
            // Las filas van en parejas, espalda con espalda
            if (i.isOdd) const _Carril(),
            if (i.isEven && i > 0)
              const Divider(height: 4, thickness: 4, color: ambar),
            Row(
              children: [
                for (final codigo in filas[i])
                  Expanded(child: _cajon(codigo)),
              ],
            ),
          ],
          const SizedBox(height: 10),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.arrow_upward, color: ambar, size: 18),
              SizedBox(width: 6),
              Text(
                'ENTRADA / SALIDA',
                style: TextStyle(color: ambar, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cajon(String codigo) {
    final estado = servicio.estadoDe(codigo);
    final auto = servicio.autoEn(codigo);
    final (icono, color, texto) = switch (estado) {
      EstadoLugar.disponible => (
          Icons.local_parking,
          Colors.greenAccent,
          'Libre',
        ),
      EstadoLugar.ocupado => (Icons.directions_car, ambar, auto!.placa),
      EstadoLugar.noDisponible => (Icons.block, Colors.redAccent, 'Cerrado'),
    };

    return GestureDetector(
      onTap: () => alTocar(codigo),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: 92,
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
        decoration: BoxDecoration(
          color: estado == EstadoLugar.noDisponible
              ? const Color(0xFF5A3A3E)
              : asfalto,
          border: const Border.symmetric(
            vertical: BorderSide(color: Colors.white70, width: 1),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              codigo,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            Icon(icono, color: color, size: 32),
            FittedBox(
              child: Text(texto, style: TextStyle(color: color, fontSize: 11)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Carril con la línea punteada del piso.
class _Carril extends StatelessWidget {
  const _Carril();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          for (var i = 0; i < 9; i++)
            Expanded(
              child: i.isEven
                  ? Container(
                      height: 3,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      color: Colors.white38,
                    )
                  : const Icon(
                      Icons.chevron_right,
                      color: Colors.white38,
                      size: 18,
                    ),
            ),
        ],
      ),
    );
  }
}
