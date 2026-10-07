# ADR 0004: Git & GitHub İş Akışı, Dal Yönetimi ve PR Standardı

## Durum
Kabul Edildi (Accepted)

## Tarih
2026-10-07

## Karar Özeti ve Arka Plan
Luvinya projesinde iki geliştirici (Winterus20 / Frontend ve yalnizkodlamaci / Backend) ile AI Agent eşliğinde ortak çalışma yürütülmektedir. Kod çakışmalarını (merge conflict) sıfırlamak, geçmişi temiz tutmak ve CI/CD hattını verimli işletmek amacıyla standart bir Git & GitHub iş akışı kabul edilmiştir.

### 1. Dal (Branch) Stratejisi & İsimlendirme
- `main` dalı korumalıdır; doğrudan commit veya push yapılamaz.
- Kişi adına uzun yaşayan dallar (`yigit`, `ahmet` vb.) kesinlikle yasaktır.
- Kural: **1 İş = 1 Dal = 1 PR = İş bitince dal silinir.**
- Dal isimlendirme şablonu:
  - Frontend (AI + Winterus20): `ai/flutter-<kisa-is>` veya `mobile/<kisa-is>`
  - Backend (yalnizkodlamaci): `backend/<kisa-is>`
  - Ortak sözleşmeler: `docs/<kisa-is>`

### 2. Commit Mesaj Standardı (Conventional Commits)
- `feat(<alan>): ...` (Yeni özellik)
- `fix(<alan>): ...` (Hata düzeltmesi)
- `docs: ...` (Dokümantasyon)
- `chore: ...` (Yapılandırma, bağımlılıklar)

### 3. Pull Request & CI/CD Entegrasyonu
- Her dal GitHub'a pushlandığında PR açılır.
- GitHub Actions CI (`build-apk.yml`) `ai/**`, `mobile/**` ve `main` dallarındaki push/PR olaylarında otomatik APK derler.
- PR açıklamalarında zorunlu şablon kullanılır (Ne değişti?, API contract değişti mi?, Test adımları, TODO durumu).
- Telefonda test için `./scripts/get-apk.sh` kullanılır.

### 4. Merge Stratejisi: Squash and Merge
- PR'lar birleştirilirken **Squash and Merge** tercih edilir (`gh pr merge --squash --delete-branch`).
- Gerekçe: Geliştirme aşamasındaki ufak deneme ve ara commit'ler tek bir anlamlı commit haline getirilerek `main` dalı tertemiz bir geçmişe sahip olur.
- Merge işleminden sonra uzak dal GitHub tarafından otomatik silinir; yerel ortamda `git checkout main && git pull` yapılarak temiz döngü tamamlanır.

## Sonuçlar ve Avantajlar
- Frontend ve Backend ayrı klasörlerde ve ayrı dal önekleriyle çalıştığı için merge conflict riski ortadan kalkar.
- Termux ortamında `gh` CLI kullanımı sayesinde tarayıcıya bağımlı kalmadan hızlı PR açma ve kapatma sağlanır.
- Telefonda yerel Gradle derlemesi yükü olmadan her PR için buluttan doğrulanmış APK test edilebilir.
