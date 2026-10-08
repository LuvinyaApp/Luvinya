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
  static const String passwordLabel = 'Şifre';
  static const String passwordHint = '••••••••';
  static const String loginButton = 'Giriş Yap';
  static const String forgotPassword = 'Şifremi unuttum?';
  static const String forgotPasswordInfo =
      'Şifre sıfırlama bağlantısı e-postana gönderildi.';
  static const String noAccountYet = 'Henüz bir hesabın yok mu? ';
  static const String registerNow = 'Hemen Kaydol';
  static const String loginSuccess = 'Giriş başarılı, dingin alanına hoş geldin.';
  static const String loginErrorFallback =
      'E-posta veya şifre hatalı, lütfen kontrol et.';

  // Kayıt
  static const String registerTitle = 'Profilini Oluştur';
  static const String registerSubtitle = 'Gökyüzü ritmini seninle eşleştirelim.';
  static const String nameLabel = 'Adın / Nasıl seslenelim?';
  static const String nameHint = 'Örn: Merve';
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

  // Ana ekran (geçici dashboard)
  static const String homeGreetingFallback = 'Hoş Geldin';
  static const String homeEnergyNote = 'Bugün enerjin dengeli ve dingin.';
  static const String homeSunSign = 'GÜNEŞ BURCUN';
  static const String homeComingSoon =
      'Burç yorumları ve Yin-Yang enerji dengesi modülleri hazırlanıyor.';
  static const String logout = 'Oturumu Kapat';

  // Günlük burç
  static const String horoscopeTitle = 'Günlük Burç';
  static const String horoscopeEmpty = 'Bugünkü yorum henüz hazır değil.';
  static const String horoscopeScore = 'Gün skoru';
  static const String horoscopeLuckyColor = 'Uğurlu renk';
  static const String horoscopeLuckyNumber = 'Uğurlu sayı';

  // Enerji dengesi
  static const String energyTitle = 'Enerji Dengesi';
  static const String energyEmpty = 'Bugünkü enerji verisi bulunamadı.';
  static const String energyYin = 'Yin';
  static const String energyYang = 'Yang';
  static const String energyTipBalanced = 'dengeli';

  // I Ching
  static const String ichingTitle = 'I Ching';
  static const String ichingHint = 'Sorunu yaz (örn: Bugün önemli kararı vermeli miyim?)';
  static const String ichingCast = 'Sikke At';
  static const String ichingEmpty = 'Henüz kehanet çekilmedi, sorunu yazıp sikke at.';
  static const String ichingQuestionRequired = 'Lütfen önce sorunu yaz.';

  // Yoga
  static const String yogaTitle = 'Yoga Akışları';
  static const String yogaEmpty = 'Bu ruh haline uygun seans bulunamadı.';
  static const String yogaNoVideo = 'Video yok';
}
