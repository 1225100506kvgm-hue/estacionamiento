import '../modelos/auto.dart';
import '../modelos/cobro.dart';
import 'resultado_entrada.dart';
import 'resultado_salida.dart';

class ServicioEstacionamiento {
  static const int apertura = 7 * 60;
  static const int cierre = 22 * 60;

  final int capacidad;
  final List<Auto> autos = [];
  int _corte = 0;

  ServicioEstacionamiento({this.capacidad = 5});

  ResultadoEntrada registrarEntrada(String placa, int hora) {
    final limpia = _normalizar(placa);
    if (limpia.isEmpty) return ResultadoEntrada.placaVacia;
    if (_posicionDe(limpia) != -1) return ResultadoEntrada.placaRepetida;
    if (!_estaAbierto(hora)) return ResultadoEntrada.fueraDeHorario;
    if (_estaLleno) return ResultadoEntrada.lleno;

    autos.add(Auto(limpia, hora));
    return ResultadoEntrada.registrada;
  }

  int get libres => capacidad - autos.length;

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

  bool get _estaLleno => autos.length >= capacidad;
}
