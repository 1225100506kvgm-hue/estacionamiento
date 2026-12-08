import 'package:flutter/material.dart';

import '../logica/resultado_salida.dart';
import '../logica/servicio_estacionamiento.dart';
import '../modelos/auto.dart';
import 'componentes.dart';
import 'tema.dart';

/// Perfil de encargado: ve los cajones, cobra salidas y ve el corte.
class PantallaEncargado extends StatefulWidget {
  final ServicioEstacionamiento servicio;

  const PantallaEncargado({super.key, required this.servicio});

  @override
  State<PantallaEncargado> createState() => _PantallaEncargadoState();
}

class _PantallaEncargadoState extends State<PantallaEncargado> {
  void _avisar(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(texto), behavior: SnackBarBehavior.floating),
      );
  }

  /// Panel de abajo para elegir la hora de salida y cobrar.
  void _cobrar(Auto auto) {
    var salida = horaDeAhora(auto.entrada, ServicioEstacionamiento.cierre);
    // El selector va en pasos de 15 contando desde la entrada
    salida = auto.entrada + (salida - auto.entrada) ~/ 15 * 15;
    var perdido = false;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (hoja) => StatefulBuilder(
        builder: (hoja, actualizar) {
          final total =
              widget.servicio.calcularCobro(auto.entrada, salida) +
                  (perdido ? 100 : 0);
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    auto.placa,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Entró a las ${formatoHora(auto.entrada)}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: textoSuave),
                  ),
                  const SizedBox(height: 12),
                  SelectorHora(
                    etiqueta: 'Hora de salida',
                    valor: salida,
                    desde: auto.entrada,
                    hasta: ServicioEstacionamiento.cierre,
                    alCambiar: (m) => actualizar(() => salida = m),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Perdió el boleto (+\$100)'),
                    value: perdido,
                    onChanged: (v) => actualizar(() => perdido = v),
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: () {
                      Navigator.pop(hoja);
                      final cobro = widget.servicio.registrarSalida(
                        auto.placa,
                        salida,
                        boletoPerdido: perdido,
                      );
                      setState(() {});
                      _avisar(switch (cobro.resultado) {
                        ResultadoSalida.cobrada =>
                          'Cobrado \$${cobro.total}',
                        ResultadoSalida.noEncontrado => 'Ese auto no está',
                        ResultadoSalida.horaInvalida =>
                          'La hora es anterior a la entrada',
                      });
                    },
                    child: Text('Cobrar \$$total'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _corte() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFF3949AB), azul],
        ),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Corte del día',
                style: TextStyle(color: Colors.white70),
              ),
              TweenAnimationBuilder<double>(
                tween: Tween(end: widget.servicio.corteDelDia.toDouble()),
                duration: const Duration(milliseconds: 600),
                builder: (context, valor, _) => Text(
                  '\$${valor.round()}',
                  style: const TextStyle(
                    fontSize: 40,
                    color: ambar,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            '${widget.servicio.autos.length} de ${widget.servicio.capacidad}\n'
            'ocupados',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final autos = widget.servicio.autos;
    return Scaffold(
      appBar: AppBar(title: const Text('Encargado')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _corte(),
          const SizedBox(height: 24),
          const Text(
            'Cajones',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            autos.isEmpty
                ? 'No hay autos adentro'
                : 'Toca un auto para cobrar su salida',
            style: const TextStyle(color: textoSuave),
          ),
          const SizedBox(height: 12),
          Cajones(servicio: widget.servicio, alTocar: _cobrar),
        ],
      ),
    );
  }
}
