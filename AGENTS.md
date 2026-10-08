# AGENTS.md - Luvinya Projesi Çalışma Kuralları

> Bu dosya hem AI agent (Flutter) hem insan geliştirici (Backend) için tek kaynaktır.
> Değişiklik yapmadan önce bu dosyayı oku.

## 1. Proje Özeti

**Luvinya:** Kadın kullanıcılara yönelik spiritüel / wellness Android uygulaması.
Modüller: Burç, Astroloji, Yin-Yang Enerji Dengesi, I Ching, Yoga.

- `mobile/` -> Flutter (Dart) -> AI agent yazar
- `backend/` -> C# ASP.NET Core 8 Web API (JSON dosya DB) -> Arkadaşın elle yazar (AI dokunmaz)
- `docs/api-contract.md` -> İki tarafın sözleşmesi (tek doğruluk kaynağı)

Backend stack kilitli: .NET 8 LTS, ASP.NET Core Web API, JSON dosya DB (`backend/src/Luvinya.Api/Data/*.json`), JWT Bearer, Swashbuckle Swagger.
Not: PostgreSQL yok. Kullanıcılar da JSON'da. Büyüyünce DB'ye göç edilecek.

MVP'de AI özelliği YOK. Tüm yorumlar kural bazlı + şablon seçimi.

## 2. Roller ve Sınırlar

> **KATI KURAL:** Biz (AI Agent + Winterus20) **SADECE FRONTEND (`mobile/`)** tarafına dokunacağız. `backend/` dizinine kesinlikle hiçbir kod yazılmaz veya müdahale edilmez. Backend tamamen arkadaşına (`yalnizkodlamaci`) aittir.

1.  **AI Agent + Winterus20 (Frontend):**
    - Sadece frontend (`mobile/`) ve arayüz sözleşmesi takibi için `docs/` altında çalışır.
    - `backend/` altına kesinlikle kod yazmaz, sadece okuyup Swagger / sözleşmeye göre tüketir.
    - Dal prefix'i: `ai/flutter-...` veya `mobile/...`
    - Her PR'da neyi, neden yaptığını Türkçe özetler.
2.  **yalnizkodlamaci (Backend Dev, İnsan):**
    - Sadece `backend/` ve `docs/api-contract.md` günceller.
    - Endpoint değiştirirse aynı PR'da `docs/api-contract.md` + Swagger'ı günceller.
    - Dal prefix'i: `backend/...`
    - Flutter koduna (`mobile/`) dokunmaz.

## 3. Yaşayan Hafıza Bankası Protokolü (`brain/`)

Her agent ve geliştirici çalışmaya başlamadan önce ve işi bitirdiğinde repo içindeki **`brain/`** klasörüyle senkronize olmak **ZORUNDADIR**:

1. **İşe Başlarken (Context Hydration):**
   - İlk olarak `brain/context/activeContext.md` (canlı seans odağı) ve `brain/context/learnings.md` (tuzaklar/öğrenilen dersler) dosyalarını oku.
   - İlgili vizyon ve standartlar için `project-brief.md` ve `tech-context.md` dosyalarını incele.
   - Yapılacak işi `brain/tasks/todo.md`'den `brain/tasks/in-progress.md`'ye taşı ve `activeContext.md`'ye kaydet.
2. **Kritik Mimari Kararlarda (ADR):**
   - Yeni bir kütüphane eklendiğinde veya temel mimari değiştiğinde `brain/decisions/` altına yeni bir ADR dosyası aç.
3. **Backend Bağımsız Geliştirme (Mocks):**
   - Backend henüz canlı değilken test ve entegrasyonlar için `brain/mocks/` altındaki sözleşme fixture'ları tüketilir.
4. **Görev Tamamlandığında & PR Öncesi (Doğrulama Kapısı):**
   - `./scripts/verify-brain.sh` çalıştırılarak dosya bütünlüğü, backend sınırları ve sahipsiz TODO'lar denetlenir.
   - Yapılan iş `brain/tasks/completed.md` ve `activeContext.md` dosyalarına işlenir.

---

## 4. Repo Dizin Haritası

