# Aktif Üzerinde Çalışılan Görev (In Progress)

## 🎯 Mevcut Sprint: Minimalist Auth & Onboarding Doğrulama ve CI/CD (Faz 1)

- **Sorumlu:** AI Agent (Frontend Lead) & Winterus20
- **Dal:** `ai/flutter-auth-feature`
- **Başlangıç:** 2026-10-07
- **Durum:** Kodlama Tamamlandı / CI Doğrulaması Bekleniyor

### 📋 Tamamlanan Adımlar
- [x] `mobile/pubspec.yaml` içine temel paketlerin eklenmesi (`flutter_riverpod`, `dio`, `flutter_secure_storage`, `intl`, `google_fonts`).
- [x] `lib/core/` temel mimarisinin kurulması (`AppColors`, `AppTypography`, `AppTheme`, `ApiPaths`, `DioClient`, `SecureStorageService`).
- [x] `lib/features/auth/` dikey diliminin kodlanması (`RegisterRequestDto`, `LoginRequestDto`, `AuthResponseDto`, `UserSession`, `AuthRemoteDatasource`, `AuthRepositoryImpl`, `AuthController`).
- [x] Warm Ceramic & Sage Zen minimalist ekranlarının kodlanması (`WelcomeScreen`, `LoginScreen`, `RegisterScreen`, `AuthGate`).
- [x] DTO unit testlerinin yazılması (`test/auth_dto_test.dart`) ve `main.dart` entegrasyonu.

### ⏭️ Kalan Adımlar
- [ ] `./scripts/verify-brain.sh` çalıştırma.
- [ ] Git commit & push (`ai/flutter-auth-feature`).
- [ ] GitHub Actions APK derlemesi doğrulaması.
