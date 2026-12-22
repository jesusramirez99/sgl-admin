import 'package:flutter_test/flutter_test.dart';
import 'package:sil/features/login/models/mensaje.dart';

void main() {
  test('convierte el mensaje sin alterar su clave ni su valor', () {
    final json = <String, dynamic>{'Message': 'Hola'};
    final mensaje = Mensaje.fromJson(json);

    expect(mensaje.message, 'Hola');
    expect(mensaje.toJson(), json);
    expect(mensaje.copyWith(message: 'Adios').toJson(), {'Message': 'Adios'});
  });

  test('rechaza mensajes ausentes o de tipo incorrecto', () {
    expect(() => Mensaje.fromJson({}), throwsFormatException);
    expect(() => Mensaje.fromJson({'Message': 1}), throwsFormatException);
  });
}
