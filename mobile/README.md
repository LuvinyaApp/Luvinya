# Mobile - Luvinya Flutter App

Sahip: @Winterus20 + AI Agent
Stack: Flutter (Android), Dart, Riverpod, Dio, flutter_secure_storage, Hive, intl, google_fonts.

> Not: `go_router` henüz kullanılmıyor. Navigasyon `Navigator 1.0` + `AuthGate` ile yapılır.
> Fiziksel cihazda base URL: `--dart-define=API_BASE_URL=http://192.168.1.X:5000/api`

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
      constants/api_paths.dart
      constants/app_strings.dart
      mocks/*.mock.dart
      network/dio_client.dart
      network/api_response.dart
      storage/secure_storage_service.dart
      theme/
      utils/
    features/
      auth/data/{models,datasources,repositories}
      auth/domain/{entities,repositories}
      auth/presentation/{controllers/*_provider.dart,screens,widgets}
      home/presentation/screens/home_screen.dart
      horoscope/ (sırada)
      energy/ (sırada)
      iching/ (sırada)
      yoga/ (sırada)
  test/
```

## Kurallar (bkz /AGENTS.md)

- Her .dart başında dosya başlığı + `///` dokümantasyon + `// NEDEN:`.
- `backend/` klasörüne dokunma.
- Yeni servis `TODO(BACKEND)` etiketli olacak.
