// Dosya: lib/core/constants/app_strings.dart
// Amaç: Türkçe kullanıcı metinlerinin tek merkezi deposu (koda gömme yasağına uyum).
// Backend bağı: Yok (UI metinleri, ileride l10n'e taşınacak).
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

/// Kullanıcıya gösterilen tüm Türkçe metinler.
///
/// NEDEN: AGENTS.md Madde 11 gereği Türkçe metinler widget içine gömülmez,
/// çoklu dil hazırlığı için tek dosyada toplanır.
abstract final class AppStrings {
  // Genel
  static const String appName = 'Luvinya';
  static const String retry = 'Tekrar dene';
  static const String genericError = 'Bir hata oldu, tekrar dene';
  static const String noConnection = 'İnternet bağlantınızı kontrol edin';
  static const String lastCachedData = 'Önbellekteki son veri';
  static const String tooManyRequests =
      'Çok fazla istek gönderildi, lütfen biraz bekle.';
  // NEDEN: Backend'de henüz tanımlı olmayan uç noktalara (resend-code vb.)
  // gelen 404'ler için kullanıcıya dönük temiz mesaj.
  static const String endpointNotAvailable =
      'Bu özellik şu anda aktif değil, birazdan tekrar dene.';

  // Karşılama
  static const String welcomeTitle = 'Luvinya';
  static const String welcomeSubtitle = 'MODERN YAŞAM İÇİN İÇSEL REHBERLİK';
  static const String welcomeQuote =
      '"Bedenin ritmiyle gökyüzünün dengesi buluştuğunda, içsel dinginlik başlar."';
  static const String welcomeModules = 'ASTROLOJİ • YİN-YANG • YOGA • I CHING';
  static const String startJourney = 'Yolculuğa Başla';
  static const String alreadyHaveAccount = 'Zaten bir hesabım var';

  // Giriş
  static const String loginTitle = 'Yeniden Hoş Geldin';
  static const String loginSubtitle = 'Dingin alanına güvenle giriş yap.';
  static const String emailLabel = 'E-posta Adresi';
  static const String emailHint = 'ornek@email.com';
  // NEDEN: Backend girişi kullanıcı adıyla yapar (UserManager.GirisYap sadece
  // Username alanına bakar), e-posta ile eşleşme yoktur.
  static const String usernameLabel = 'Kullanıcı Adı';
  static const String usernameHint = 'Kayıtta kullandığın kullanıcı adın';
  static const String passwordLabel = 'Şifre';
  static const String passwordHint = '••••••••';
  static const String loginButton = 'Giriş Yap';
  static const String forgotPassword = 'Şifremi unuttum?';
  static const String forgotPasswordTitle = 'Şifreni Sıfırla';
  static const String forgotPasswordSubtitle =
      'Kayıtlı e-posta adresini gir, 6 haneli sıfırlama kodunu gönderelim.';
  static const String forgotPasswordButton = 'Sıfırlama Kodu Gönder';
  static const String forgotPasswordSuccess =
      'Sıfırlama kodu e-postana gönderildi. Gelen 6 haneli kodu gir.';
  static const String forgotPasswordErrorFallback =
      'Sıfırlama kodu gönderilemedi, e-postayı kontrol et.';
  static const String resetPasswordTitle = 'Yeni Şifre Belirle';
  static const String resetPasswordSubtitle =
      'E-postana gelen 6 haneli kodu ve yeni şifreni gir.';
  static const String resetCodeLabel = 'Sıfırlama Kodu';
  static const String resetCodeHint = '6 haneli kod';
  static const String newPasswordLabel = 'Yeni Şifre';
  static const String newPasswordHint = 'En az 6 karakter';
  static const String resetPasswordButton = 'Şifremi Güncelle';
  static const String resetPasswordSuccess =
      'Şifren güncellendi. Yeni şifrenle giriş yapabilirsin.';
  static const String resetPasswordErrorFallback =
      'Şifre güncellenemedi, kodu ve bilgileri kontrol et.';
  static const String noAccountYet = 'Henüz bir hesabın yok mu? ';
  static const String registerNow = 'Hemen Kaydol';
  static const String loginSuccess = 'Giriş başarılı, dingin alanına hoş geldin.';
  static const String loginErrorFallback =
      'Kullanıcı adı veya şifre hatalı, lütfen kontrol et.';

