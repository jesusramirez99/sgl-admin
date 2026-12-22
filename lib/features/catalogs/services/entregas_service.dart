import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/config/environment.dart';
import '../../../core/services/session_storage.dart';
import '../../login/models/auth_exception.dart';
import '../models/entregas.dart';

class EntregasService {
  EntregasService({http.Client? client, SessionStorage? session})
    : _client = client ?? http.Client(),
      _ownsClient = client == null,
      _session = session ?? SessionStorage();

  final http.Client _client;
  final bool _ownsClient;
  final SessionStorage _session;

  Future<String> createEntrega(Entregas entrega) =>
      _saveEntrega(requestId: '0', entrega: entrega, activo: '1');

  Future<String> updateEntrega(Entregas entrega) => _saveEntrega(
    id: entrega.idTipoEntrega,
    requestId: entrega.idTipoEntrega.toString(),
    entrega: entrega,
    activo: entrega.activo,
  );

  Future<String> setEntregaStatus(Entregas entrega, String activo) {
    if (activo != '0' && activo != '1') {
      throw ArgumentError.value(
        activo,
        'activo',
        'Estatus de entrega no valido.',
      );
    }
    return _saveEntrega(
      id: entrega.idTipoEntrega,
      requestId: entrega.idTipoEntrega.toString(),
      entrega: entrega,
      activo: activo,
    );
  }

  Future<String> _saveEntrega({
    int? id,
    required String requestId,
    required Entregas entrega,
    required String activo,
  }) async {
    final token = await _session.readToken();
    if (token == null || token.trim().isEmpty) {
      throw const AuthException('Inicia sesion para guardar el catalogo.');
    }

    final body = {
      'Id': requestId,
      'Catalog': 'entregas',
      'CatalogConcepts': [
        if (id != null) {'Key': 'id_tipo_entrega', 'Value': id},
        {'Key': 'desc_tipo_entrega', 'Value': entrega.descTipoEntrega},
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
        throw const AuthException('No fue posible guardar la entrega.');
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
