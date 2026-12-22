import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/config/environment.dart';
import '../../../core/services/session_storage.dart';
import '../../login/models/auth_exception.dart';
import '../models/acciones.dart';

class AccionesService {
  AccionesService({http.Client? client, SessionStorage? session})
    : _client = client ?? http.Client(),
      _ownsClient = client == null,
      _session = session ?? SessionStorage();

  final http.Client _client;
  final bool _ownsClient;
  final SessionStorage _session;

  Future<String> createAccion(Acciones accion) =>
      _saveAccion(accion, activo: '1');

  Future<String> updateAccion(Acciones accion) =>
      _saveAccion(accion, id: accion.idAccion, activo: accion.activo);

  Future<String> setAccionStatus(Acciones accion, String activo) {
    if (activo != '0' && activo != '1') {
      throw ArgumentError.value(
        activo,
        'activo',
        'Estatus de accion no valido.',
      );
    }
    return _saveAccion(accion, id: accion.idAccion, activo: activo);
  }

  Future<String> _saveAccion(
    Acciones accion, {
    int? id,
    required String activo,
  }) async {
    final token = await _session.readToken();
    if (token == null || token.trim().isEmpty) {
      throw const AuthException('Inicia sesion para guardar el catalogo.');
    }

    final body = {
      'Id': id?.toString() ?? '0',
      'Catalog': 'acciones',
      'CatalogConcepts': [
        if (id != null) {'Key': 'id_accion', 'Value': id},
        {'Key': 'desc_accion', 'Value': accion.descAccion},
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
        throw const AuthException('No fue posible guardar la accion.');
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
