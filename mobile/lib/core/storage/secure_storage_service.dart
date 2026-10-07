// Dosya: lib/core/storage/secure_storage_service.dart
// Amaç: JWT token ve kritik kimlik bilgilerini şifreli güvenli depolamada saklar.
// Backend bağı: docs/api-contract.md Bölüm 1 (Token key: jwt)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Güvenli depolama sağlayıcısı (Riverpod Provider).
final secureStorageServiceProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService(const FlutterSecureStorage());
});

/// Cihazın donanımsal şifreli alanını kullanan depolama servisi.
class SecureStorageService {
  final FlutterSecureStorage _storage;

  // NEDEN: AGENTS.md madde 12 gereği anahtar adı kesinlikle 'jwt' olmalıdır.
  static const String _tokenKey = 'jwt';
  static const String _userIdKey = 'userId';
  static const String _userSignKey = 'userSign';

  SecureStorageService(this._storage);

  /// JWT token'ı güvenli hafızaya kaydeder.
  Future<void> saveToken(String token) async {
    // NEDEN: Güvenlik kuralı gereği token asla konsola loglanmaz.
    await _storage.write(key: _tokenKey, value: token);
  }

  /// Kayıtlı JWT token'ı getirir, yoksa null döner.
  Future<String?> getToken() async {
    return _storage.read(key: _tokenKey);
  }

  /// Kullanıcının oturum bilgilerini saklar (userId ve sign).
  Future<void> saveUserMeta({required String userId, required String sign}) async {
    await _storage.write(key: _userIdKey, value: userId);
    await _storage.write(key: _userSignKey, value: sign);
  }

  /// Kayıtlı kullanıcı ID'sini getirir.
  Future<String?> getUserId() async {
    return _storage.read(key: _userIdKey);
  }

  /// Kayıtlı burç bilgisini getirir (örn: 'taurus').
  Future<String?> getUserSign() async {
    return _storage.read(key: _userSignKey);
  }

  /// Çıkış yapıldığında tüm anahtarları temizler.
  Future<void> clearAuth() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userIdKey);
    await _storage.delete(key: _userSignKey);
  }
}
