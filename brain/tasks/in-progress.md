# Aktif Üzerinde Çalışılan Görev (In Progress)

## 🎯 Mevcut Sprint: Frontend'i Backend'in Gerçek (v2) API'sine Senkronlama

- **Sorumlu:** AI Agent (Frontend Lead) & Winterus20
- **Dal:** `ai/flutter-backend-sync`
- **Başlangıç:** 2026-10-09
- **Durum:** Geliştirme tamamlandı, PR açılacak
- **Kapsam:** `mobile/`, `docs/api-contract.md`, `brain/` (backend'e dokunulmaz)

### 🔧 Yapılan İşler
- [x] Backend gerçekliği analiz edildi: port **5073** (5000 değil), `/api` prefix **YOK**, `{success,data,message}` zarfı **YOK**, login `username`, register `{username,date,gender:int}`, token **15 dk**, `sign`/`userId`/`resend-code` **YOK**.
- [x] `api_paths.dart` gerçek base URL ve route'lara çekildi (`/Auth/Register` vb.).
- [x] Yeni yardımcılar: `ApiErrorParser` (düz string hata gövdesi + 404/429/401 yedek mesajları), `JwtPayloadParser` (userId `nameid` claim'inden).
- [x] DTO şeması backend ile birebir: `RegisterRequestDto` (gender sayıya çevrilir), `LoginRequestDto` (username), `RegisterResponseDto` (message + debug kodu — UI'da gösterilmez), `AuthResponseDto` (accessToken/refreshToken).
- [x] `AuthRepositoryImpl`: mock/fallback production'dan tamamen kaldırıldı (AGENTS.md Madde 7); hatalar temiz Türkçe mesaja çevriliyor.
- [x] Ekranlar: Login → "Kullanıcı adı"; Register → bool + OTP ekranına yönlendirme (token yok); EmailVerification → burçsuz karşılama; HomeScreen sign "Yakında" placeholder.
- [x] `secure_storage`: sign opsiyonel; session doğruluğu sadece token.
- [x] `docs/api-contract.md` **v2**'ye yeniden yazıldı (v1→v2 fark tablosu + TODO(BACKEND) listesi).
- [x] `flutter analyze` temiz; 22 birim test geçiyor (DTO/JWT/mock state testleri).
- [x] `brain/context/activeContext.md` + `learnings.md` (Gotcha 14-16) güncellendi.

### ⏭️ Kalan Adımlar
- [ ] `./scripts/verify-brain.sh` çalıştırma.
- [ ] Conventional Commit + push + `gh pr create`.
- [ ] Kullanıcının kendi ortamında (Redis+RabbitMQ Docker açıkken) uçtan uca akış testi.
- [ ] TODO(BACKEND) listesi backend geliştiricisine iletilecek (resend-code, sign, refresh, zarf/5000→5073 senkronu).
