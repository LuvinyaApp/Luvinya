// Dosya: lib/features/auth/domain/entities/user_session.dart
// Amaç: Uygulama içinde taşınan oturum açmış kullanıcı varlığı (Entity).
// Backend bağı: Auth yanıt verilerinin UI katmanındaki saf temsili.
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

/// Aktif kullanıcı oturumu varlığı.
///
/// NEDEN: Backend login/verify-email yanıtlarında burç (sign) DÖNDÜRMEZ;
/// bu yüzden sign opsiyoneldir ve oturum doğruluğu sadece token'a bağlıdır.
/// TODO(BACKEND): Backend sign ürettiğinde (veya horoscope modülü açıldığında)
/// alan yeniden zorunlu hale getirilecek.
class UserSession {
  final String userId;
  final String token;
  final String? sign;
  final String? name;

  const UserSession({
    required this.userId,
    required this.token,
    this.sign,
    this.name,
  });

  /// Kullanıcının oturumu geçerli mi?
  ///
  /// NEDEN: userId backend'den doğrudan gelmediği (JWT'ten çıkarıldığı) için
  /// oturum geçerliliğinin tek garantörü taşınan access token'dır.
  bool get isAuthenticated => token.isNotEmpty;
}
