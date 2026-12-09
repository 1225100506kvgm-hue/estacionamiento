import '../modelos/auto.dart';
import '../modelos/cobro.dart';
import 'estado_lugar.dart';
import 'resultado_entrada.dart';
import 'resultado_salida.dart';

class ServicioEstacionamiento {
  static const int apertura = 7 * 60;
  static const int cierre = 22 * 60;

  static const int lugaresPorFila = 5;

  final int capacidad;
  final List<Auto> autos = [];
  final Set<String> _fueraDeServicio = {};
  int _corte = 0;

  ServicioEstacionamiento({this.capacidad = 20});

  /// Códigos por fila: A1 a A5, B1 a B5, y así.
  late final List<String> lugares = [
    for (var i = 0; i < capacidad; i++)
      '${String.fromCharCode(65 + i ~/ lugaresPorFila)}'
          '${i % lugaresPorFila + 1}',
  ];

  /// Sin [lugar] se asigna el primer cajón disponible.
  ResultadoEntrada registrarEntrada(String placa, int hora, {String? lugar}) {
    final limpia = _normalizar(placa);
    if (limpia.isEmpty) return ResultadoEntrada.placaVacia;
    if (_posicionDe(limpia) != -1) return ResultadoEntrada.placaRepetida;
    if (!_estaAbierto(hora)) return ResultadoEntrada.fueraDeHorario;
    if (lugar == null && libres == 0) return ResultadoEntrada.lleno;

    final codigo = lugar ??
        lugares.firstWhere((c) => estadoDe(c) == EstadoLugar.disponible);
    if (!lugares.contains(codigo)) return ResultadoEntrada.lugarNoExiste;
    switch (estadoDe(codigo)) {
      case EstadoLugar.ocupado:
        return ResultadoEntrada.lugarOcupado;
      case EstadoLugar.noDisponible:
        return ResultadoEntrada.lugarNoDisponible;
      case EstadoLugar.disponible:
        autos.add(Auto(limpia, hora, codigo));
    }
    return ResultadoEntrada.registrada;
  }

  int get libres =>
      lugares.where((c) => estadoDe(c) == EstadoLugar.disponible).length;

  int get noDisponibles => _fueraDeServicio.length;

  Auto? autoEn(String codigo) {
    for (final auto in autos) {
      if (auto.lugar == codigo) return auto;
    }
    return null;
  }

  EstadoLugar estadoDe(String codigo) {
    if (autoEn(codigo) != null) return EstadoLugar.ocupado;
    if (_fueraDeServicio.contains(codigo)) return EstadoLugar.noDisponible;
    return EstadoLugar.disponible;
  }

  /// Un lugar ocupado no se puede cambiar.
  bool cambiarDisponibilidad(String codigo, {required bool disponible}) {
    if (!lugares.contains(codigo)) return false;
    if (estadoDe(codigo) == EstadoLugar.ocupado) return false;

    if (disponible) {
      _fueraDeServicio.remove(codigo);
    } else {
      _fueraDeServicio.add(codigo);
    }
    return true;
  }

  int calcularCobro(int entrada, int salida) {
    final minutos = salida - entrada;
    if (minutos <= 15) return 0;

    final horas = (minutos + 59) ~/ 60;
    return horas * 15;
  }

  Cobro registrarSalida(String placa, int hora, {bool boletoPerdido = false}) {
    final posicion = _posicionDe(_normalizar(placa));
    if (posicion == -1) return const Cobro(ResultadoSalida.noEncontrado, 0);

    final auto = autos[posicion];
    if (hora < auto.entrada) {
      return const Cobro(ResultadoSalida.horaInvalida, 0);
    }

    autos.removeAt(posicion);
    var total = calcularCobro(auto.entrada, hora);
    if (boletoPerdido) total += 100;
    _corte += total;
    return Cobro(ResultadoSalida.cobrada, total);
  }

  int get corteDelDia => _corte;

  String _normalizar(String placa) => placa.trim().toUpperCase();

  int _posicionDe(String placa) => autos.indexWhere((a) => a.placa == placa);

  bool _estaAbierto(int hora) => hora >= apertura && hora < cierre;
}
