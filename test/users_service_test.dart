import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sil/core/services/session_storage.dart';
import 'package:sil/features/catalogs/models/empleados.dart';
import 'package:sil/features/login/models/auth_exception.dart';
import 'package:sil/features/login/models/usuario.dart';
import 'package:sil/features/login/services/Users_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({'token': 'test-token'});
  });

  final empleado = Empleado(
    idEmpleado: 42,
    nombreEmpl: 'Ana',
    apellidoEmpl: 'Ruiz',
    fkFuncionEmpl: 2,
    accesoCil: '01,02',
    activo: '0',
    fechaRegistro: DateTime(2023),
    fechaActualizacion: DateTime(2024),
  );
  const usuario = Usuario(
    employeeNumber: 99,
    password: ' clave-de-prueba ',
    givenName: 'Otro',
    lastName: 'Nombre',
    function: 3,
    access: '99',
    status: true,
    recordDate: 'fecha',
    updateDate: 'fecha',
  );
  final body = {
    'EmployeeNumber': '42',
    'Password': ' clave-de-prueba ',
    'GivenName': 'Ana',
    'LastName': 'Ruiz',
    'Function': 2,
    'Access': '01,02',
    'Status': true,
  };

  test('consulta el perfil del empleado solicitado como Usuario', () async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.path, endsWith('/profile'));
      expect(request.url.queryParameters, {'id': '99'});
      expect(request.headers['authorization'], 'Bearer test-token');
      return http.Response(jsonEncode(usuario.toJson()), 200);
    });
    addTearDown(client.close);
    final service = UsersService(client: client, session: SessionStorage());
    final result = await service.getUsuario(99);
    expect(result.toJson(), usuario.toJson());
  });

  test('rechaza perfil invalido o perteneciente a otro empleado', () async {
    for (final response in [
      <String, dynamic>{...usuario.toJson(), 'Password': null},
      usuario.toJson(),
    ]) {
      final client = MockClient((request) async => http.Response(jsonEncode(response), 200));
      final service = UsersService(client: client, session: SessionStorage());
      await expectLater(service.getUsuario(42), throwsA(isA<AuthException>()));
      client.close();
    }
  });

  test('construye y envia los datos del empleado y usuario', () async {
    final session = SessionStorage();
    final client = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url.path, endsWith('/updateUserInfo'));
      expect(request.headers['authorization'], 'Bearer test-token');
      expect(request.headers['content-type'], 'application/json');
      expect(jsonDecode(request.body), body);
      return http.Response('Guardado', 200);
    });
    addTearDown(client.close);
    final service = UsersService(client: client, session: session);
    expect(service.getBody(empleado, usuario), body);
    expect(await service.createUsuario(empleado, usuario), 'Guardado');
    expect(service.getBody(empleado, usuario.copyWith(status: false))['Status'], false);
  });

  test('edita el usuario enviando los datos actualizados', () async {
    final client = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url.path, endsWith('/updateUserInfo'));
      expect(request.headers['authorization'], 'Bearer test-token');
      expect(request.headers['content-type'], 'application/json');
      expect(jsonDecode(request.body), {
        ...body,
        'GivenName': 'Nuevo nombre',
        'Access': '03',
        'Password': 'nueva clave',
        'Status': false,
      });
      return http.Response('Actualizado', 200);
    });
    addTearDown(client.close);
    final service = UsersService(client: client, session: SessionStorage());
    expect(
      await service.editUsuario(
        empleado.copyWith(nombreEmpl: 'Nuevo nombre', accesoCil: '03'),
        usuario.copyWith(password: 'nueva clave', status: false),
      ),
      'Actualizado',
    );
  });

  test('cambia la contraseña y devuelve el mensaje del servidor', () async {
    final passwordBody = {
      'Username': 42,
      'Password': 'actual',
      'ConfirmPassword': 'nueva',
    };
    final client = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url.path, endsWith('/updatePassword'));
      expect(request.headers['authorization'], 'Bearer test-token');
      expect(request.headers['content-type'], 'application/json');
      expect(jsonDecode(request.body), passwordBody);
      return http.Response(
        jsonEncode({'Message': 'Contraseña actualizada'}),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });
    addTearDown(client.close);
    final service = UsersService(client: client, session: SessionStorage());
    expect(service.getBodyPassword(42, 'actual', 'nueva'), passwordBody);
    final mensaje = await service.cambiarContrasena(42, 'actual', 'nueva');
    expect(mensaje.message, 'Contraseña actualizada');
  });

  test('updatePassword consulta el usuario y envía su contraseña actual', () async {
    final paths = <String>[];
    final client = MockClient((request) async {
      final path = request.url.pathSegments.last;
      paths.add(path);
      if (path == 'profile') {
        return http.Response(jsonEncode(usuario.toJson()), 200);
      }
      expect(path, 'updatePassword');
      expect(jsonDecode(request.body), {
        'Username': 99,
        'Password': ' clave-de-prueba ',
        'ConfirmPassword': 'nueva',
      });
      return http.Response(jsonEncode({'Message': 'Actualizada'}), 200);
    });
    addTearDown(client.close);
    final service = UsersService(client: client, session: SessionStorage());
    expect((await service.updatePassword(99, 'nueva')).message, 'Actualizada');
    expect(paths, ['profile', 'updatePassword']);

    paths.clear();
    await expectLater(
      service.updatePassword(42, 'nueva'),
      throwsA(isA<AuthException>()),
    );
    expect(paths, ['profile']);
  });

  test('cambio de contraseña rechaza mensaje invalido y sesion invalida', () async {
    final session = SessionStorage();
    for (final response in [
      http.Response(jsonEncode({'Message': 1}), 200),
      http.Response('', 401),
    ]) {
      final client = MockClient((request) async => response);
      final service = UsersService(client: client, session: session);
      await expectLater(
        service.cambiarContrasena(42, 'actual', 'nueva'),
        throwsA(isA<AuthException>()),
      );
      client.close();
    }
    expect(await session.readToken(), isNull);
  });

  test('edicion requiere token y limpia la sesion al recibir 403', () async {
    final session = SessionStorage();
    var requests = 0;
    final client = MockClient((request) async {
      requests++;
      return http.Response('', 403);
    });
    addTearDown(client.close);
    final service = UsersService(client: client, session: session);
    await expectLater(
      service.editUsuario(empleado, usuario),
      throwsA(isA<AuthException>()),
    );
    expect(await session.readToken(), isNull);
    await expectLater(
      service.editUsuario(empleado, usuario),
      throwsA(isA<AuthException>()),
    );
    expect(requests, 1);
  });

  test('requiere token antes de enviar la solicitud', () async {
    FlutterSecureStorage.setMockInitialValues({'token': '  '});
    final client = MockClient((request) async => fail('Peticion inesperada.'));
    addTearDown(client.close);
    final service = UsersService(client: client, session: SessionStorage());
    await expectLater(
      service.createUsuario(empleado, usuario),
      throwsA(isA<AuthException>()),
    );
  });

  for (final status in [401, 403]) {
    test('limpia la sesion al recibir $status', () async {
      final session = SessionStorage();
      final client = MockClient((request) async => http.Response('', status));
      addTearDown(client.close);
      final service = UsersService(client: client, session: session);
      await expectLater(
        service.createUsuario(empleado, usuario),
        throwsA(isA<AuthException>()),
      );
      expect(await session.readToken(), isNull);
    });
  }

  test('informa errores del servidor, conexion y tiempo de espera', () async {
    for (final client in [
      MockClient((request) async => http.Response('', 500)),
      MockClient((request) async => throw http.ClientException('conexion')),
      MockClient((request) async => throw TimeoutException('tiempo agotado')),
    ]) {
      final service = UsersService(client: client, session: SessionStorage());
      await expectLater(
        service.createUsuario(empleado, usuario),
        throwsA(isA<AuthException>()),
      );
      client.close();
    }
  });
}
