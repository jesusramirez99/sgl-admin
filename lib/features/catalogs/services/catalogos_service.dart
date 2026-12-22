import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:sil/features/catalogs/models/locomotora.dart';
import 'package:sil/features/catalogs/models/mantenedor.dart';

import '../../../core/config/environment.dart';
import '../../../core/services/session_storage.dart';
import '../../login/models/auth_exception.dart';
import '../models/acciones.dart';
import '../models/cil.dart';
import '../models/empleados.dart';
import '../models/entregas.dart';
import '../models/inspecciones.dart';
import '../models/banios.dart';
import '../models/funcione.dart';
import '../models/iniciales_loco.dart';

class CatalogosService {
  CatalogosService({http.Client? client, SessionStorage? session})
    : _client = client ?? http.Client(),
      _ownsClient = client == null,
      _session = session ?? SessionStorage();

  final http.Client _client;
  final bool _ownsClient;
  final SessionStorage _session;

  Future<List<T>> getDataCatalogos<T>(String catalogo) async {
    final catalogType = switch (catalogo) {
      'cil' => Cil,
      'inspecciones' => Inspecciones,
      'entregas' => Entregas,
      'acciones' => Acciones,
      'banios' => Banio,
      'locomotoras' => Locomotora,
      'iniciales_locos' => InicialesLoco,
      'mantenedores' => Mantenedor,
      'funciones' => Funcione,
      _ => null,
    };
    if (catalogType == null) {
      throw ArgumentError.value(catalogo, 'catalogo', 'Catalogo no valido.');
    }
    if (T != dynamic && T != Object && T != catalogType) {
      throw ArgumentError.value(
        T,
        'T',
        'El tipo no corresponde al catalogo solicitado.',
      );
    }

    return _requestCatalog<T>(catalogo);
  }

  Future<List<Empleado>> getDataCatalogosEmpleado() async {
    final cil = await _session.readSelectedCil();
    debugPrint('CIL seleccionado: $cil');
    if (cil == null || cil.trim().isEmpty) {
      throw const AuthException(
        'Selecciona un CIL para consultar los empleados.',
      );
    }
    return _requestCatalog<Empleado>('empleados', cil: cil);
  }

  Future<List<T>> _requestCatalog<T>(String catalogo, {String? cil}) async {
    final token = await _session.readToken();
    if (token == null || token.trim().isEmpty) {
      throw const AuthException('Inicia sesion para consultar el catalogo.');
    }

    try {
      final response = await _client
          .post(
            Environment.apiUri(
              'getCatalogData',
              queryParameters: {
                'catalog': catalogo,
                if (cil != null) 'cil': cil,
              },
            ),
            headers: {
              'Authorization': 'Bearer $token',
              'Accept': 'application/json',
              if (cil != null) 'Content-Type': 'application/json',
            },
            body: cil == null ? null : '{}',
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 401 || response.statusCode == 403) {
        await _session.clear();
        throw const AuthException(
          'La sesion no es valida. Inicia sesion de nuevo.',
        );
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw const AuthException('No fue posible consultar el catalogo.');
      }

      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic> ||
          decoded['Catalog'] is! Map<String, dynamic>) {
        throw const FormatException('Respuesta de catalogos no valida.');
      }
      return _mapData(
        decoded['Catalog'] as Map<String, dynamic>,
        catalogo,
      ).cast<T>();
    } on TimeoutException {
      throw const AuthException('El servidor tardo demasiado en responder.');
    } on http.ClientException {
      throw const AuthException('No se pudo conectar con el servidor.');
    } on FormatException {
      throw const AuthException('El servidor devolvio un catalogo no valido.');
    }
  }

  List<Object> _mapData(Map<String, dynamic> catalogData, String tipo) {
    final Object Function(Map<String, dynamic>) fromJson = switch (tipo) {
      'cil' => Cil.fromJson,
      'inspecciones' => Inspecciones.fromJson,
      'entregas' => Entregas.fromJson,
      'acciones' => Acciones.fromJson,
      'banios' => Banio.fromJson,
      'empleados' => Empleado.fromJson,
      'iniciales_locos' => InicialesLoco.fromJson,
      'locomotoras' => Locomotora.fromJson,
      'mantenedores' => Mantenedor.fromJson,
      'funciones' => Funcione.fromJson,
      _ => throw ArgumentError.value(tipo, 'tipo', 'Catalogo no valido.'),
    };
    final items = catalogData[tipo];
    if (items is! List || items.any((item) => item is! Map<String, dynamic>)) {
      final nombre = tipo == 'cil' ? 'CIL' : tipo;
      throw FormatException('El catalogo de $nombre no es valido.');
    }
    return items.cast<Map<String, dynamic>>().map(fromJson).toList();
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
