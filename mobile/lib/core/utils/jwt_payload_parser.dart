// Dosya: lib/core/utils/jwt_payload_parser.dart
// Amaç: JWT token'ın payload bölümündeki claim'leri güvenli şekilde okumak.
// Backend bağı: TokenService.CreateToken (claims: nameid, unique_name, email)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'dart:convert';

/// JWT claim okuma yardımcıları.
///
/// NEDEN: Backend login/verify-email yanıtında userId döndürmez; userId yalnızca
/// access token'ın payload'ındaki `nameid` claim'inde bulunur (bkz
/// backend/Service/TokenService.cs). Bu parse sonucu sadece UI/oturum
/// eşleştirmesi içindir, yetkilendirme kararı backend'de verilir.
abstract final class JwtPayloadParser {
  /// [token] payload'ındaki claim'leri harita olarak döndürür.
  ///
  /// Token bozuksa veya payload okunamıyorsa boş harita döner (exception fırlatmaz).
  static Map<String, dynamic> claimsOf(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return const {};

      // NEDEN: Base64Url padding'siz olabilir; decode öncesi tamamlanır.
      final normalized = base64Url.normalize(parts[1]);
      final decoded = jsonDecode(utf8.decode(base64Url.decode(normalized)));
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {
      // NEDEN: Bozuk token sessizce yutulur; oturum doğruluğu backend'de sınanır.
    }
    return const {};
  }

  /// Token'daki kullanıcı id claim'ini (`nameid`) okur, yoksa boş string döner.
  static String userIdOf(String token) {
    final claims = claimsOf(token);
    final value = claims['nameid'] ?? claims['Nameid'] ?? claims['sub'];
    if (value is String) return value;
    if (value is int) return value.toString();
    return '';
  }
}