```
luvinya/
├── AGENTS.md                  # Bu direktif belgesi ve çalışma kuralları
├── docs/
│   └── api-contract.md        # API sözleşmesi (tek doğruluk kaynağı)
├── brain/                     # AI Living Memory Bank (Hafıza Merkezi)
│   ├── README.md              # Hafıza bankası haritası ve kullanım kılavuzu
│   ├── context/               # Vizyon, mimari standartlar ve bağlam
│   │   ├── activeContext.md   # Canlı oturum köprüsü (Working memory)
│   │   ├── learnings.md       # Öğrenilen dersler & tuzaklar (Episodik hafıza)
│   │   ├── project-brief.md   # Vizyon, felsefe ve modüller
│   │   ├── system-patterns.md # Mimariler, desenler ve Riverpod/Dio kuralları
│   │   └── tech-context.md    # Teknoloji yığını, kısıtlar ve CI/CD
│   ├── tasks/                 # todo, in-progress, completed takibi
│   ├── decisions/             # Architecture Decision Records (ADRs)
│   ├── mocks/                 # Sözleşmeye %100 uyumlu JSON yanıt şablonları
│   ├── research/              # UI/UX, wellness ve API analizleri
│   └── scratchpad/            # Anlık düşünce ve karalama alanı
├── mobile/                    # Flutter Mobil Uygulama (AI yazar)
│   ├── lib/                   # Feature-first kaynak kodları
│   ├── test/                  # Birim ve widget testleri
│   └── pubspec.yaml           # Bağımlılıklar
├── backend/                   # C# .NET 8 Web API (Arkadaşın elle yazar, AI dokunmaz)
└── scripts/
    ├── get-apk.sh             # Bulutta derlenen APK'yı telefona indirme betiği
    └── verify-brain.sh        # Hafıza bankası ve kural doğrulama betiği
```

---

## 5. Yorum Satırı Standardı (Zorunlu)

Arkadaşın kodu anlaması için Flutter tarafında yorumlar bol ve Türkçe olacak.

### 3.1 Dosya başlığı (her .dart dosyasında ilk 5 satır)

```dart
// Dosya: lib/features/horoscope/horoscope_service.dart
// Amaç: Backend'den günlük burç çeker ve cache'ler.
// Backend bağı: GET /api/horoscope/daily?sign=aslan (bkz docs/api-contract.md)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.
```

### 3.2 Fonksiyon dokümantasyonu (her public fonksiyon)

```dart
/// Günlük burcu getirir.
///
/// [sign] küçük harf İngilizce burç adı: aslan, boga...
/// Başarılıysa [Horoscope] döner, 404'te null döner.
/// Backend hatası 500 ise exception fırlatır, UI'da snackbar gösterilir.
Future<Horoscope?> fetchDaily(String sign) async { ... }
```

### 3.3 Karmaşık mantıkta NEDEN yorumu

```dart
// NEDEN: Yin skoru 0-100 arası normalize ediliyor çünkü backend 0-10 gönderiyor,
// UI grafiği 0-100 bekliyor. Backend değişirse burası da güncellenmeli.
final yin100 = (rawYin * 10).clamp(0, 100);
```

### 3.4 Backend bekleyen noktalar

```dart
// TODO(BACKEND): /api/energy/today response'unda `yin` alanı yok, eklenince burayı aç.
```

Kurallar:
- `///` -> public API dokümantasyonu (İngilizce veya Türkçe, tutarlı ol).
- `// NEDEN:` -> iş kuralı açıklaması, zorunlu.
- `// TODO(BACKEND):` -> backend'e soru / bekleyen iş.
- `// TODO(AI):` -> AI'nın sonraki adımı.
- Büyülü sayı yasak: `* 10`, `substring(0,3)` gibi şeylerin üstünde NEDEN yazacak.

## 6. API Sözleşmesi Kuralları

1.  Tek kaynak: `docs/api-contract.md` + Swagger. Kod değil, doküman haklıdır.
2.  Base URL debug: `http://10.0.2.2:5000/api` (Android emulator localhost).
3.  Response zarfı standart olacak:

```json
{
  "success": true,
  "data": { },
  "message": null
}
```

