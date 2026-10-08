# Canlı Oturum Bağlamı (Active Context - Working Memory)

> **Amaç:** Her yeni oturumda veya chat değişiminde AI Agent'ın sıfır bağlam kaybıyla anında işe devam edebilmesini sağlayan canlı çalışma hafızasıdır. Her seansın başında ve sonunda güncellenir.

---

## 🎯 Şu Anki Aktif Odak
- **Faz / Konu:** Frontend Hijyen & Klasör Düzeni Sertleştirme (mobile/ en iyi hale getirme)
- **Aktif Dal:** `ai/flutter-hijyen-duzen`
- **Sırada:** pubspec hive deps, AppStrings, core/utils, core/mocks izolasyonu, dio 5sn + baseUrl flag, *_provider isim uyumu, home feature ayrıştırma, widget leak temizliği, test iskeletleri, ADR + verify-brain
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
1. **Çekirdek Hijyen:** `AppStrings`, `core/utils`, `core/mocks` açıldı; mock repository'den izole edildi.
2. **Ağ + İsim Uyumu:** Dio 5sn + baseUrl flag, `*_provider.dart` rename, `home/` ayrıştırma yapıldı.
3. **Test + Doküman:** 2 yeni test iskeleti, README düzeltmesi, ADR-0005 yazıldı, verify-brain yeşil.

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
