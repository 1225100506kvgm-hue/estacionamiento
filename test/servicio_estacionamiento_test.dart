import 'package:estacionamiento/logica/resultado_entrada.dart';
import 'package:estacionamiento/logica/resultado_salida.dart';
import 'package:estacionamiento/logica/servicio_estacionamiento.dart';
import 'package:flutter_test/flutter_test.dart';

int hora(int h, [int m = 0]) => h * 60 + m;

void main() {
  test('R1: registrar una entrada guarda el auto', () {
    final servicio = ServicioEstacionamiento();

    final resultado = servicio.registrarEntrada('ABC-123', hora(9));

    expect(resultado, ResultadoEntrada.registrada);
    expect(servicio.autos.length, 1);
  });

  test('R2: no entra un auto sin placa', () {
    final servicio = ServicioEstacionamiento();

    final resultado = servicio.registrarEntrada('   ', hora(9));

    expect(resultado, ResultadoEntrada.placaVacia);
    expect(servicio.autos, isEmpty);
  });

  test('R2: la misma placa no puede entrar dos veces', () {
    final servicio = ServicioEstacionamiento();
    servicio.registrarEntrada('ABC-123', hora(9));

    final resultado = servicio.registrarEntrada(' abc-123 ', hora(10));

    expect(resultado, ResultadoEntrada.placaRepetida);
  });

  test('R3: no entra otro auto si esta lleno', () {
    final servicio = ServicioEstacionamiento(capacidad: 2);
    servicio.registrarEntrada('AAA-111', hora(9));
    servicio.registrarEntrada('BBB-222', hora(9));

    final resultado = servicio.registrarEntrada('CCC-333', hora(9));

    expect(resultado, ResultadoEntrada.lleno);
  });

  test('R3: cuenta los cajones libres', () {
    final servicio = ServicioEstacionamiento(capacidad: 2);
    servicio.registrarEntrada('AAA-111', hora(9));

    expect(servicio.libres, 1);
  });

  test('R4: no entra antes de abrir', () {
    final servicio = ServicioEstacionamiento();

    final resultado = servicio.registrarEntrada('ABC-123', hora(6, 30));

    expect(resultado, ResultadoEntrada.fueraDeHorario);
  });

  test('R4: no entra a la hora del cierre', () {
    final servicio = ServicioEstacionamiento();

    final resultado = servicio.registrarEntrada('ABC-123', hora(22));

    expect(resultado, ResultadoEntrada.fueraDeHorario);
  });

  test('R5: cada hora o fraccion cuesta 15 pesos', () {
    final servicio = ServicioEstacionamiento();

    expect(servicio.calcularCobro(hora(9), hora(10)), 15);
    expect(servicio.calcularCobro(hora(9), hora(10, 1)), 30);
  });

  test('R6: los primeros 15 minutos son gratis', () {
    final servicio = ServicioEstacionamiento();

    expect(servicio.calcularCobro(hora(9), hora(9, 15)), 0);
    expect(servicio.calcularCobro(hora(9), hora(9, 16)), 15);
  });

  test('R7: la salida cobra y libera el cajon', () {
    final servicio = ServicioEstacionamiento(capacidad: 1);
    servicio.registrarEntrada('ABC-123', hora(9));

    final cobro = servicio.registrarSalida('abc-123', hora(11));

    expect(cobro.resultado, ResultadoSalida.cobrada);
    expect(cobro.total, 30);
    expect(servicio.libres, 1);
  });

  test('R7: no se cobra un auto que no esta', () {
    final servicio = ServicioEstacionamiento();

    final cobro = servicio.registrarSalida('ZZZ-999', hora(11));

    expect(cobro.resultado, ResultadoSalida.noEncontrado);
  });

  test('R7: la salida no puede ser antes de la entrada', () {
    final servicio = ServicioEstacionamiento();
    servicio.registrarEntrada('ABC-123', hora(9));

    final cobro = servicio.registrarSalida('ABC-123', hora(8));

    expect(cobro.resultado, ResultadoSalida.horaInvalida);
    expect(servicio.autos.length, 1);
  });

  test('R8: el boleto perdido agrega 100 pesos', () {
    final servicio = ServicioEstacionamiento();
    servicio.registrarEntrada('ABC-123', hora(9));

    final cobro = servicio.registrarSalida('ABC-123', hora(10),
        boletoPerdido: true);

    expect(cobro.total, 115);
  });

  test('R8: el corte del dia suma todas las salidas', () {
    final servicio = ServicioEstacionamiento();
    servicio.registrarEntrada('AAA-111', hora(9));
    servicio.registrarEntrada('BBB-222', hora(9));

    servicio.registrarSalida('AAA-111', hora(10));
    servicio.registrarSalida('BBB-222', hora(11));

    expect(servicio.corteDelDia, 45);
  });

  test('Integracion: un dia en el estacionamiento', () {
    final servicio = ServicioEstacionamiento(capacidad: 2);

    expect(servicio.registrarEntrada('AAA-111', hora(8)),
        ResultadoEntrada.registrada);
    expect(servicio.registrarEntrada('BBB-222', hora(8, 30)),
        ResultadoEntrada.registrada);
    expect(servicio.registrarEntrada('CCC-333', hora(9)),
        ResultadoEntrada.lleno);

    expect(servicio.registrarSalida('AAA-111', hora(10, 5)).total, 45);
    expect(servicio.registrarEntrada('CCC-333', hora(10, 10)),
        ResultadoEntrada.registrada);
    expect(
        servicio
            .registrarSalida('BBB-222', hora(10, 30), boletoPerdido: true)
            .total,
        130);
    expect(servicio.registrarSalida('CCC-333', hora(10, 20)).total, 0);

    expect(servicio.libres, 2);
    expect(servicio.corteDelDia, 175);
  });
}