4.  Hata kodları: 400 validation, 401 unauthorized, 404 bulunamadı, 500 sunucu.
5.  Breaking change yasak: Alan silme / isim değiştirme ancak `docs/api-contract.md` versiyon artırımı (v1 -> v2) ile.
6.  Tarih formatı: `YYYY/MM/DD`, saat: ISO8601 UTC.
7.  Burç isimleri: İngilizce küçük harf: `aries, taurus, gemini, cancer, leo, virgo, libra, scorpio, sagittarius, capricorn, aquarius, pisces`.

Minimum endpoint listesi (MVP):
- `POST /api/auth/register`
- `POST /api/auth/login`
- `GET /api/horoscope/daily?sign=leo`
- `GET /api/energy/today?userId=xxx`
- `POST /api/iching/cast`
- `GET /api/yoga/list?mood=yorgun`

## 7. Flutter Kod Kuralları (AI için)

- State: Riverpod. Yeni state dosyası `*_provider.dart` olacak.
- Network: Dio tek instance `lib/core/network/dio_client.dart`.
- Model: `json_serializable` yoksa elle `fromJson/toJson` + üstünde `// Backend DTO: HoroscopeDto v1` yorumu.
- Dosya isimleri snake_case, class'lar PascalCase.
- Her feature klasörü: `data/`, `domain/`, `presentation/` ayrımı.
  - `lib/features/horoscope/data/`
  - `lib/features/horoscope/presentation/`
- Magic string yasak: `/api/...` path'leri `lib/core/constants/api_paths.dart` içinde.
- Her yeni servis için `test/` altında basit unit test iskeleti.
- Veri kuralı (zorunlu): Gerçek içerik `mobile/` içinde gömülü OLMAZ.
  - Burç yorumu, enerji skoru, I Ching metni, yoga listesi sadece backend'den gelir.
  - Flutter'da fallback / demo veri production kodunda yasak. Cache (Hive) sadece backend cevabının kopyası olur.
  - Mock sadece `test/` + `lib/core/mocks/` altında, dosya adı `*.mock.dart` ve başında `// MOCK: sadece test, production'da kullanılmaz` yazar.
  - Boş / hata ekranında uydurma burç yazılmaz, `Tekrar dene` + `Önbellekteki son veri` gösterilir.

## 8. Backend Standardı (C# - Arkadaşın için Yardım)

AI, backend'i anlamak için şuna ihtiyaç duyar:

1.  `backend/README.md` içinde tek komut: `dotnet run --project src/Luvinya.Api`
    Port sabit: `5000` (Flutter emulator `http://10.0.2.2:5000/api` bekler).
2.  Swagger URL'i her PR'da yazılacak: `http://localhost:5000/swagger`.
    Paket: Swashbuckle.AspNetCore, XML comments açık olacak (`<GenerateDocumentationFile>true</GenerateDocumentationFile>`).
3.  Örnek DTO'lar `docs/api-contract.md` içinde C# record + JSON örneğiyle olacak, sadece tablo değil.
4.  Auth: JWT Bearer. Flutter `Authorization: Bearer <token>` gönderir. Token yoksa 401.
    Hash: BCrypt. Refresh token MVP'de yok, access 7 gün.
5.  CORS + Android emulator erişimi açık olacak. `appsettings.Development.json` portu değiştirmeyecek.
6.  C# yorum standardı: her Controller action üstünde `/// <summary>` + `/// <response code="200">` olacak,
    örnek response Swagger'da görünecek. Karmaşık hesap (burç, enerji skoru) üstünde `// NEDEN:` Türkçe açıklama.

## 9. Git Workflow & GitHub Yönetim Rehberi (Commit, PR, Branch, Push, Merge)

Luvinya projesinde iki kişilik geliştirici ekibi (Frontend: Winterus20 + AI Agent, Backend: yalnizkodlamaci) arasındaki çakışmaları sıfırlamak, geçmişi temiz tutmak ve CI/CD hattını verimli işletmek için GitHub Flow standardı uygulanır.

