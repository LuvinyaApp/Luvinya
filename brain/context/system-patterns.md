# System Patterns & Architecture (Sistem Desenleri)

## 1. Dizin & Modül Mimarisi (Feature-First)
Flutter projesi dikey dilimlenmiş (Feature-First) katmanlı mimariye sadık kalır:

```
lib/
├── core/                           # Uygulama genelinde paylaşılan çekirdek
│   ├── constants/                  # Sabitler (api_paths.dart, app_colors.dart vb.)
│   ├── network/                    # Dio istemcisi, interceptor'lar ve hata zarfı
│   ├── storage/                    # flutter_secure_storage ve Hive sarmalayıcıları
│   ├── theme/                      # Renkler, tipografi ve tema tanımları
│   └── utils/                      # Tarih formatlama, yardımcı araçlar
│
└── features/                       # Özellik bazlı modüller
    ├── auth/                       # Giriş & Kayıt
    │   ├── data/                   # DTO'lar, datasource ve repository implementasyonları
    │   ├── domain/                 # Modeller ve entity tanımları
    │   └── presentation/           # Ekranlar, widget'lar ve provider'lar
    ├── horoscope/                  # Günlük burç ve astroloji
    ├── energy/                     # Yin-Yang enerji dengesi
    ├── iching/                     # I Ching sikke atma ve kehanet
    ├── yoga/                       # Ruh haline göre yoga listesi
    └── profile/                    # Profil ve doğum haritası
```

---

## 2. Durum Yönetimi (Riverpod)
- **Kural:** Her state dosyası `*_provider.dart` adıyla adlandırılır.
- Basit asenkron veri çekmelerinde `FutureProvider`, form/aksiyon içeren durumlarda `AsyncNotifier` veya `StateNotifier` tercih edilir.
- UI katmanı `ConsumerWidget` veya `ConsumerStatefulWidget` ile reaktif olarak dinler.

---

## 3. Ağ & Sözleşme Katmanı (Dio & API Envelope)
- **Tek İstemci:** `lib/core/network/dio_client.dart` tek bir Dio örneği sağlar.
- **İstek Zarfı:** Backend'den dönen her yanıt standart zarftadır:
  ```json
  { "success": true, "data": { ... }, "message": null }
  ```
- **Auth Interceptor:** İstek başlıklarına otomatik olarak `Authorization: Bearer <token>` ekler. 401 Unauthorized durumunda oturumu kapatıp Login ekranına yönlendirir.
- **Hata Yönetimi:** Backend 500/400 hataları kullanıcıya teknik detay göstermeden dostane snackbar mesajlarına çevrilir; detay `debugPrint` ile terminale loglanır.

---

## 4. Güvenlik & Veri Kuralları
- **Hassas Veri Saklama:** JWT token kesinlikle `SharedPreferences` yerine `flutter_secure_storage` içinde `jwt` anahtarıyla saklanır.
- **Sahte / Gömülü Veri Yasağı:** Flutter içinde mock veriler kod tabanına gömülmez. Tüm içerik backend'den gelir. Çevrimdışı destek sadece backend yanıtlarının Hive kopyasıdır.
- **UI Yetkilendirme Kararı Almaz:** Buton gizlemek güvenlik değildir. Yetkiyi backend denetler.

---

## 5. Dokümantasyon ve Yorum Standardı
- Her dosyanın ilk 5 satırında zorunlu başlık: Dosya yolu, amaç, backend bağı ve sorumluluk.
- Public fonksiyonlarda `///` dartdoc.
- İş kurallarında zorunlu `// NEDEN:` açıklaması.
- Backend bekleyen yerlerde `// TODO(BACKEND):`.

---

## 6. Git & GitHub İş Akışı Standartları
- **Dal Formatı:** `ai/flutter-<kısa-iş>` (Frontend) ve `backend/<kısa-iş>` (Backend).
- **GitHub Flow:** 1 İş = 1 Dal = 1 PR = İş bitince dal silinir. `main` dalına doğrudan push yasaktır.
- **Commit Formatı:** Conventional Commits (`feat(scope): ...`, `fix(scope): ...`, `docs: ...`, `chore: ...`).
- **Termux & GH CLI:** PR açma (`gh pr create`), takip (`gh pr list`), inceleme (`gh pr view`) ve squash merge (`gh pr merge --squash --delete-branch`) terminalden yönetilir.
- **CI/CD APK:** Her PR'da GitHub Actions bulutta otomatik derler, telefonda `./scripts/get-apk.sh` ile çekilir.
- **Senkronizasyon (Sync):** `main` ilerlediğinde mevcut dalda `git fetch origin && git merge origin/main` çalıştırılarak dal güncel tutulur.

