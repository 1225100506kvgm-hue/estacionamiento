import 'package:flutter/material.dart';

import '../logica/resultado_entrada.dart';
import '../logica/servicio_estacionamiento.dart';
import '../modelos/auto.dart';
import 'componentes.dart';
import 'tema.dart';

/// Perfil de conductor: ve los lugares, registra su entrada y su boleto.
class PantallaConductor extends StatefulWidget {
  final ServicioEstacionamiento servicio;

  const PantallaConductor({super.key, required this.servicio});

  @override
  State<PantallaConductor> createState() => _PantallaConductorState();
}

class _PantallaConductorState extends State<PantallaConductor> {
  static const _ultima = ServicioEstacionamiento.cierre - 15;

  final _placa = TextEditingController();
  int _entrada = horaDeAhora(ServicioEstacionamiento.apertura, _ultima);
  int _salida = horaDeAhora(ServicioEstacionamiento.apertura, _ultima);

  @override
  void dispose() {
    _placa.dispose();
    super.dispose();
  }

  void _avisar(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(texto), behavior: SnackBarBehavior.floating),
      );
  }

  /// El auto de la placa escrita, si ya está adentro.
  Auto? get _miAuto {
    final placa = _placa.text.trim().toUpperCase();
    for (final auto in widget.servicio.autos) {
      if (auto.placa == placa) return auto;
    }
    return null;
  }

  void _registrar() {
    FocusManager.instance.primaryFocus?.unfocus();
    final resultado =
        widget.servicio.registrarEntrada(_placa.text, _entrada);
    _avisar(switch (resultado) {
      ResultadoEntrada.registrada => '¡Bienvenido! Este es tu boleto',
      ResultadoEntrada.placaVacia => 'Escribe tu placa',
      ResultadoEntrada.placaRepetida => 'Esa placa ya está adentro',
      ResultadoEntrada.lleno => 'No hay cajones libres',
      ResultadoEntrada.fueraDeHorario => 'Se abre de 07:00 a 22:00',
    });
    setState(() => _salida = _entrada);
  }

  @override
  Widget build(BuildContext context) {
    final auto = _miAuto;
    final libres = widget.servicio.libres;

    return Scaffold(
      appBar: AppBar(title: const Text('Conductor')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            libres == 0 ? 'Estacionamiento lleno' : '$libres lugares libres',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: libres == 0 ? Colors.red : azul,
            ),
          ),
          const SizedBox(height: 12),
          Cajones(servicio: widget.servicio, mostrarPlacas: false),
          const SizedBox(height: 16),
          const Text(
            '\$15 por hora o fracción · primeros 15 minutos gratis',
            style: TextStyle(color: textoSuave),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _placa,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              hintText: 'Escribe tu placa',
              prefixIcon: Icon(Icons.pin, color: azul),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          if (auto == null) _formularioEntrada() else _boleto(auto),
        ],
      ),
    );
  }

  Widget _formularioEntrada() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SelectorHora(
          etiqueta: 'Hora de entrada',
          valor: _entrada,
          desde: ServicioEstacionamiento.apertura,
          hasta: _ultima,
          alCambiar: (m) => setState(() => _entrada = m),
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: _placa.text.trim().isEmpty ? null : _registrar,
          icon: const Icon(Icons.login),
          label: const Text('Registrar mi entrada'),
        ),
      ],
    );
  }

  Widget _boleto(Auto auto) {
    final salida = _salida < auto.entrada ? auto.entrada : _salida;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: caja(),
      child: Column(
        children: [
          const Icon(Icons.confirmation_number, size: 40, color: ambar),
          Text(
            auto.placa,
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
          ),
          Text('Entraste a las ${formatoHora(auto.entrada)}'),
          const Divider(height: 28),
          SelectorHora(
            etiqueta: 'Si sales a las',
            valor: salida,
            desde: auto.entrada,
            hasta: ServicioEstacionamiento.cierre,
            alCambiar: (m) => setState(() => _salida = m),
          ),
          Text(
            'Pagarías \$${widget.servicio.calcularCobro(auto.entrada, salida)}',
            style: const TextStyle(
              fontSize: 24,
              color: azul,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'El pago lo recibe el encargado',
            style: TextStyle(color: textoSuave),
          ),
        ],
      ),
    );
  }
}
