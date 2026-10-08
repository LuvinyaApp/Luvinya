# Aktif Üzerinde Çalışılan Görev (In Progress)

## 🎯 Mevcut Sprint: Frontend Hijyen & Klasör Düzeni Sertleştirme (`ai/flutter-hijyen-duzen`)

- **Sorumlu:** AI Agent (Frontend Lead) & Winterus20
- **Dal:** `ai/flutter-hijyen-duzen`
- **Başlangıç:** 2026-10-08
- **Durum:** Geliştirme Devam Ediyor
- **Kapsam:** Sadece `mobile/` + `brain/` (backend'e dokunulmaz)

### 📋 Planlanan Adımlar
- [ ] `pubspec.yaml` açıklama + `hive`/`hive_flutter` eksik bağımlılıkları ekleme.
- [ ] `lib/core/constants/app_strings.dart` merkezi Türkçe metin deposu.
- [ ] `lib/core/utils/` (renk extension + tarih formatlayıcı) oluşturma.
- [ ] `lib/core/mocks/*.mock.dart` mock izolasyonu (production repository'den ayırma).
- [ ] `dio_client` timeout 5sn + fiziksel cihaz baseUrl flag'i.
- [ ] `*_controller.dart` -> `*_provider.dart` isim kuralı uyumu.
- [ ] `features/home/` ayrıştırma (AuthGate içindeki geçici ekranı taşıma).
- [ ] Widget leak/ölü kod temizliği (OTP FocusNode, ay çizimi, substring NEDEN).
- [ ] Test iskeletleri + README düzeltmeleri + ADR + verify-brain.

## 🎯 Önceki Sprint: Kayıt Sonrası E-Posta Doğrulama Kodu (OTP) Ekranı ve Akışı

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

