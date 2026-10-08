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
1. **Güvenlik Standardı Tamamlandı:** `flutter_secure_storage` entegre edilerek JWT token Android Keystore (encryptedSharedPreferences) güvenliğine geçirildi ([AGENTS.md](file:///data/data/com.termux/files/home/luvinya/AGENTS.md) Madde 12.2).
2. **Sözleşme Senkronizasyonu:** `docs/api-contract.md` üzerindeki C# `RegisterRequest` DTO'su ve JSON örneği `gender` alanı ile tam uyumlu hale getirildi.
3. **Hata Yönetimi ve Repository İyileştirmesi:** `AuthRepositoryImpl` içindeki fallback mantığı sadece bağlantı hatalarıyla sınırlandırıldı; sunucudan dönen gerçek hata mesajlarının UI formlarında dinamik gösterimi sağlandı.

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
