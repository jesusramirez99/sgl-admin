import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/config/environment.dart';
import '../../../core/services/session_storage.dart';
import '../../login/models/auth_exception.dart';
import '../models/inspecciones.dart';

class InspeccionesServices {
  InspeccionesServices({http.Client? client, SessionStorage? session})
    : _client = client ?? http.Client(),
      _ownsClient = client == null,
      _session = session ?? SessionStorage();

  final http.Client _client;
  final bool _ownsClient;
  final SessionStorage _session;

  Future<String> createInspeccion(InspeccionDraft draft) => _saveInspeccion(
    requestId: '0',
    tipoInspeccion: draft.tipoInspeccion,
    descTipoInspeccion: draft.descTipoInspeccion,
    tiempoMeta: draft.tiempoMeta,
    activo: '1',
  );

  Future<String> updateInspeccion(Inspecciones inspeccion) => _saveInspeccion(
    id: inspeccion.idTipoInspeccion,
    requestId: inspeccion.idTipoInspeccion.toString(),
    tipoInspeccion: inspeccion.tipoInspeccion,
    descTipoInspeccion: inspeccion.descTipoInspeccion,
    tiempoMeta: inspeccion.tiempoMeta,
    activo: inspeccion.activo,
  );

  Future<String> setInspeccionStatus(Inspecciones inspeccion, String activo) {
    if (activo != '0' && activo != '1') {
      throw ArgumentError.value(
        activo,
        'activo',
        'Estatus de inspeccion no valido.',
      );
    }
    return _saveInspeccion(
      id: inspeccion.idTipoInspeccion,
      requestId: inspeccion.idTipoInspeccion.toString(),
      tipoInspeccion: inspeccion.tipoInspeccion,
      descTipoInspeccion: inspeccion.descTipoInspeccion,
      tiempoMeta: inspeccion.tiempoMeta,
      activo: activo,
    );
  }

  Future<String> _saveInspeccion({
    int? id,
    required String requestId,
    required String tipoInspeccion,
    required String descTipoInspeccion,
    required int tiempoMeta,
    required String activo,
  }) async {
    final token = await _session.readToken();
    if (token == null || token.trim().isEmpty) {
      throw const AuthException('Inicia sesion para guardar el catalogo.');
    }

    final body = {
      'Id': requestId,
      'Catalog': 'inspecciones',
      'CatalogConcepts': [
        if (id != null) {'Key': 'id_tipo_inspeccion', 'Value': id},
        {'Key': 'tipo_inspeccion', 'Value': tipoInspeccion},
        {'Key': 'desc_tipo_inspeccion', 'Value': descTipoInspeccion},
        {'Key': 'tiempo_meta', 'Value': tiempoMeta},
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
        throw const AuthException('No fue posible guardar la inspeccion.');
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
