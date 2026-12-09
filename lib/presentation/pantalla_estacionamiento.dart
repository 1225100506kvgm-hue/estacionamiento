import 'package:flutter/material.dart';

import '../logica/estado_lugar.dart';
import '../logica/resultado_entrada.dart';
import '../logica/resultado_salida.dart';
import '../logica/servicio_estacionamiento.dart';
import '../modelos/auto.dart';
import 'componentes.dart';
import 'tema.dart';

/// Único perfil: el encargado registra entradas, cobra salidas y abre o
/// cierra lugares.
class PantallaEstacionamiento extends StatefulWidget {
  const PantallaEstacionamiento({super.key});

  @override
  State<PantallaEstacionamiento> createState() =>
      _PantallaEstacionamientoState();
}

class _PantallaEstacionamientoState extends State<PantallaEstacionamiento> {
  static const _ultima = ServicioEstacionamiento.cierre - 15;

  final _servicio = ServicioEstacionamiento();

  void _avisar(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(texto), behavior: SnackBarBehavior.floating),
      );
  }

  void _tocar(String codigo) {
    switch (_servicio.estadoDe(codigo)) {
      case EstadoLugar.disponible:
        _entrada(codigo);
      case EstadoLugar.ocupado:
        _cobrar(_servicio.autoEn(codigo)!);
      case EstadoLugar.noDisponible:
        _reabrir(codigo);
    }
  }

  void _cambiar(String codigo, bool disponible) {
    final cambio =
        _servicio.cambiarDisponibilidad(codigo, disponible: disponible);
    setState(() {});
    _avisar(
      !cambio
          ? 'Ese lugar está ocupado'
          : disponible
              ? '$codigo ya está disponible'
              : '$codigo quedó como no disponible',
    );
  }

  /// Panel que sube desde abajo, con espacio para el teclado.
  void _panel(String codigo, List<Widget> Function(StateSetter) hijos) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (hoja) => StatefulBuilder(
        builder: (hoja, actualizar) => SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              24,
              0,
              24,
              24 + MediaQuery.viewInsetsOf(hoja).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Lugar $codigo',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ...hijos(actualizar),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _entrada(String codigo) {
    var placa = '';
    var error = '';
    var hora = horaDeAhora(ServicioEstacionamiento.apertura, _ultima);

    _panel(
      codigo,
      (actualizar) => [
        TextFormField(
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            hintText: 'Placa del auto',
            prefixIcon: Icon(Icons.pin, color: azul),
          ),
          onChanged: (v) => placa = v,
        ),
        const SizedBox(height: 12),
        SelectorHora(
          etiqueta: 'Hora de entrada',
          valor: hora,
          desde: ServicioEstacionamiento.apertura,
          hasta: _ultima,
          alCambiar: (m) => actualizar(() => hora = m),
        ),
        const SizedBox(height: 12),
        // El error va dentro del panel para que no quede tapado
        if (error.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        FilledButton.icon(
          onPressed: () {
            final resultado =
                _servicio.registrarEntrada(placa, hora, lugar: codigo);
            final mensaje = switch (resultado) {
              ResultadoEntrada.registrada => 'Entrada registrada en $codigo',
              ResultadoEntrada.placaVacia => 'Escribe la placa',
              ResultadoEntrada.placaRepetida => 'Esa placa ya está adentro',
              ResultadoEntrada.lleno => 'No hay lugares libres',
              ResultadoEntrada.fueraDeHorario => 'Se abre de 07:00 a 22:00',
              ResultadoEntrada.lugarNoExiste => 'Ese lugar no existe',
              ResultadoEntrada.lugarOcupado => 'Ese lugar está ocupado',
              ResultadoEntrada.lugarNoDisponible =>
                'Ese lugar no está disponible',
            };
            if (resultado != ResultadoEntrada.registrada) {
              actualizar(() => error = mensaje);
              return;
            }
            Navigator.pop(context);
            setState(() {});
            _avisar(mensaje);
          },
          icon: const Icon(Icons.login),
          label: const Text('Registrar entrada'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.pop(context);
            _cambiar(codigo, false);
          },
          icon: const Icon(Icons.block),
          label: const Text('Marcar como no disponible'),
        ),
      ],
    );
  }

  void _reabrir(String codigo) {
    _panel(
      codigo,
      (_) => [
        const Text(
          'Este lugar está marcado como no disponible',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () {
            Navigator.pop(context);
            _cambiar(codigo, true);
          },
          icon: const Icon(Icons.check),
          label: const Text('Marcar como disponible'),
        ),
      ],
    );
  }

  void _cobrar(Auto auto) {
    var salida = horaDeAhora(auto.entrada, ServicioEstacionamiento.cierre);
    // El selector va en pasos de 15 contando desde la entrada
    salida = auto.entrada + (salida - auto.entrada) ~/ 15 * 15;
    var perdido = false;

    _panel(
      auto.lugar,
      (actualizar) {
        final total = _servicio.calcularCobro(auto.entrada, salida) +
            (perdido ? 100 : 0);
        return [
          Text(
            '${auto.placa} · entró a las ${formatoHora(auto.entrada)}',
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
              Navigator.pop(context);
              final cobro = _servicio.registrarSalida(
                auto.placa,
                salida,
                boletoPerdido: perdido,
              );
              setState(() {});
              _avisar(switch (cobro.resultado) {
                ResultadoSalida.cobrada => 'Cobrado \$${cobro.total}',
                ResultadoSalida.noEncontrado => 'Ese auto no está',
                ResultadoSalida.horaInvalida =>
                  'La hora es anterior a la entrada',
              });
            },
            child: Text('Cobrar \$$total'),
          ),
        ];
      },
    );
  }

  Widget _dato(String titulo, int valor, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: caja(),
        child: Column(
          children: [
            Text(
              '$valor',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(titulo, style: const TextStyle(color: textoSuave)),
          ],
        ),
      ),
    );
  }

  Widget _corte() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(colors: [Color(0xFF3949AB), azul]),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Corte del día', style: TextStyle(color: Colors.white70)),
          TweenAnimationBuilder<double>(
            tween: Tween(end: _servicio.corteDelDia.toDouble()),
            duration: const Duration(milliseconds: 600),
            builder: (context, valor, _) => Text(
              '\$${valor.round()}',
              style: const TextStyle(
                fontSize: 34,
                color: ambar,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Estacionamiento')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _corte(),
          const SizedBox(height: 12),
          Row(
            children: [
              _dato('Libres', _servicio.libres, Colors.green),
              const SizedBox(width: 8),
              _dato('Ocupados', _servicio.autos.length, azul),
              const SizedBox(width: 8),
              _dato('Cerrados', _servicio.noDisponibles, Colors.red),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Toca un lugar para registrar, cobrar o cambiar su estado',
            style: TextStyle(color: textoSuave),
          ),
          const SizedBox(height: 8),
          Plano(servicio: _servicio, alTocar: _tocar),
        ],
      ),
    );
  }
}
