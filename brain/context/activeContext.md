# Canlı Oturum Bağlamı (Active Context - Working Memory)

> **Amaç:** Her yeni oturumda veya chat değişiminde AI Agent'ın sıfır bağlam kaybıyla anında işe devam edebilmesini sağlayan canlı çalışma hafızasıdır. Her seansın başında ve sonunda güncellenir.

---

## 🎯 Şu Anki Aktif Odak
- **Faz / Konu:** Minimalist Auth & Onboarding (Giriş, Kayıt ve Karşılama) Tamamlandı
- **Aktif Dal:** `ai/flutter-auth-feature`
- **Sırada:** Git Commit, Uzak Depoya Push, GitHub Actions CI Derlemesi ve PR Süreci
- **Aktif Çalışılan Dosyalar:**
  - `mobile/pubspec.yaml`
  - `mobile/lib/core/theme/*`
  - `mobile/lib/core/network/*`
  - `mobile/lib/core/storage/*`
  - `mobile/lib/features/auth/**/*`
  - `mobile/lib/main.dart`
  - `mobile/test/auth_dto_test.dart`

---

## 🕒 Son 3 Adımda Ne Yapıldı?
1. **Tasarım Sistemi:** Warm Ceramic & Sage Zen minimalist editoryal tasarım sistemi (`app_colors.dart`, `app_typography.dart`, `app_theme.dart`) kuruldu.
2. **Core & Auth Mimarisi:** Riverpod, Dio HTTP client, `flutter_secure_storage` (JWT) ve 'Contract-Ready Mock Fallback' destekli çift modlu `AuthRepositoryImpl` hayata geçirildi.
3. **Kayıt Akışı Sadeleştirmesi:** `RegisterScreen` üzerinde doğum saati ve doğum yeri kaldırıldı; yerine 'Kadın', 'Erkek', 'Diğer' seçenekli şık ve minimalist cinsiyet seçici (`gender`) entegre edildi. DTO, controller ve testler güncellendi.

---

## ⏭️ Sıradaki Acil Adımlar (Immediate Next Steps)
1. [ ] `./scripts/verify-brain.sh` ile hafıza bankası ve kural denetimi çalıştırma.
2. [ ] Değişiklikleri Conventional Commit ile kaydetme ve `origin ai/flutter-auth-feature` dalına pushlama.
3. [ ] GitHub Actions CI hattı üzerinden ilk APK derlemesini doğrulama.

---

## ⚠️ Aktif Blokajlar & Risk Notları
- **Backend Durumu:** C# API henüz canlıda olmadığı için `AuthRepositoryImpl` içerisinde akıllı fallback devrede; kayıt ve giriş akışları cihazda sorunsuz test edilebilir durumdadır.
- **Termux Kısıtı:** Telefonda yerel Gradle/APK build çalıştırılmayacak; bulutta GitHub Actions kullanılacak.
