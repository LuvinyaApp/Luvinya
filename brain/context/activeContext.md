# Canlı Oturum Bağlamı (Active Context - Working Memory)

> **Amaç:** Her yeni oturumda veya chat değişiminde AI Agent'ın sıfır bağlam kaybıyla anında işe devam edebilmesini sağlayan canlı çalışma hafızasıdır. Her seansın başında ve sonunda güncellenir.

---

## 🎯 Şu Anki Aktif Odak
- **Faz / Konu:** Kesin Slash (`/`) Tarih Formatı & Backend Sözleşme Senkronizasyonu (`YYYY/MM/DD`)
- **Aktif Dal:** `ai/flutter-date-format-slash`
- **Sırada:** Değişikliklerin commitlenmesi, pushlanması ve PR açılması
- **Aktif Çalışılan Dosyalar:**
  - `mobile/lib/core/utils/date_formatter.dart`
  - `mobile/lib/core/constants/app_strings.dart`
  - `mobile/lib/core/mocks/auth_mock_data.mock.dart`
  - `mobile/lib/features/auth/data/models/register_request_dto.dart`
  - `mobile/test/core_utils_test.dart`
  - `mobile/test/auth_dto_test.dart`
  - `mobile/test/auth_repository_test.dart`
  - `docs/api-contract.md`
  - `AGENTS.md`
  - `brain/mocks/energy_today_response.json`
  - `brain/mocks/horoscope_daily_response.json`

---

## 🕒 Son 3 Adımda Ne Yapıldı?
1. **Formatlayıcı & String Güncellemesi:** `DateFormatter` ve `AppStrings` kesin `yyyy/MM/dd` formatına çekildi; tireli formatlar devre dışı bırakıldı.
2. **DTO & Mock Uyumu:** `RegisterRequestDto` hem sözleşme hem de backend'in `UserRegisterDTO` (`username`, `date`) parametrelerini karşılayacak şekilde zenginleştirildi; mock burç hesabı `split('/')` yapacak şekilde uyarlandı.
3. **Sözleşme & Test:** `docs/api-contract.md`, `AGENTS.md` ve unit testleri `YYYY/MM/DD` ile güncellendi; `verify-brain.sh` yeşil doğrulandı.

---

## ⏭️ Sıradaki Acil Adımlar (Immediate Next Steps)
1. [x] `./scripts/verify-brain.sh` ile hafıza bankası ve kural denetimi çalıştırma.
2. [ ] Değişiklikleri Conventional Commit ile kaydetme (`refactor(auth): ...`).
3. [ ] `git push -u origin ai/flutter-date-format-slash` ile uzak depoya gönderme.
4. [ ] `gh pr create` ile PR oluşturma.

---

## ⚠️ Aktif Blokajlar & Risk Notları
- **Backend Durumu:** Backend geliştiricisi Metehan'ın (`yalnizkodlamaci`) kesin tercihi doğrultusunda tire (`-`) tamamen kaldırıldı ve sadece slash (`/`) standardı kilitlendi.
- **Termux Kısıtı:** Telefonda yerel derleme yapılmaz; CI GitHub Actions üzerinden doğrulanır.
