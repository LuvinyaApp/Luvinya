# ADR 0002: Bulut Derleme (CI/CD) ve Termux Yerel Derleme Yasağı

## Durum
Kabul Edildi (Accepted) & Canlı Doğrulandı

## Tarih
2026-10-07

## Karar Özeti ve Arka Plan
Geliştirme ortamı doğrudan Android / Termux üzerinde koşan bir ortamdır. Termux üzerinde Android SDK, Gradle daemon ve Kotlin derleyicisi çalıştırmak; mobil cihazın RAM limitlerini aşmasına (OOM Killer), telefonun aşırı ısınmasına, pil sağlığının bozulmasına ve geliştirme seanslarının çökmesine neden olur.

Bu nedenle:
1. **Yerel Derleme Kuralı:** Termux üzerinde yerel Gradle ve APK build komutları (`flutter build apk`, `./gradlew assembleRelease` vb.) **kesin olarak yasaklandı**.
2. **GitHub Actions Entegrasyonu:** Tüm derleme yükü GitHub sunucularına devredildi (`.github/workflows/build-apk.yml`). Her `git push` veya PR işleminde bulutta otomatik debug APK derlenir.
3. **get-apk.sh Otomasyonu:** Geliştiricinin Termux'tan tek komutla en güncel APK'yı indirip telefonuna yüklemesi için `scripts/get-apk.sh` betiği devreye alındı.

## Kazanımlar
- Telefonun donanımı zorlanmaz, 0 riskli ve stabil bir geliştirme akışı sağlanır.
- Derleme 2-3 dakikada temiz bulut ortamında gerçekleşir.
- Üretilen APK doğrudan telefonun `İndirilenler` klasörüne aktarılır ve `termux-open` ile derhal test edilebilir.
