import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/config/environment.dart';
import '../../../core/services/session_storage.dart';
import '../../login/models/auth_exception.dart';
import '../models/banios.dart';

class BaniosService {
  BaniosService({http.Client? client, SessionStorage? session})
    : _client = client ?? http.Client(),
      _ownsClient = client == null,
      _session = session ?? SessionStorage();

  final http.Client _client;
  final bool _ownsClient;
  final SessionStorage _session;

  Future<String> createBanio(Banio banio) => _saveBanio(banio, activo: '1');

  Future<String> updateBanio(Banio banio) =>
      _saveBanio(banio, id: banio.idBanio, activo: banio.activo);

  Future<String> setBanioStatus(Banio banio, String activo) {
    if (activo != '0' && activo != '1') {
      throw ArgumentError.value(activo, 'activo', 'Estatus de baño no válido.');
    }
    return _saveBanio(banio, id: banio.idBanio, activo: activo);
  }

  Future<String> _saveBanio(
    Banio banio, {
    int? id,
    required String activo,
  }) async {
    final token = await _session.readToken();
    if (token == null || token.trim().isEmpty) {
      throw const AuthException('Inicia sesión para guardar el catálogo.');
    }

    final body = {
      'Id': id?.toString() ?? '0',
      'Catalog': 'banios',
      'CatalogConcepts': [
        if (id != null) {'Key': 'id_banio', 'Value': id},
        {'Key': 'desc_banio', 'Value': banio.descBanio},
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
          'La sesión no es válida. Inicia sesión de nuevo.',
        );
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw const AuthException('No fue posible guardar el baño.');
      }
      return utf8.decode(response.bodyBytes);
    } on TimeoutException {
      throw const AuthException('El servidor tardó demasiado en responder.');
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
