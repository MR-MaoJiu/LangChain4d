import 'dart:convert';
import 'package:crypto/crypto.dart';

/// 加密服务
class EncryptionService {
  /// 加密 API 密钥
  static String encryptApiKey(String apiKey, String secretKey) {
    final key = utf8.encode(secretKey);
    final bytes = utf8.encode(apiKey);
    final hmac = Hmac(sha256, key);
    final digest = hmac.convert(bytes);
    return digest.toString();
  }

  /// 哈希数据
  static String hashData(String data) {
    final bytes = utf8.encode(data);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
}
