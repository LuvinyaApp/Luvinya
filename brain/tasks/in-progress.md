# Aktif Üzerinde Çalışılan Görev (In Progress)

## 🎯 Mevcut Sprint: Sıradaki iş bekleniyor (PR #20 merge edildi)

- **Sorumlu:** AI Agent (Frontend Lead) & Winterus20
- **Dal:** `main` (PR #20 squash merge edildi, `ai/flutter-username-field` silindi)
- **Başlangıç:** 2026-10-10
- **Durum:** PR #20 merge edildi, sıradaki iş bekleniyor
- **Kapsam:** `mobile/`, `docs/api-contract.md`, `brain/` (backend'e dokunulmaz)

### 🔧 Yapılan İşler
- [x] Username dönüşü: kayıt ilk alanı gerçek isimden unique `username` alanına çevrildi (her kişide bir tane); `RegisterRequestDto` tek `username` taşır, validasyon min 2 + `^[a-zA-Z0-9._]+$`.
- [x] Benzersizlik uçtan uca: backend `KullaniciMusaitMi` 400'ü `ApiErrorParser` üzerinden sabit Türkçe mesaja eşlendi; login/verify/karşılama aynı değeri taşır; `userName` -> `username` isim standardı birleştirildi.
- [x] `flutter analyze` temiz + `flutter test` 27/27 yeşil doğrulandı.
- [x] Backend v3 analizi: SQL Server (`Users` tablosu, EnsureCreated otomatik), `ForgotPassword`/`ResetPassword` uçları, `TokenService.CreateToken(claims)` refactor, Docker compose (api:5000->8080, sql:1433, redis:6379, rabbitmq:5672+15672).
- [x] `ApiPaths`: `/Auth/ForgotPassword` + `/Auth/ResetPassword` eklendi.
- [x] Yeni DTO'lar: forgot/reset request + response (debug kodu parse edilir, UI'da gösterilmez).
- [x] Datasource + repository + `AuthController.forgotPassword/resetPassword` bağlandı.
- [x] UI: `ForgotPasswordScreen` + `ResetPasswordScreen`; login "Şifremi unuttum?" artık ekrana gider (snackbar kalktı).
- [x] `docs/api-contract.md` **v3** yazıldı (Docker port haritası, EnsureCreated notu, Dockerfile sdk:8.0/net10.0 uyarısı).
- [ ] `flutter analyze` + `flutter test` doğrulaması.
- [ ] `./scripts/verify-brain.sh` + commit + push + PR.
- [ ] Kullanıcının kendi ortamında uçtan uca test (Docker açıkken).
- [x] PR #20 squash merge edildi (`8f1baa6`), yerel main `origin/main` ile senkron, eski dal silindi.
