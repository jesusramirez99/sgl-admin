import 'package:flutter_test/flutter_test.dart';
import 'package:sil/features/login/models/usuario.dart';

void main() {
  final json = <String, dynamic>{
    'EmployeeNumber': 7,
    'Password': ' clave-de-prueba ',
    'GivenName': 'Ana',
    'LastName': 'Ruiz',
    'Function': 2,
    'Access': '01,02',
    'Status': true,
    'RecordDate': '2026-01-01T10:00:00Z',
    'UpdateDate': 'fecha tal como la entrega el servidor',
  };

  test('convierte el contrato de usuario sin alterar claves ni valores', () {
    final usuario = Usuario.fromJson(json);

    expect(usuario.recordDate, json['RecordDate']);
    expect(usuario.updateDate, json['UpdateDate']);
    expect(usuario.toJson(), json);
  });

  test('copyWith permite deshabilitar sin alterar los demas datos', () {
    final usuario = Usuario.fromJson(json);
    final copia = usuario.copyWith(status: false, password: 'otra-clave');

    expect(copia.toJson(), {
      ...json,
      'Status': false,
      'Password': 'otra-clave',
    });
    expect(usuario.toJson(), json);
  });

  test('rechaza campos ausentes y tipos incorrectos', () {
    for (final entrada in [
      {...json}..remove('Password'),
      {...json, 'EmployeeNumber': '7'},
      {...json, 'Function': '2'},
      {...json, 'Status': 'true'},
      {...json, 'RecordDate': 123},
      {...json, 'UpdateDate': null},
    ]) {
      expect(() => Usuario.fromJson(entrada), throwsFormatException);
    }
  });
}