  // Kayıt
  static const String registerTitle = 'Profilini Oluştur';
  static const String registerSubtitle = 'Gökyüzü ritmini seninle eşleştirelim.';
  // NEDEN: Kayıttaki ilk alan gerçek isim (display name) DEĞİL, backend'deki
  // unique `username` alanıdır (UserManager.KullaniciMusaitMi benzersizliği
  // denetler). Her kişide tek olur, girişte de aynısı istenir.
  // TODO(BACKEND): Pending (Redis) aşamasındaki username çakışması da
  // KullaniciMusaitMi içinde kontrol edilirse çift kayıt yarışı kapanır.
  static const String registerUsernameHint = 'Örn: merve.07 — herkeste tek olur';
  static const String usernameEmpty = 'Lütfen kullanıcı adını gir.';
  // NEDEN: Backend sözleşmesi Username için min 2 ister (docs/api-contract.md
  // Bölüm 1: `Username (min 2, unique)`); istemci önden aynı sınırı uygular.
  static const String usernameTooShort =
      'Kullanıcı adı en az 2 karakter olmalı.';
  static const String usernameInvalidChars =
      'Sadece harf, rakam, nokta ve alt çizgi kullanabilirsin.';
  static const String usernameTakenFallback =
      'Bu kullanıcı adı daha önce alınmış, lütfen başka bir tane dene.';
  static const String celestialProfile = 'GÖKSEL PROFİL';
  static const String birthDateLabel = 'Doğum Tarihi *';
  static const String birthDateHint = 'YYYY/MM/DD (Seçmek için dokun)';
  static const String genderLabel = 'CİNSİYET *';
  static const String haveAccount = 'Zaten bir hesabın var mı? ';
  static const String loginLink = 'Giriş Yap';
  static const String birthDateRequired = 'Lütfen doğum tarihini seç.';
  static const String registerErrorFallback =
      'Kayıt oluşturulamadı, lütfen bilgileri kontrol et.';

  // E-posta doğrulama
  static const String verifyTitle = 'E-Postanı Doğrula';
  static const String verifyLead = 'Göksel profilini aktifleştirmek için ';
  static const String verifyTail = ' adresine gönderilen 6 haneli kodu gir.';
  static const String changeEmail = 'E-posta adresini değiştir';
  static const String verifyButton = 'Doğrula ve Başla';
  static const String codeIncomplete = 'Lütfen 6 haneli kodu eksiksiz gir.';
  static const String codeInvalid =
      'Doğrulama kodu geçersiz veya süresi dolmuş.';
  static const String codeResent = 'Yeni doğrulama kodu e-postana gönderildi.';
  static const String codeResendFail =
      'Kod tekrar gönderilemedi. Lütfen biraz bekleyip tekrar dene.';
  static const String codeSending = 'Kod Gönderiliyor...';
  static const String codeResend = 'Kodu Tekrar Gönder';
  static const String verifiedTitle = 'Hesabın Doğrulandı';
  // NEDEN: Backend verify-email yanıtında burç (sign) döndürmez; karşılama
  // metni burçsuz hazırlandı.
  // TODO(BACKEND): Backend sign ürettiğinde bu metin güncellenecek.
  static const String verifiedBody =
      'Göksel profilin aktif edildi.\nArtık Luvinya alanına geçebilirsin ✦';
  static const String registerSuccessInfo =
      'Kayıt talebin alındı! E-postana gönderdiğimiz 6 haneli kodu gir.';

  // Ana ekran (geçici dashboard)
  static const String homeGreetingFallback = 'Hoş Geldin';
  static const String homeEnergyNote = 'Bugün enerjin dengeli ve dingin.';
  static const String homeSunSign = 'GÜNEŞ BURCUN';
  // NEDEN: Backend henüz burç (sign) üretmediği için kartta yer tutucu metin
  // kullanılır. TODO(BACKEND): Horoscope modülü açıldığında gerçek burç gelecek.
  static const String homeSunSignPending = 'Yakında';
  static const String homeComingSoon =
      'Burç yorumları ve Yin-Yang enerji dengesi modülleri hazırlanıyor.';
  static const String logout = 'Oturumu Kapat';
}
