# Canlı Oturum Bağlamı (Active Context - Working Memory)

> **Amaç:** Her yeni oturumda veya chat değişiminde AI Agent'ın sıfır bağlam kaybıyla anında işe devam edebilmesini sağlayan canlı çalışma hafızasıdır. Her seansın başında ve sonunda güncellenir.

---

## 🎯 Şu Anki Aktif Odak
- **Faz / Konu:** Kayıt Sonrası E-Posta Doğrulama Kodu (OTP) Akışı ve Ekranı Geliştirme
- **Aktif Dal:** `ai/flutter-auth-feature`
- **Sırada:** API Sözleşmesi Güncellemesi, DTO'lar, OTP UI Bileşenleri, Geri Sayım Sayacı ve Mock Fallback
- **Aktif Çalışılan Dosyalar:**
  - `docs/api-contract.md`
  - `mobile/lib/core/constants/api_paths.dart`
  - `mobile/lib/features/auth/data/models/*`
  - `mobile/lib/features/auth/data/datasources/auth_remote_datasource.dart`
  - `mobile/lib/features/auth/data/repositories/auth_repository_impl.dart`
  - `mobile/lib/features/auth/domain/repositories/auth_repository.dart`
  - `mobile/lib/features/auth/presentation/controllers/*`
  - `mobile/lib/features/auth/presentation/screens/email_verification_screen.dart`
  - `mobile/lib/features/auth/presentation/screens/register_screen.dart`
  - `mobile/lib/features/auth/presentation/widgets/otp_code_input.dart`
  - `mobile/test/email_verification_test.dart`

---

## 🕒 Son 3 Adımda Ne Yapıldı?
1. **E-Posta Doğrulama Sözleşmesi ve DTO'lar Tamamlandı:** `docs/api-contract.md` içine `POST /api/auth/verify-email` ve `POST /api/auth/resend-code` eklendi, DTO modelleri ve `AuthRepository` katmanları hazırlandı.
2. **OTP Ekranı ve Widget'ları Kodlandı:** 6 haneli `OtpCodeInput` (otomatik odak, geri silme, pano yapıştırma), 60 saniyelik geri sayımlı `EmailVerificationController` ve `EmailVerificationScreen` Warm Ceramic & Zen dilinde tamamlandı.
3. **Akış Entegrasyonu & Testler:** `RegisterScreen` kayıt sonrası doğrudan e-posta doğrulama ekranına yönlendirildi; DTO ve controller testleri `test/email_verification_test.dart` içine yazıldı ve `./scripts/verify-brain.sh` ile başarıyla doğrulandı.

---

## ⏭️ Sıradaki Acil Adımlar (Immediate Next Steps)
1. [x] `./scripts/verify-brain.sh` ile hafıza bankası ve kural denetimi çalıştırma.
2. [ ] Değişiklikleri Conventional Commit ile kaydetme ve `origin ai/flutter-auth-feature` dalına pushlama.
3. [ ] GitHub Actions CI hattı üzerinden APK derlemesini doğrulama.
4. [ ] `gh pr create` ile PR oluşturma.

---

## ⚠️ Aktif Blokajlar & Risk Notları
- **Backend Durumu:** C# API henüz canlıda olmadığı için `AuthRepositoryImpl` içerisinde akıllı fallback devrede; kayıt ve giriş akışları cihazda sorunsuz test edilebilir durumdadır.
- **Termux Kısıtı:** Telefonda yerel Gradle/APK build çalıştırılmayacak; bulutta GitHub Actions kullanılacak.