### 9.1 Temel Prensipler ve Dal (Branch) Yönetimi
- **`main` korumalıdır:** Doğrudan `main` dalına commit atmak veya push yapmak kesinlikle YASAKTIR.
- **Kişi bazlı dal YASAKTIR:** `yigit`, `ahmet` gibi uzun yaşayan dallar zamanla ana daldan sapar ve merge conflict yaratır.
- **Altın Kural:** **1 İş = 1 Dal = 1 PR = İş bitince dal silinir.**
- **Dal Formatı:** `<alan>/<kısa-iş>`
  - Frontend (AI + Winterus20): `ai/flutter-<kısa-iş>` örn: `ai/flutter-home-ui`, `ai/flutter-horoscope-view`
  - Backend (yalnizkodlamaci): `backend/<kısa-iş>` örn: `backend/auth-login`, `backend/horoscope-daily`
  - Ortak sözleşmeler: `docs/<kısa-iş>` örn: `docs/api-contract-v1-horoscope`

### 9.2 Commit Mesaj Standardı (Conventional Commits)
Tüm commit mesajları ne yapıldığını açıkça belirtmelidir:
- `feat(scope): ...` -> Yeni özellik (örn: `feat(horoscope): gunluk burc detay ekrani UI eklendi`)
- `fix(scope): ...` -> Hata düzeltmesi (örn: `fix(auth): token suresi doldugunda yonlendirme hatasi giderildi`)
- `docs: ...` -> Dokümantasyon veya contract güncellemesi (örn: `docs: api-contract v1 guncellendi`)
- `refactor(scope): ...` -> Kod davranışı değişmeden yapılan iyileştirmeler
- `chore: ...` -> Bağımlılık, build, lint veya konfigürasyon değişiklikleri

### 9.3 Uçtan Uca Geliştirme Döngüsü (Adım Adım)
1. **Güncel `main`'den Dal Aç:**
   ```bash
   git checkout main
   git pull origin main
   git checkout -b ai/flutter-<is-adi>
   ```
2. **Kodla ve Commit At:**
   ```bash
   git add <degisen-dosyalar>
   git commit -m "feat(<modul>): yapilan degisiklik aciklamasi"
   ```
3. **Uzak Depoya Gönder (Push):**
   ```bash
   git push -u origin ai/flutter-<is-adi>
   ```
