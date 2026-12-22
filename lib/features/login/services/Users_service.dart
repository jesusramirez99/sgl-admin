import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/config/environment.dart';
import '../../../core/services/session_storage.dart';
import '../../catalogs/models/empleados.dart' as catalogos;
import '../models/auth_exception.dart';
import '../models/empleado.dart';
import '../models/mensaje.dart';
import '../models/usuario.dart';

class UsersService {
  UsersService({required http.Client client, required SessionStorage session})
    : _client = client,
      _session = session;

  final http.Client _client;
  final SessionStorage _session;

  Map<String, Object> getBody(catalogos.Empleado empleado, Usuario usuario) => {
    'EmployeeNumber': empleado.idEmpleado.toString(),
    'Password': usuario.password,
    'GivenName': empleado.nombreEmpl,
    'LastName': empleado.apellidoEmpl,
    'Function': empleado.fkFuncionEmpl,
    'Access': empleado.accesoCil,
    'Status': usuario.status,
  };

  Future<String> createUsuario(catalogos.Empleado empleado, Usuario usuario) =>
      _saveUsuario(empleado, usuario);

  Future<String> editUsuario(catalogos.Empleado empleado, Usuario usuario) =>
      _saveUsuario(empleado, usuario);

  Map<String, Object> getBodyPassword(
    int noEmpleado,
    String contrasenaActual,
    String nuevaContrasena,
  ) => {
    'Username': noEmpleado,
    'Password': contrasenaActual,
    'ConfirmPassword': nuevaContrasena,
  };

  Future<Mensaje> updatePassword(int idEmpleado, String nuevaContrasena) async {
    final usuario = await getUsuario(idEmpleado);
    return cambiarContrasena(idEmpleado, usuario.password, nuevaContrasena);
  }

  Future<Mensaje> cambiarContrasena(
    int noEmpleado,
    String contrasenaActual,
    String nuevaContrasena,
  ) async {
    final token = await _session.readToken();
    if (token == null || token.trim().isEmpty) {
      throw const AuthException('Inicia sesion para cambiar la contraseña.');
    }

    try {
      final response = await _client
          .post(
            Environment.apiUri('updatePassword'),
            headers: {
              'Authorization': 'Bearer $token',
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(
              getBodyPassword(noEmpleado, contrasenaActual, nuevaContrasena),
            ),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 401 || response.statusCode == 403) {
        await _session.clear();
        throw const AuthException(
          'La sesion no es valida. Inicia sesion de nuevo.',
        );
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw const AuthException('No fue posible cambiar la contraseña.');
      }

      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is! Map<String, dynamic>) {
        throw const FormatException('Respuesta de contraseña no valida.');
      }
      return Mensaje.fromJson(data);
    } on TimeoutException {
      throw const AuthException('El servidor tardo demasiado en responder.');
    } on http.ClientException {
      throw const AuthException('No se pudo conectar con el servidor.');
    } on FormatException {
      throw const AuthException(
        'El servidor devolvio una respuesta no valida.',
      );
    }
  }

  Future<String> _saveUsuario(
    catalogos.Empleado empleado,
    Usuario usuario,
  ) async {
    final token = await _session.readToken();
    if (token == null || token.trim().isEmpty) {
      throw const AuthException('Inicia sesion para guardar el usuario.');
    }

    try {
      final response = await _client
          .post(
            Environment.apiUri('updateUserInfo'),
            headers: {
              'Authorization': 'Bearer $token',
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(getBody(empleado, usuario)),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 401 || response.statusCode == 403) {
        await _session.clear();
        throw const AuthException(
          'La sesion no es valida. Inicia sesion de nuevo.',
        );
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw const AuthException('No fue posible guardar el usuario.');
      }
      return utf8.decode(response.bodyBytes);
    } on TimeoutException {
      throw const AuthException('El servidor tardo demasiado en responder.');
    } on http.ClientException {
      throw const AuthException('No se pudo conectar con el servidor.');
    }
  }

  Future<Empleado> getEmpleados() async {
    final noEmpleado = await _session.readNoEmpleado();
    if (noEmpleado == null || noEmpleado.isEmpty) {
      throw const AuthException('Inicia sesion para consultar el perfil.');
    }
    final data = await _getProfile(noEmpleado);
    try {
      return Empleado.fromJson(data);
    } on FormatException {
      throw const AuthException('El servidor devolvio un perfil no valido.');
    }
  }

  Future<Usuario> getUsuario(int noEmpleado) async {
    final data = await _getProfile(noEmpleado.toString());
    try {
      final usuario = Usuario.fromJson(data);
      if (usuario.employeeNumber != noEmpleado) {
        throw const FormatException('El perfil no corresponde al empleado.');
      }
      return usuario;
    } on FormatException {
      throw const AuthException('El servidor devolvio un perfil no valido.');
    }
  }

  Future<Map<String, dynamic>> _getProfile(String noEmpleado) async {
    final token = await _session.readToken();
    if (token == null || token.trim().isEmpty) {
      throw const AuthException('Inicia sesion para consultar el perfil.');
    }

    try {
      final response = await _client
          .get(
            Environment.apiUri('profile', queryParameters: {'id': noEmpleado}),
            headers: {
              'Authorization': 'Bearer $token',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 401 || response.statusCode == 403) {
        await _session.clear();
        throw const AuthException(
          'La sesion no es valida. Inicia sesion de nuevo.',
        );
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw const AuthException(
          'No fue posible consultar el perfil del empleado.',
        );
      }

      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is! Map<String, dynamic>) {
        throw const FormatException('Respuesta de perfil no valida.');
      }
      return data;
    } on TimeoutException {
      throw const AuthException('El servidor tardo demasiado en responder.');
    } on http.ClientException {
      throw const AuthException('No se pudo conectar con el servidor.');
    } on FormatException {
      throw const AuthException('El servidor devolvio un perfil no valido.');
    }
  }
}
