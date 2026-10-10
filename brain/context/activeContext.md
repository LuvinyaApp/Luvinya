# Canlı Oturum Bağlamı (Active Context - Working Memory)

> **Amaç:** Her yeni oturumda veya chat değişiminde AI Agent'ın sıfır bağlam kaybıyla anında işe devam edebilmesini sağlayan canlı çalışma hafızasıdır. Her seansın başında ve sonunda güncellenir.

---

## 🎯 Şu Anki Aktif Odak
- **Faz / Konu:** Frontend'in backend v3 API'sine senkronu — ForgotPassword/ResetPassword + SQL Server + Docker
- **Aktif Dal:** `ai/flutter-forgot-password-sync`
- **Sırada:** analyze/test + verify-brain + PR + kullanıcının Docker açıkken uçtan uca testi
- **Aktif Çalışılan Dosyalar:**
  - `mobile/lib/core/constants/api_paths.dart` (forgot/reset eklendi; base URL 5073 dotnet run / 5000 docker)
  - `mobile/lib/features/auth/data/models/forgot_password_*.dart`, `reset_password_*.dart` (YENİ)
  - `mobile/lib/features/auth/data/datasources/auth_remote_datasource.dart` (forgot/reset metotları)
  - `mobile/lib/features/auth/data/repositories/auth_repository_impl.dart` (debug kodu gizli)
  - `mobile/lib/features/auth/presentation/**` (forgot/reset ekranları + login yönlendirmesi)
  - `docs/api-contract.md` (v3: SQL + Docker + Forgot/Reset)

---

## 🕒 Son 3 Adımda Ne Yapıldı?
1. **Backend Gerçekliği Analizi:** `AuthController`, `Program.cs`, `UserManager`, `TokenService`, `SecurityHelper` okundu; v1 sözleşmesi ile gerçek backend arasındaki farklar çıkarıldı (port 5073, prefix yok, zarf yok, login username, gender sayı, token 15 dk, sign/resend/userId YOK).
2. **Frontend Senkronu:** Tüm auth data katmanı gerçek JSON şemasına göre yeniden yazıldı; mock fallback production'dan kaldırıldı; ekranlar (login=username, register=bool, verify=burçsuz) güncellendi; `flutter analyze` temiz, 22 test geçiyor.
3. **Sözleşme v2:** `docs/api-contract.md` gerçek backend'e göre yeniden yazıldı + v1→v2 fark tablosu eklendi.

---

## ⏭️ Sıradaki Acil Adımlar (Immediate Next Steps)
1. [x] `flutter analyze` + `flutter test` doğrulaması.
2. [ ] Hafıza bankası güncellemesi + `./scripts/verify-brain.sh`.
3. [ ] Conventional Commit (`feat(auth): ...`) + push + `gh pr create`.
4. [ ] CI APK'sı ile kullanıcının kendi ortamında (Redis+RabbitMQ Docker açıkken) uçtan uca test.

---

## ⚠️ Aktif Blokajlar & Risk Notları
- **Lokal Backend Testi Mümkün Değil:** Bu makinede Docker/WSL yok, Redis portta dinlemiyor; backend açılışta `ConnectionMultiplexer.Connect` ile patlıyor. Test kararı kullanıcıya bırakıldı ("sadece bağla, testi ben yaparım").
- **Token 15 dk:** Refresh endpoint backend'de yok; süre dolunca 401 -> oturum temizlenir, kullanıcı login'e düşer. TODO(BACKEND).
- **Resend Code:** Backend'de endpoint yok; OTP ekranındaki buton 404 -> "Bu özellik şu anda aktif değil" mesajı.
- **Sign (burç) Yok:** Backend hiçbir yanıtta burç üretmiyor; HomeScreen kartında "Yakında" placeholder, AuthGate sign'sız oturum kabul ediyor.
- **Kararlar (kullanıcı onaylı):** (1) testi kullanıcı kendi ortamında yapacak, (2) login alanı "Kullanıcı adı", (3) burç boş, (4) `verificationCodeDebug` ekranda GÖSTERİLMEYECEK.
