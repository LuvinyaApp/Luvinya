# Tech Context & Constraints (Teknoloji Bağlamı)

## 1. Frontend Teknoloji Yığını (Flutter)
- **Framework:** Flutter SDK ^3.13.5 / Dart SDK ^3.13.5
- **Durum Yönetimi (State):** `flutter_riverpod` (^2.5+)
- **HTTP İstemcisi:** `dio` (^5.4+)
- **Güvenli Depolama (Secure Storage):** `flutter_secure_storage` (^9.0+)
- **Lokal Önbellek:** `hive` & `hive_flutter`
- **Tarih & Yerelleştirme:** `intl` (^0.19+)
- **İkonlar & Tasarım:** `cupertino_icons`, Google Fonts (`google_fonts`)
- **Lint Kuralları:** `flutter_lints` (^6.0.0)

---

## 2. Backend Teknoloji Yığını (Harici - yalnizkodlamaci)
- **Platform:** .NET 8 LTS (ASP.NET Core Web API)
- **Veri Depolama:** JSON Dosya Veritabanı (`backend/src/Luvinya.Api/Data/*.json`)
- **Kimlik Doğrulama:** JWT Bearer (BCrypt şifre hashleme)
- **API Dokümantasyonu:** Swashbuckle Swagger (`http://localhost:5000/swagger`)
- **Sabit Port:** `5000` (Android emulator için: `http://10.0.2.2:5000/api`)

---

## 3. Donanım & Termux Geliştirme Kısıtları (Kritik!)
- **Yerel Derleme Yasağı:** Termux ve telefon üzerinde doğrudan `flutter build apk` veya `gradlew assembleRelease` çalıştırılması kesinlikle yasaktır (Cihazın aşırı ısınması, OOM kilitlenmeleri ve pil tüketimi sebebiyle).
- **GitHub Actions CI/CD:** Tüm APK derlemeleri bulutta `.github/workflows/build-apk.yml` üzerinden yapılır.
- **İndirme & Test Akışı:**
  1. Kod commitlenir ve dala pushlanır (`git push origin <dal>`).
  2. GitHub Actions 2-3 dakikada imzalı debug APK üretir.
  3. Termux'tan `./scripts/get-apk.sh` komutuyla telefonun İndirilenler klasörüne çekilir ve otomatik kurulur.
- **Statik Kod Analizi:** Kod değişiklikleri Termux üzerinde yalnızca hafif analizle denetlenir:
  ```bash
  flutter analyze
  flutter test
  ```
