# Tamamlanan Görevler Tarihçesi (Completed Tasks)

## 📅 2026-10-07
- [x] **Proje İskeleti & Kural Sözleşmesi:**
  - `AGENTS.md` oluşturuldu; katı frontend-backend sınırları belirlendi (Flutter=AI, Backend=İnsan).
  - `docs/api-contract.md` sözleşmesi tanımlandı (v1 MVP).
- [x] **Mobil Proje Başlangıcı (`mobile/`):**
  - Flutter projesi iskeleti oluşturuldu.
- [x] **Bulut Derleme (CI/CD) & Mobil İş Akışı:**
  - Telefonda yerel derleme yasaklandı (OOM ve aşırı ısınmayı önleme kararı).
  - `.github/workflows/build-apk.yml` oluşturuldu (GitHub Actions ile otomatik APK üretimi).
  - `scripts/get-apk.sh` yazıldı (Termux üzerinden tek komutla telefonun İndirilenler klasörüne APK indirme ve kurulum başlatma).
- [x] **Living Memory Bank (`brain/`) Kurulumu & 2.0 İleri Güçlendirmesi:**
  - İkinci beyin mimarisi kuruldu, bağlam, kararlar ve görev şablonları eklendi.
  - `brain/context/activeContext.md` (Canlı seans köprüsü - Working memory) entegre edildi.
  - `brain/context/learnings.md` (Episodik tecrübe kütüğü & tuzaklar) oluşturuldu.
  - `brain/mocks/` altına sözleşmeye %100 uyumlu 6 adet JSON yanıt şablonu yerleştirildi.
  - `scripts/verify-brain.sh` doğrulama otomasyonu yazıldı ve yeşil doğrulandı.
  - `AGENTS.md` ve `brain/README.md` yeni hafıza mimarisiyle güncellendi.

## 📅 2026-10-08
- [x] **Frontend Hijyen Sertleştirme (`ai/flutter-hijyen-duzen`):**
  - `pubspec.yaml` açıklaması düzeltildi, `hive` + `hive_flutter` eklendi.
  - `AppStrings` merkezi metin deposu, `core/utils` (hex renk + tarih) açıldı.
  - Mock üretimi `core/mocks/auth_mock_data.mock.dart` içine izole edildi, release'de mock kapalı (`kDebugMode`).
  - Dio 5sn timeout + `--dart-define=API_BASE_URL` desteği eklendi.
  - `*_controller.dart` -> `*_provider.dart` isim uyumu, `features/home/` ayrıştırıldı.
  - OTP FocusNode leak + ay çizimi ölü kod + substring NEDEN temizliği yapıldı.
  - `auth_repository_test.dart` + `core_utils_test.dart` iskeletleri, README + ADR-0005 yazıldı.
- [x] **Faz 1: Minimalist Auth, Onboarding & Güvenlik Altyapısı (`ai/flutter-auth-feature`):**
  - **Tasarım Sistemi:** Warm Ceramic & Sage Zen renk ve editoryal tipografi sistemi (`app_colors.dart`, `app_typography.dart`, `app_theme.dart`) kuruldu.
  - **Core & Ağ Altyapısı:** Riverpod, Dio tekil istemci, `flutter_secure_storage` (Android Keystore şifreli JWT depolama), API zarfı (`ApiResponse<T>`) ve `ApiPaths` oluşturuldu.
  - **Auth Modülü:** `RegisterRequestDto`, `LoginRequestDto`, `AuthResponseDto`, `UserSession`, `AuthRemoteDatasource`, `AuthRepositoryImpl`, `AuthController` Clean Architecture prensipleriyle kodlandı.
  - **Ekranlar & Akış:** `WelcomeScreen`, `LoginScreen`, `RegisterScreen` (Takvimli doğum tarihi seçici, 3 seçenekli cinsiyet seçici, göksel karşılama dialogu) ve oturum durumuna göre yönlendiren `AuthGate` hayata geçirildi.
  - **Sözleşme & Doğrulama:** `docs/api-contract.md` güncellendi, C# `RegisterRequest` DTO'su ile mobil DTO tam senkronize edildi.
  - **Test & CI:** `test/auth_dto_test.dart` ve `test/widget_test.dart` testleri yazıldı, GitHub Actions üzerinde APK bulut derlemesi başarıyla doğrulandı.
- [x] **Kayıt Sonrası E-Posta Doğrulama Kodu (OTP) Ekranı ve Akışı (`ai/flutter-auth-feature`):**
  - **Sözleşme & Mocks:** `docs/api-contract.md` içine `POST /api/auth/verify-email` ve `POST /api/auth/resend-code` eklendi, `brain/mocks/` altına mock şablonları yerleştirildi.
  - **Data & Domain:** `VerifyEmailRequestDto`, `ResendCodeRequestDto`, `AuthRemoteDatasource`, `AuthRepository` ve `AuthRepositoryImpl` (Contract-Ready Mock Fallback ile) kodlandı.
  - **Presentation:** 6 haneli taktil `OtpCodeInput` (otomatik odak ilerletme, backspace ile geri silme ve tek hamlede panodan yapıştırma desteği), 60 saniyelik geri sayım sayacı ve durum yöneticisi `EmailVerificationController` ile editoryal `EmailVerificationScreen` kodlandı.
  - **Navigasyon & Güvenlik:** `RegisterScreen` kayıt sonrasında oturumu bekletip kullanıcıyı doğrudan e-posta doğrulama ekranına yönlendirdi. Token yalnızca doğrulama başarılı olunca `flutter_secure_storage`'a yazıldı.
  - **Test & Doğrulama:** `test/email_verification_test.dart` birim testleri yazıldı, `./scripts/verify-brain.sh` sıfır hata/uyarı ile doğrulandı.


## 📅 2026-10-08 (kapanan dal: ai/flutter-date-format-slash)
- [x] Kesin YYYY/MM/DD tarih formatı kilitlendi; DateFormatter tireli formatları reddeder.
- [x] RegisterRequestDto, sözleşme v1 + backend UserRegisterDTO alanlarını taşıyacak şekilde zenginleştirildi (name/username + birthDate/date çifti).
- [x] Testler YYYY/MM/DD formatına göre güncellendi; verify-brain yeşil doğrulandı.
