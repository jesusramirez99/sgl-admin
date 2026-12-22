import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'Users_service.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

import '../../../core/config/environment.dart';
import '../../../core/services/session_storage.dart';
import '../models/auth_exception.dart';
import '../models/empleado.dart';

class LoginService {
  LoginService({http.Client? client, SessionStorage? session})
    : _client = client ?? http.Client(),
      _ownsClient = client == null,
      _session = session ?? SessionStorage();

  final http.Client _client;
  final bool _ownsClient;
  final SessionStorage _session;

  Future<String> postDatos(String noEmpleado, String password) async {
    try {
      final response = await _client
          .post(
            Environment.apiUri('login/authenticate'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'Username': noEmpleado, 'Password': password}),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 401 || response.statusCode == 403) {
        throw const AuthException(
          'Contrase\u00f1a incorrecta o usuario incorrecto.',
        );
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw const AuthException(
          'No fue posible iniciar sesion con el servidor.',
        );
      }

      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is! Map<String, dynamic> ||
          data['token'] is! String ||
          (data['token'] as String).trim().isEmpty) {
        throw const FormatException(
          'La respuesta no contiene un token valido.',
        );
      }
      return data['token'] as String;
    } on TimeoutException {
      throw const AuthException('El servidor tardo demasiado en responder.');
    } on http.ClientException {
      throw const AuthException('No se pudo conectar con el servidor.');
    } on FormatException {
      throw const AuthException(
        'El servidor devolvio una respuesta de login no valida.',
      );
    }
  }

  Future<Empleado> login(String noEmpleado, String password) async {
    if (noEmpleado.trim().isEmpty || password.trim().isEmpty) {
      throw const AuthException(
        'Necesitas llenar los campos de usuario y contrase\u00f1a.',
      );
    }
    try {
      _session.validateConfiguration();
    } on StateError {
      throw const AuthException(
        'Configura MI_CLAVE_SECRETA antes de iniciar sesion.',
      );
    }

    await _session.clear();
    try {
      final token = await postDatos(noEmpleado.trim(), password);
      _requireValidToken(token);
      await guardarNoEmpleado(noEmpleado.trim());
      await guardarToken(token);

      final empleado =
          await UsersService(
            client: _client,
            session: _session,
          ).getEmpleados();
      _requireValidToken(token);
      await _session.guardarFuncion(empleado.funcion);
      return empleado;
    } catch (_) {
      await _session.clear();
      rethrow;
    }
  }

  Future<void> guardarNoEmpleado(String noEmpleado) =>
      _session.guardarNoEmpleado(noEmpleado);

  Future<void> guardarToken(String token) => _session.guardarToken(token);

  Future<DateTime?> getTokenExpiration() async {
    final token = await _session.readToken();
    if (token == null) {
      return null;
    }
    return _requireValidToken(token);
  }

  Future<bool> isAuthenticated() async {
    try {
      final expiration = await getTokenExpiration();
      if (expiration == null ||
          await _session.readNoEmpleado() == null ||
          await _session.readFuncion() == null) {
        await _session.clear();
        return false;
      }
      return true;
    } catch (_) {
      await _session.clear();
      return false;
    }
  }

  DateTime _requireValidToken(String token) {
    try {
      final expiration = JwtDecoder.getExpirationDate(token);
      if (!expiration.isAfter(DateTime.now())) {
        throw const FormatException('Token vencido.');
      }
      return expiration;
    } catch (_) {
      throw const AuthException(
        'La sesion no es valida o ha caducado. Inicia sesion de nuevo.',
      );
    }
  }

  Future<void> logout() => _session.clear();

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
