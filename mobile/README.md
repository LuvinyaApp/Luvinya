# Mobile - Luvinya Flutter App

Sahip: @Winterus20 + AI Agent
Stack: Flutter (Android), Dart, Riverpod, Dio, Hive, go_router.

## Çalıştırma ve Test

### Telefonda Geliştirme (Termux / CI/CD)
1. Değişiklikler pushlandığında GitHub Actions otomatik olarak APK derler (`build-apk.yml`).
2. Derlenen APK'yı telefona tek komutla indirip kurmak için:
   ```bash
   ./scripts/get-apk.sh
   ```
   (Dosya `İndirilenler/luvinya` klasörüne iner ve `termux-open` ile doğrudan Android yükleme ekranı açılır.)

### Bilgisayarda / Emülatörde
```bash
cd mobile
flutter pub get
flutter run
```

- API base (emulator): `http://10.0.2.2:5000/api`
- API sözleşmesi: `../docs/api-contract.md`

## Beklenen yapı

```text
mobile/
  lib/
    core/
      network/dio_client.dart
      constants/api_paths.dart
    features/
      auth/
      horoscope/
      energy/
      iching/
      yoga/
      home/
  test/
```

## Kurallar (bkz /AGENTS.md)

- Her .dart başında dosya başlığı + `///` dokümantasyon + `// NEDEN:`.
- `backend/` klasörüne dokunma.
- Yeni servis `TODO(BACKEND)` etiketli olacak.
