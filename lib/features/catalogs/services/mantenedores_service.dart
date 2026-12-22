import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/config/environment.dart';
import '../../../core/services/session_storage.dart';
import '../../login/models/auth_exception.dart';
import '../models/mantenedor.dart';

class MantenedoresService {
  MantenedoresService({http.Client? client, SessionStorage? session})
    : _client = client ?? http.Client(),
      _ownsClient = client == null,
      _session = session ?? SessionStorage();

  final http.Client _client;
  final bool _ownsClient;
  final SessionStorage _session;

  Future<String> createMantenedor({required String descMantenedor}) =>
      _saveMantenedor(descMantenedor: descMantenedor.trim(), activo: '1');

  Future<String> updateMantenedor(Mantenedor mantenedor) => _saveMantenedor(
    id: mantenedor.idMantenedor,
    descMantenedor: mantenedor.descMantenedor,
    activo: mantenedor.activo,
  );

  Future<String> setMantenedorStatus(Mantenedor mantenedor, String activo) {
    if (activo != '0' && activo != '1') {
      throw ArgumentError.value(
        activo,
        'activo',
        'Estatus de mantenedor no valido.',
      );
    }
    return _saveMantenedor(
      id: mantenedor.idMantenedor,
      descMantenedor: mantenedor.descMantenedor,
      activo: activo,
    );
  }

  Future<String> _saveMantenedor({
    int? id,
    required String descMantenedor,
    required String activo,
  }) async {
    if (descMantenedor.trim().isEmpty) {
      throw ArgumentError.value(
        descMantenedor,
        'descMantenedor',
        'Descripcion requerida.',
      );
    }

    final token = await _session.readToken();
    if (token == null || token.trim().isEmpty) {
      throw const AuthException('Inicia sesion para guardar el catalogo.');
    }

    final body = {
      'Id': id?.toString() ?? '0',
      'Catalog': 'mantenedores',
      'CatalogConcepts': [
        if (id != null) {'Key': 'id_mantenedor', 'Value': id},
        {'Key': 'desc_mantenedor', 'Value': descMantenedor},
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
        throw const AuthException('No fue posible guardar el mantenedor.');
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
