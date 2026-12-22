import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/config/environment.dart';
import '../../../core/services/session_storage.dart';
import '../../login/models/auth_exception.dart';
import '../../login/models/usuario.dart';
import '../../login/services/Users_service.dart';
import '../models/empleados.dart';

class EmpleadoUsuarioException implements Exception {
  const EmpleadoUsuarioException(this.cause);

  final Object cause;
}

class EmpleadosService {
  EmpleadosService({http.Client? client, SessionStorage? session})
    : _client = client ?? http.Client(),
      _ownsClient = client == null,
      _session = session ?? SessionStorage();

  final http.Client _client;
  final bool _ownsClient;
  final SessionStorage _session;

  Future<String> createEmpleado(Empleado empleado, Usuario usuario) async {
    final result = await _saveEmpleado(empleado, id: '0', activo: '0');
    try {
      await insertarUsuario(empleado, usuario.copyWith(status: false));
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(EmpleadoUsuarioException(error), stackTrace);
    }
    return result;
  }

  Future<String> insertarUsuario(Empleado empleado, Usuario usuario) =>
      UsersService(
        client: _client,
        session: _session,
      ).createUsuario(empleado, usuario);

  Future<String> updateEmpleado(Empleado empleado) async {
    final users = UsersService(client: _client, session: _session);
    final usuario = await users.getUsuario(empleado.idEmpleado);
    final result = await _saveEmpleado(
      empleado,
      id: empleado.idEmpleado.toString(),
      activo: empleado.activo,
    );
    try {
      await users.editUsuario(empleado, usuario);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(EmpleadoUsuarioException(error), stackTrace);
    }
    return result;
  }

  Future<String> setEmpleadoStatus(Empleado empleado, String activo) {
    if (activo != '0' && activo != '1') {
      throw ArgumentError.value(
        activo,
        'activo',
        'Estatus de empleado no valido.',
      );
    }
    return _setEmpleadoStatus(empleado, activo);
  }

  Future<String> _setEmpleadoStatus(Empleado empleado, String activo) async {
    final users = UsersService(client: _client, session: _session);
    final usuario = await users.getUsuario(empleado.idEmpleado);
    final result = await _saveEmpleado(
      empleado,
      id: empleado.idEmpleado.toString(),
      activo: activo,
    );
    try {
      await users.editUsuario(
        empleado,
        usuario.copyWith(status: activo == '1'),
      );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(EmpleadoUsuarioException(error), stackTrace);
    }
    return result;
  }

  Future<String> _saveEmpleado(
    Empleado empleado, {
    required String id,
    required String activo,
  }) async {
    final token = await _session.readToken();
    if (token == null || token.trim().isEmpty) {
      throw const AuthException('Inicia sesion para guardar el catalogo.');
    }

    final body = {
      'Id': id,
      'Catalog': 'empleados',
      'CatalogConcepts': [
        {'Key': 'id_empleado', 'Value': empleado.idEmpleado},
        {'Key': 'nombre_empl', 'Value': empleado.nombreEmpl},
        {'Key': 'apellido_empl', 'Value': empleado.apellidoEmpl},
        {'Key': 'fk_funcion_empl', 'Value': empleado.fkFuncionEmpl},
        {'Key': 'acceso_cil', 'Value': empleado.accesoCil},
        {'Key': 'activo', 'Value': activo},
      ],
    };

    try {
      final response = await _client
          .post(
            Environment.apiUri('saveCatalogData'),
            headers: {
              'Authorization': 'Bearer $token',
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 401 || response.statusCode == 403) {
        await _session.clear();
        throw const AuthException(
          'La sesion no es valida. Inicia sesion de nuevo.',
        );
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw const AuthException('No fue posible guardar el empleado.');
      }
      return utf8.decode(response.bodyBytes);
    } on TimeoutException {
      throw const AuthException('El servidor tardo demasiado en responder.');
    } on http.ClientException {
      throw const AuthException('No se pudo conectar con el servidor.');
    }
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
