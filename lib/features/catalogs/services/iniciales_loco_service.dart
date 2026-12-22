import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/config/environment.dart';
import '../../../core/services/session_storage.dart';
import '../../login/models/auth_exception.dart';
import '../models/iniciales_loco.dart';

class InicialesLocoService {
  InicialesLocoService({http.Client? client, SessionStorage? session})
    : _client = client ?? http.Client(),
      _ownsClient = client == null,
      _session = session ?? SessionStorage();

  final http.Client _client;
  final bool _ownsClient;
  final SessionStorage _session;

  Future<String> createInicialLoco({required String descInicialLoco}) =>
      _saveInicialLoco(descInicialLoco: descInicialLoco.trim(), activo: '1');

  Future<String> updateInicialLoco(InicialesLoco inicial) => _saveInicialLoco(
    id: inicial.idInicialLoco,
    descInicialLoco: inicial.descInicialLoco,
    activo: inicial.activo,
  );

  Future<String> setInicialLocoStatus(InicialesLoco inicial, String activo) {
    if (activo != '0' && activo != '1') {
      throw ArgumentError.value(activo, 'activo', 'Estatus no valido.');
    }
    return _saveInicialLoco(
      id: inicial.idInicialLoco,
      descInicialLoco: inicial.descInicialLoco,
      activo: activo,
    );
  }

  Future<String> _saveInicialLoco({
    int? id,
    required String descInicialLoco,
    required String activo,
  }) async {
    if (descInicialLoco.trim().isEmpty) {
      throw ArgumentError.value(
        descInicialLoco,
        'descInicialLoco',
        'Descripcion requerida.',
      );
    }

    final token = await _session.readToken();
    if (token == null || token.trim().isEmpty) {
      throw const AuthException('Inicia sesion para guardar el catalogo.');
    }

    final body = {
      'Id': id?.toString() ?? '0',
      'Catalog': 'iniciales_locos',
      'CatalogConcepts': [
        if (id != null) {'Key': 'id_inicial_loco', 'Value': id},
        {'Key': 'desc_inicial_loco', 'Value': descInicialLoco},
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
        throw const AuthException(
          'No fue posible guardar la locomotora externa.',
        );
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
