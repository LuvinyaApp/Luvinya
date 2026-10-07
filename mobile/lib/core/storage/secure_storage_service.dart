// Dosya: lib/core/storage/secure_storage_service.dart
// Amaç: JWT token ve kritik kimlik bilgilerini yerel depolamada saklar.
// Backend bağı: docs/api-contract.md Bölüm 1 (Token key: jwt)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Depolama sağlayıcısı (Riverpod Provider).
final secureStorageServiceProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

/// Cihazın yerel depolama alanını kullanan oturum saklama servisi.
///
/// NEDEN: Hem Android'de hem Windows masaüstünde ATL/C++ derleme hatası olmadan
/// çapraz platform çalışabilmesi için SharedPreferences altyapısı kullanılmıştır.
class SecureStorageService {
  // NEDEN: AGENTS.md madde 12 gereği anahtar adı kesinlikle 'jwt' olmalıdır.
  static const String _tokenKey = 'jwt';
  static const String _userIdKey = 'userId';
  static const String _userSignKey = 'userSign';

  /// SharedPreferences örneğini asenkron alır.
  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  /// JWT token'ı hafızaya kaydeder.
  Future<void> saveToken(String token) async {
    final prefs = await _prefs;
    await prefs.setString(_tokenKey, token);
  }

  /// Kayıtlı JWT token'ı getirir, yoksa null döner.
  Future<String?> getToken() async {
    final prefs = await _prefs;
    return prefs.getString(_tokenKey);
  }

  /// Kullanıcının oturum bilgilerini saklar (userId ve sign).
  Future<void> saveUserMeta({required String userId, required String sign}) async {
    final prefs = await _prefs;
    await prefs.setString(_userIdKey, userId);
    await prefs.setString(_userSignKey, sign);
  }

  /// Kayıtlı kullanıcı ID'sini getirir.
  Future<String?> getUserId() async {
    final prefs = await _prefs;
    return prefs.getString(_userIdKey);
  }

  /// Kayıtlı burç bilgisini getirir (örn: 'taurus').
  Future<String?> getUserSign() async {
    final prefs = await _prefs;
    return prefs.getString(_userSignKey);
  }

  /// Çıkış yapıldığında tüm anahtarları temizler.
  Future<void> clearAuth() async {
    final prefs = await _prefs;
    await prefs.remove(_tokenKey);
    await prefs.remove(_userIdKey);
    await prefs.remove(_userSignKey);
  }
}
