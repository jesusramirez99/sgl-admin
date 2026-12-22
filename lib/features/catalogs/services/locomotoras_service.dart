import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/config/environment.dart';
import '../../../core/services/session_storage.dart';
import '../../login/models/auth_exception.dart';
import '../models/locomotora.dart';

class LocomotorasService {
  LocomotorasService({http.Client? client, SessionStorage? session})
    : _client = client ?? http.Client(),
      _ownsClient = client == null,
      _session = session ?? SessionStorage();

  final http.Client _client;
  final bool _ownsClient;
  final SessionStorage _session;

  Future<String> createLocomotora({
    required String descLoco,
    required int fkMantenedor,
  }) => _saveLocomotora(
    descLoco: descLoco.trim(),
    fkMantenedor: fkMantenedor,
    activo: '1',
  );

  Future<String> updateLocomotora(Locomotora locomotora) => _saveLocomotora(
    id: locomotora.idLoco,
    descLoco: locomotora.descLoco,
    fkMantenedor: locomotora.fkMantenedor,
    activo: locomotora.activo,
  );

  Future<String> setLocomotoraStatus(Locomotora locomotora, String activo) {
    if (activo != '0' && activo != '1') {
      throw ArgumentError.value(
        activo,
        'activo',
        'Estatus de locomotora no valido.',
      );
    }
    return _saveLocomotora(
      id: locomotora.idLoco,
      descLoco: locomotora.descLoco,
      fkMantenedor: locomotora.fkMantenedor,
      activo: activo,
    );
  }

  Future<String> _saveLocomotora({
    int? id,
    required String descLoco,
    required int fkMantenedor,
    required String activo,
  }) async {
    if (descLoco.trim().isEmpty) {
      throw ArgumentError.value(descLoco, 'descLoco', 'Descripcion requerida.');
    }

    final token = await _session.readToken();
    if (token == null || token.trim().isEmpty) {
      throw const AuthException('Inicia sesion para guardar el catalogo.');
    }

    final body = {
      'Id': id?.toString() ?? '0',
      'Catalog': 'locomotoras',
      'CatalogConcepts': [
        if (id != null) {'Key': 'id_loco', 'Value': id},
        {'Key': 'desc_loco', 'Value': descLoco},
        {'Key': 'fk_mantenedor', 'Value': fkMantenedor},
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
        throw const AuthException('No fue posible guardar la locomotora.');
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
