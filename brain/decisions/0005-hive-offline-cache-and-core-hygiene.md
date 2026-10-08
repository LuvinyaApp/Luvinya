# ADR 0005: Hive Offline Cache + Core Hijyen Sertleştirme

## Durum
Kabul Edildi (Accepted)

## Tarih
2026-10-08

## Bağlam
- `tech-context.md` Hive'ı zorunlu kılar, `pubspec.yaml` içinde yoktu.
- `api-contract.md` offline kuralı Hive cache ister, gömülü içerik yasaklar.
- Production repository içinde mock veri + burç hesabı yaşıyordu.
- State dosyaları `*_provider.dart` kuralına uymuyordu, Türkçe metinler widget içine gömülüydü.

## Karar
1. `hive` + `hive_flutter` eklendi (sadece backend yanıtı kopyası için, gömülü içerik yok).
2. Mock üretimi `lib/core/mocks/auth_mock_data.mock.dart` içine izole edildi, repository sadece delege eder. Mock sadece `kDebugMode` + bağlantı hatasında çalışır.
3. `auth_controller.dart` -> `auth_provider.dart`, `email_verification_controller.dart` -> `email_verification_provider.dart` olarak yeniden adlandırıldı.
4. Türkçe metinler `lib/core/constants/app_strings.dart` içinde toplandı.
5. `lib/core/utils/` (hex renk, tarih) açıldı, `features/home/` ayrıştırıldı.
6. Dio timeout 5sn'ye çekildi, base URL `--dart-define=API_BASE_URL` ile ezilebilir.

## Sonuçlar
- Release APK'da sahte oturum riski kalktı.
- `go_router` eklenmedi (kullanılmıyor, README düzeltildi).
- Backend canlanınca `AuthMockData` + fallback bayrağı silinecek (TODO(BACKEND) işaretli).
