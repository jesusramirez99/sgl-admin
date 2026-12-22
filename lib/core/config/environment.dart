import 'package:flutter/foundation.dart';

class Environment {
  Environment._();

  static const production = bool.fromEnvironment('PRODUCTION');
  static const developmentBaseUrl = 'http://10.10.76.150/cilDev/api';
  static const productionBaseUrl = 'http://10.10.76.150/cil/api';
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: production ? productionBaseUrl : developmentBaseUrl,
  );
  static const secretKey = String.fromEnvironment(
    'MI_CLAVE_SECRETA',
    defaultValue: kDebugMode && !production ? 'clave-local' : '',
  );

  static Uri apiUri(String path, {Map<String, String>? queryParameters}) {
    final base = Uri.parse(baseUrl.endsWith('/') ? baseUrl : '$baseUrl/');
    return base.resolve(path).replace(queryParameters: queryParameters);
  }
}
