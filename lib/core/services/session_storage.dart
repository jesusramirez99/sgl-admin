import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'operario_service.dart';

class SessionStorage {
  SessionStorage({
    FlutterSecureStorage storage = const FlutterSecureStorage(),
    OperarioService? operarioService,
  }) : _storage = storage,
       _operarioService = operarioService ?? OperarioService();

  final FlutterSecureStorage _storage;
  final OperarioService _operarioService;

  void validateConfiguration() => _operarioService.validateConfiguration();

  Future<void> guardarNoEmpleado(String noEmpleado) => _storage.write(
    key: 'NoEmpleado',
    value: _operarioService.encrypt(noEmpleado),
  );

  Future<String?> readNoEmpleado() async {
    final value = await _storage.read(key: 'NoEmpleado');
    return value == null ? null : _operarioService.decrypt(value);
  }

  Future<void> guardarToken(String token) =>
      _storage.write(key: 'token', value: token);

  Future<String?> readToken() => _storage.read(key: 'token');

  Future<void> guardarFuncion(String funcion) =>
      _storage.write(key: 'funcion', value: _operarioService.encrypt(funcion));

  Future<String?> readFuncion() async {
    final value = await _storage.read(key: 'funcion');
    return value == null ? null : _operarioService.decrypt(value);
  }

  Future<void> guardarCil(String cil) =>
      _storage.write(key: 'CIL', value: _operarioService.encrypt(cil));

  Future<String?> readSelectedCil() async {
    final value = await _storage.read(key: 'CIL');
    return value == null ? null : _operarioService.decrypt(value);
  }

  Future<void> clearSelectedCil() => _storage.delete(key: 'CIL');

  Future<void> clear() async {
    await Future.wait([
      _storage.delete(key: 'NoEmpleado'),
      _storage.delete(key: 'token'),
      _storage.delete(key: 'funcion'),
      clearSelectedCil(),
      _storage.delete(key: 'CILES'),
    ]);
  }
}
