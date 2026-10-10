# Canlı Oturum Bağlamı (Active Context - Working Memory)

> **Amaç:** Her yeni oturumda veya chat değişiminde AI Agent'ın sıfır bağlam kaybıyla anında işe devam edebilmesini sağlayan canlı çalışma hafızasıdır. Her seansın başında ve sonunda güncellenir.

---

## 🎯 Şu Anki Aktif Odak
- **Faz / Konu:** Frontend username dönüşü — kayıt ilk alanı gerçek isimden unique kullanıcı adına çevrildi
- **Aktif Dal:** `ai/flutter-username-field` (açılacak; şu an main üzerinde çalışıldı)
- **Sırada:** verify-brain + dal açma + commit + push + PR + kullanıcının Docker açıkken uçtan uca testi
- **Aktif Çalışılan Dosyalar:**
  - `mobile/lib/core/constants/app_strings.dart` (username metinleri + min 2 notu + taken fallback)
  - `mobile/lib/core/network/api_error_parser.dart` (backend alınmış-mesajı -> sabit Türkçe mesaj eşlemesi)
  - `mobile/lib/features/auth/data/models/register_request_dto.dart` (tek username alanı, min 2 validasyon)
  - `mobile/lib/features/auth/**` (userName -> username isim standardı: provider, repository, verify, gate)
  - `mobile/lib/features/home/presentation/screens/home_screen.dart` (karşılamada username)
  - `mobile/test/auth_dto_test.dart` (min 2 sınır testi)
  - `docs/api-contract.md` (v3: SQL + Docker + Forgot/Reset)

---

## 🕒 Son 3 Adımda Ne Yapıldı?
1. **Username Dönüşü:** Kayıt ilk alanı gerçek isimden unique `username` alanına çevrildi (tek değer, her kişide bir tane); `RegisterRequestDto` artık tek `username` taşır, validasyon min 2 + harf/rakam/nokta/alt çizgi.
2. **Benzersizlik Uçtan Uca:** Backend `KullaniciMusaitMi` 400'ü (`Bu kullanıcı adı daha önce alınmış...`) `ApiErrorParser` üzerinden sabit Türkçe mesaja (`usernameTakenFallback`) eşlendi; login/verify/karşılama aynı değeri taşır.
3. **İsim Standardı + Doğrulama:** `userName` -> `username` (Dart camelCase) tüm auth akışında birleştirildi; `flutter analyze` temiz, `flutter test` 27/27 yeşil.

---

## ⏭️ Sıradaki Acil Adımlar (Immediate Next Steps)
1. [x] `flutter analyze` + `flutter test` doğrulaması.
2. [x] Hafıza bankası güncellemesi + `verify-brain.ps1` (başarılı, 0 hata 0 uyarı).
3. [x] Conventional Commit + push + PR #20 açıldı, CI yeşil, squash merge edildi.
4. [ ] CI APK'sı ile kullanıcının kendi ortamında (Redis+RabbitMQ Docker açıkken) uçtan uca test.

---

## ⚠️ Aktif Blokajlar & Risk Notları
- **Lokal Backend Testi Mümkün Değil:** Bu makinede Docker/WSL yok, Redis portta dinlemiyor; backend açılışta `ConnectionMultiplexer.Connect` ile patlıyor. Test kararı kullanıcıya bırakıldı ("sadece bağla, testi ben yaparım").
- **Token 15 dk:** Refresh endpoint backend'de yok; süre dolunca 401 -> oturum temizlenir, kullanıcı login'e düşer. TODO(BACKEND).
- **Resend Code:** Backend'de endpoint yok; OTP ekranındaki buton 404 -> "Bu özellik şu anda aktif değil" mesajı.
- **Sign (burç) Yok:** Backend hiçbir yanıtta burç üretmiyor; HomeScreen kartında "Yakında" placeholder, AuthGate sign'sız oturum kabul ediyor.
- **Kararlar (kullanıcı onaylı):** (1) testi kullanıcı kendi ortamında yapacak, (2) login alanı "Kullanıcı adı", (3) burç boş, (4) `verificationCodeDebug` ekranda GÖSTERİLMEYECEK.
