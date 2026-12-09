import 'package:estacionamiento/logica/estado_lugar.dart';
import 'package:estacionamiento/logica/resultado_entrada.dart';
import 'package:estacionamiento/logica/servicio_estacionamiento.dart';
import 'package:flutter_test/flutter_test.dart';

int hora(int h, [int m = 0]) => h * 60 + m;

void main() {
  test('R10: cada lugar tiene su codigo por fila', () {
    final servicio = ServicioEstacionamiento();

    expect(servicio.lugares.length, 20);
    expect(servicio.lugares.first, 'A1');
    expect(servicio.lugares[5], 'B1');
    expect(servicio.lugares.last, 'D5');
  });

  test('R11: el auto entra en el lugar elegido', () {
    final servicio = ServicioEstacionamiento();

    servicio.registrarEntrada('ABC-123', hora(9), lugar: 'B3');

    expect(servicio.autoEn('B3')!.placa, 'ABC-123');
    expect(servicio.estadoDe('B3'), EstadoLugar.ocupado);
  });

  test('R11: no entran dos autos en el mismo lugar', () {
    final servicio = ServicioEstacionamiento();
    servicio.registrarEntrada('AAA-111', hora(9), lugar: 'A1');

    final resultado =
        servicio.registrarEntrada('BBB-222', hora(9), lugar: 'A1');

    expect(resultado, ResultadoEntrada.lugarOcupado);
  });

  test('R12: un lugar no disponible no recibe autos', () {
    final servicio = ServicioEstacionamiento();

    servicio.cambiarDisponibilidad('A1', disponible: false);

    expect(servicio.registrarEntrada('ABC-123', hora(9), lugar: 'A1'),
        ResultadoEntrada.lugarNoDisponible);
    expect(servicio.libres, 19);
  });

  test('R12: el lugar vuelve a estar disponible', () {
    final servicio = ServicioEstacionamiento();
    servicio.cambiarDisponibilidad('A1', disponible: false);

    servicio.cambiarDisponibilidad('A1', disponible: true);

    expect(servicio.estadoDe('A1'), EstadoLugar.disponible);
  });

  test('R12: no se cambia un lugar ocupado', () {
    final servicio = ServicioEstacionamiento();
    servicio.registrarEntrada('ABC-123', hora(9), lugar: 'A1');

    final cambio = servicio.cambiarDisponibilidad('A1', disponible: false);

    expect(cambio, isFalse);
    expect(servicio.estadoDe('A1'), EstadoLugar.ocupado);
  });
}
