# Aktif Üzerinde Çalışılan Görev (In Progress)

## 🎯 Mevcut Sprint: Minimalist Auth & Onboarding Doğrulama, PR ve İnceleme (Faz 1 Sonu)

- **Sorumlu:** AI Agent (Frontend Lead) & Winterus20
- **Dal:** `ai/flutter-auth-feature`
- **Başlangıç:** 2026-10-07
- **Durum:** Güvenlik ve Sözleşme İyileştirmeleri Tamamlandı / PR Aşaması

### 📋 Tamamlanan Adımlar
- [x] `mobile/pubspec.yaml` içine temel paketlerin eklenmesi (`flutter_riverpod`, `dio`, `flutter_secure_storage`, `intl`, `google_fonts`).
- [x] `lib/core/` temel mimarisinin kurulması (`AppColors`, `AppTypography`, `AppTheme`, `ApiPaths`, `DioClient`, `SecureStorageService`).
- [x] `lib/features/auth/` dikey diliminin kodlanması (`RegisterRequestDto`, `LoginRequestDto`, `AuthResponseDto`, `UserSession`, `AuthRemoteDatasource`, `AuthRepositoryImpl`, `AuthController`).
- [x] Warm Ceramic & Sage Zen minimalist ekranlarının kodlanması (`WelcomeScreen`, `LoginScreen`, `RegisterScreen`, `AuthGate`).
- [x] DTO unit testlerinin yazılması (`test/auth_dto_test.dart`) ve `main.dart` entegrasyonu.
- [x] `flutter_secure_storage` donanımsal şifreli depolamaya geçiş ve `docs/api-contract.md` tam senkronizasyonu.
- [x] `./scripts/verify-brain.sh` ile hafıza bankası ve kural denetimi çalıştırıldı.

### ⏭️ Kalan Adımlar
- [ ] Değişiklikleri Conventional Commit ile kaydetme ve `origin ai/flutter-auth-feature` dalına pushlama.
- [ ] GitHub Actions APK derlemesi doğrulaması.
- [ ] `gh pr create` ile PR oluşturma.

