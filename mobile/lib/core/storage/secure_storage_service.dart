// Dosya: lib/core/storage/secure_storage_service.dart
// Amaç: JWT token ve kritik kimlik bilgilerini yerel depolamada saklar.
// Backend bağı: docs/api-contract.md Bölüm 1 (Token key: jwt)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Depolama sağlayıcısı (Riverpod Provider).
final secureStorageServiceProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

/// Cihazın şifreli donanım alanını (Android Keystore) kullanan oturum saklama servisi.
///
/// NEDEN: AGENTS.md Madde 12.2 kuralı gereği token'lar düz SharedPreferences yerine
/// Android Keystore / EncryptedSharedPreferences ile şifreli olarak saklanır.
class SecureStorageService {
  // NEDEN: AGENTS.md madde 12 gereği anahtar adı kesinlikle 'jwt' olmalıdır.
  static const String _tokenKey = 'jwt';
  static const String _userIdKey = 'userId';
  static const String _userSignKey = 'userSign';

  final FlutterSecureStorage _storage;

  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(
                encryptedSharedPreferences: true,
              ),
            );

  /// JWT token'ı güvenli hafızaya kaydeder.
  Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  /// Kayıtlı JWT token'ı getirir, yoksa null döner.
  Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  /// Kullanıcının oturum bilgilerini saklar (userId ve sign).
  Future<void> saveUserMeta({required String userId, required String sign}) async {
    await _storage.write(key: _userIdKey, value: userId);
    await _storage.write(key: _userSignKey, value: sign);
  }

  /// Kayıtlı kullanıcı ID'sini getirir.
  Future<String?> getUserId() async {
    return await _storage.read(key: _userIdKey);
  }

  /// Kayıtlı burç bilgisini getirir (örn: 'taurus').
  Future<String?> getUserSign() async {
    return await _storage.read(key: _userSignKey);
  }

  /// Çıkış yapıldığında tüm anahtarları temizler.
  Future<void> clearAuth() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userIdKey);
    await _storage.delete(key: _userSignKey);
  }
}
