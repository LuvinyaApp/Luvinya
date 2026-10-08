# Aktif Üzerinde Çalışılan Görev (In Progress)

## 🎯 Mevcut Sprint: Kesin Slash (`/`) Tarih Formatı & Backend Sözleşme Senkronizasyonu (`YYYY/MM/DD`)

- **Sorumlu:** AI Agent (Frontend Lead) & Winterus20
- **Dal:** `ai/flutter-date-format-slash`
- **Başlangıç:** 2026-10-08
- **Durum:** Geliştirme Tamamlandı, PR Aşamasında
- **Kapsam:** `mobile/`, `docs/api-contract.md`, `AGENTS.md`, `brain/mocks/` (backend'e dokunulmaz)

### 📋 Yapılan İşler
- [x] `DateFormatter` içinde kesin `yyyy/MM/dd` formatı kilitlendi, `tryParseApiDay` tireli formatları reddeder hale getirildi.
- [x] `AppStrings.birthDateHint` 'YYYY/MM/DD' yapıldı.
- [x] `AuthMockData.calculateSignFromBirthDate` fonksiyonu `split('/')` ile uyarlandı.
- [x] `RegisterRequestDto.toJson()` içine backend'in `UserRegisterDTO`'su ile birebir uyum için hem `name`/`birthDate` hem de `username`/`date` eklendi.
- [x] `mobile/test/core_utils_test.dart`, `mobile/test/auth_dto_test.dart` ve `mobile/test/auth_repository_test.dart` testleri `YYYY/MM/DD` formatına göre güncellendi.
- [x] `docs/api-contract.md` ve `AGENTS.md` genel kural ve örnekleri `YYYY/MM/DD` olarak kilitlendi.
- [x] `brain/mocks/energy_today_response.json` ve `brain/mocks/horoscope_daily_response.json` güncellendi.
- [x] `./scripts/verify-brain.sh` ile sıfır hata doğrulandı.

### ⏭️ Kalan Adımlar
- [ ] Değişiklikleri Conventional Commit ile kaydetme.
- [ ] Uzak depoya pushlama (`origin ai/flutter-date-format-slash`).
- [ ] `gh pr create` ile PR oluşturma.
