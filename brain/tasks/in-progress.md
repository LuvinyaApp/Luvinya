# Aktif Üzerinde Çalışılan Görev (In Progress)

## 🎯 Mevcut Sprint: Kayıt Sonrası E-Posta Doğrulama Kodu (OTP) Ekranı ve Akışı

- **Sorumlu:** AI Agent (Frontend Lead) & Winterus20
- **Dal:** `ai/flutter-auth-feature`
- **Başlangıç:** 2026-10-08
- **Durum:** Geliştirme Devam Ediyor

### 📋 Tamamlanan Adımlar
- [x] Mimari ve UX planı hazırlandı (`email_verification_plan.md`).
- [x] Kullanıcı gereksinimleri ve onay süreci tamamlandı.
- [x] `docs/api-contract.md` içine `POST /api/auth/verify-email` ve `POST /api/auth/resend-code` C# DTO'ları ve şablonları eklendi.
- [x] `mobile/lib/core/constants/api_paths.dart` içine yeni uç noktalar eklendi.
- [x] Data katmanı: `VerifyEmailRequestDto`, `ResendCodeRequestDto`, `AuthRemoteDatasource` ve `AuthRepositoryImpl` (Contract-Ready Mock Fallback) kodlandı.
- [x] Domain katmanı: `AuthRepository` arayüzü güncellendi.
- [x] Presentation katmanı: `OtpCodeInput` widget'ı, `EmailVerificationController` (Timer & state) ve `EmailVerificationScreen` kodlandı.
- [x] `RegisterScreen` kayıt sonrası oturumu askıya alıp e-posta doğrulama ekranına yönlendirme akışına bağlandı.
- [x] `test/email_verification_test.dart` birim testleri yazıldı.
- [x] `brain/mocks/` altına `auth_verify_email_response.json` ve `auth_resend_code_response.json` eklendi.
- [x] `./scripts/verify-brain.sh` ile doğrulama başarıyla tamamlandı.

### ⏭️ Kalan Adımlar
- [ ] Değişiklikleri Conventional Commit ile kaydetme ve `origin ai/flutter-auth-feature` dalına pushlama.
- [ ] GitHub Actions CI hattı üzerinden APK derlemesini doğrulama.
- [ ] `gh pr create` ile PR oluşturma.

