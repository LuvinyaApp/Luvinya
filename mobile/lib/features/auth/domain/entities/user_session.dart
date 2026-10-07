// Dosya: lib/features/auth/domain/entities/user_session.dart
// Amaç: Uygulama içinde taşınan oturum açmış kullanıcı varlığı (Entity).
// Backend bağı: Auth response verilerinin UI katmanındaki saf temsili.
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

/// Aktif kullanıcı oturumu varlığı.
class UserSession {
  final String userId;
  final String token;
  final String sign;
  final String? name;

  const UserSession({
    required this.userId,
    required this.token,
    required this.sign,
    this.name,
  });

  /// Kullanıcının oturumu geçerli mi?
  bool get isAuthenticated => token.isNotEmpty && userId.isNotEmpty;
}