4. **Pull Request (PR) Aç (Termux'tan Tek Komutla):**
   ```bash
   gh pr create --title "feat: Özellik Başlığı" --body "### Ne değişti?
   - ...

   ### API contract değişti mi?
   Hayır.

   ### Test nasıl yapılır?
   ./scripts/get-apk.sh ile telefonda test edilir.

   ### TODO(BACKEND) / TODO(AI) kaldı mı?
   Yok."
   ```
5. **CI/CD Doğrulaması:** GitHub Actions otomatik olarak APK'yı derler (`✓ Checks passing`).
6. **Birleştirme (Squash and Merge):**
   Geliştirme esnasındaki ara commit'lerin `main` geçmişini kirletmemesi için birleştirme **Squash and Merge** ile yapılır ve dal silinir:
   ```bash
   gh pr merge --squash --delete-branch
   ```
7. **Temizlik ve Yeni İşe Geçiş:**
   ```bash
   git checkout main
   git pull origin main
   git branch -d ai/flutter-<is-adi>
   ```

### 9.4 Dal Senkronizasyonu (Sync) & Çakışma Önleme
- Dal açıkken arkadaşın `main`'e yeni kod eklediyse, dalında iken ana daldaki yenilikleri kendi dalına çek:
  ```bash
  git fetch origin
  git merge origin/main
  ```
- Çakışma (merge conflict) varsa kendi dalında çöz, dosyayı ekle ve pushla.
- Frontend (`mobile/`) ve Backend (`backend/`) tamamen ayrı klasörlerde olduğu için dosya çakışması riski en aza indirilmiştir.

### 9.5 Günlük Hızlı Komut Tablosu (Termux Cheat Sheet)
| İşlem | Komut |
| :--- | :--- |
| Durum ve değişen dosyalar | `git status` |
| Yeni özellik dalı aç | `git checkout -b ai/flutter-<is-adi>` |
| Değişiklikleri kaydet | `git add . && git commit -m "feat(...): ..."` |
| Dala push at | `git push` (ilk seferde `git push -u origin <dal>`) |
| Terminalden PR aç | `gh pr create` |
| Açık PR'ları listele | `gh pr list` |
| PR durumunu görüntüle | `gh pr view <pr-no>` |
| PR'ı squash merge et ve dalı sil | `gh pr merge --squash --delete-branch` |
| Ana dala dönüp son hali çek | `git checkout main && git pull` |

### 9.6 Mobil Derleme ve CI/CD Standardı (GitHub Actions)

- **Telefonda Yerel Derleme Yasak:** Termux / mobil cihaz üzerinde yerel olarak Android SDK, Gradle ve APK derlemesi denenmez (aşırı RAM/CPU tüketimi, OOM killer ve cihaz ısınması nedeniyle).
- **Otomatik Bulut Derlemesi:** Mobil APK derlemeleri sadece **GitHub Actions** (`.github/workflows/build-apk.yml`) üzerinden yürütülür.
- **Tetiklenme:** `main`, `ai/**` ve `mobile/**` dallarına her push/PR yapıldığında GitHub sunucuları otomatik olarak APK derler ve artifact olarak saklar.
- **Telefonda Test Akışı:**
  1. Kod yazılır ve dala pushlanır (`git push`).
  2. GitHub Actions APK'yı 2-3 dakikada derler.
  3. Termux'tan tek komutla indirilir ve kurulur:
     ```bash
     ./scripts/get-apk.sh
     ```
     (APK otomatik olarak telefonun `İndirilenler` (`/storage/emulated/0/Download`) klasörüne indirilir ve `termux-open` ile yükleyici açılır.)

## 10. Definition of Done (MVP ekran için)

- [ ] API contract'ta endpoint tanımlı
- [ ] Flutter ekranı + loading + error + empty state var
- [ ] Yorum satırları 5. bölüme uygun
- [ ] Manuel test adımları PR'da yazılı
- [ ] TODO'lar etiketli, sahipsiz TODO yok

## 11. Yasaklar

- **KESİNLİKLE YASAK:** Biz (AI + Winterus20) sadece mobil frontend tarafına dokunuruz. `backend/` içine kod yazılmaz veya değiştirilmez.
- Telefonda (Termux yerelinde) Gradle/Android APK derlemesi denenmesi yasaktır; tüm APK derlemeleri GitHub Actions CI üzerinden alınır.
- AI `backend/` kodunu değiştirmez.
- İnsan `mobile/` kodunu değiştirmez (okuyabilir).
- `docs/api-contract.md` güncellenmeden endpoint değişikliği yapılmaz.
- Yorumsuz public fonksiyon merge edilmez.
- Türkçe kullanıcı metinleri koda gömülmez, `lib/l10n` veya `constants/strings.dart` kullanılır (ileride çoklu dil için).

## 12. Güvenlik Yasakları (Frontend - AI uyar)

APK decompile edilir. Gizli hiçbir şey `mobile/` içine konmaz.

AI (Flutter) bunları YAPMAZ:
1.  `jwtSecret`, `apiKey`, DB connection string, SMTP şifresi Dart koduna gömülmez.
    Gerekliyse `--dart-define` ile build-time alınır, repoya commitlenmez.
2.  Token `SharedPreferences` / Hive plain değil, `flutter_secure_storage` içinde tutulur.
    Key adı: `jwt`. Log'a token basılmaz (`log(token)` yasak).
3.  Auth URL debug hariç `https` olur. `http://10.0.2.2` sadece emulator debug'da.
4.  Yetki kararı UI'da verilmez. Butonu gizlemek güvenlik değildir.
    Backend 401/403 dönerse Flutter login'e atar, bypass denemez.
5.  Başkasının `userId` ile istek atılmaz. Sadece login'den gelen kendi `userId` kullanılır.
6.  Release build: `flutter build apk --obfuscate --split-debug-info=...` önerilir.
    Stacktrace için symbol dosyası saklanır, repoya konmaz.
7.  Hata mesajlarında backend detayı kullanıcıya gösterilmez.
    `500: Npgsql...` yerine `Bir hata oldu, tekrar dene` gösterilir, detay `debugPrint` ile loglanır.

Backend'den beklenen (yalnizkodlamaci):
- JWT secret `appsettings.json`da değil, user-secrets / env'de. BCrypt hash, 401'de bilgi sızdırmaz (user var/yok belli edilmez).
- Rate limit login'de, CORS sadece gerekli origin, validation tüm inputlarda.

---
Son güncelleme: 2026-10-07 - Backend kilitlendi: C# .NET 8 + EF Core + PostgreSQL. Roller: Flutter=AI, Backend=İnsan.
