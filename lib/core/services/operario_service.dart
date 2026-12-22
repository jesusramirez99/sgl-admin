import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as aes;

import '../config/environment.dart';

class OperarioService {
  OperarioService({String secretKey = Environment.secretKey})
    : _secretKey = secretKey;

  final String _secretKey;

  void validateConfiguration() {
    if (_secretKey.isEmpty) {
      throw StateError('Configura MI_CLAVE_SECRETA antes de iniciar sesion.');
    }
  }

  String encrypt(String data) {
    validateConfiguration();
    final random = Random.secure();
    final salt = Uint8List.fromList(
      List<int>.generate(8, (_) => random.nextInt(256)),
    );
    final parameters = _deriveKeyAndIv(salt);
    final cipher = aes.Encrypter(
      aes.AES(parameters.key, mode: aes.AESMode.cbc, padding: 'PKCS7'),
    );
    final encrypted = cipher.encrypt(jsonEncode(data), iv: parameters.iv);
    return base64Encode([
      ...ascii.encode('Salted__'),
      ...salt,
      ...encrypted.bytes,
    ]);
  }

  String decrypt(String encryptedData) {
    validateConfiguration();
    final bytes = base64Decode(encryptedData);
    if (bytes.length < 32 ||
        (bytes.length - 16) % 16 != 0 ||
        ascii.decode(bytes.sublist(0, 8), allowInvalid: true) != 'Salted__') {
      throw const FormatException('Formato de cifrado CryptoJS no valido.');
    }

    final parameters = _deriveKeyAndIv(bytes.sublist(8, 16));
    final cipher = aes.Encrypter(
      aes.AES(parameters.key, mode: aes.AESMode.cbc, padding: 'PKCS7'),
    );
    final plaintext = cipher.decrypt(
      aes.Encrypted(Uint8List.fromList(bytes.sublist(16))),
      iv: parameters.iv,
    );
    final decoded = jsonDecode(plaintext);
    if (decoded is! String) {
      throw const FormatException('El valor descifrado debe ser texto.');
    }
    return decoded;
  }

  ({aes.Key key, aes.IV iv}) _deriveKeyAndIv(List<int> salt) {
    final password = utf8.encode(_secretKey);
    final derived = <int>[];
    var previous = <int>[];
    while (derived.length < 48) {
      previous = md5.convert([...previous, ...password, ...salt]).bytes;
      derived.addAll(previous);
    }
    return (
      key: aes.Key(Uint8List.fromList(derived.sublist(0, 32))),
      iv: aes.IV(Uint8List.fromList(derived.sublist(32, 48))),
    );
  }
}
