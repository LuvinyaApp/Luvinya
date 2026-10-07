# Aktif Karalama & Düşünce Alanı (Active Scratchpad)

## Son Güncelleme: 2026-10-07

### Fikir Notları (Tasarım & UI/UX):
- Ana sayfada günün enerjisini gösterirken nefes alan bir daire animasyonu (breathing animation) eklenebilir. Kullanıcı ekrana dokunduğunda sakinleşme hissi verir.
- I Ching sikke atma ekranında `HapticFeedback.mediumImpact()` çağrısı ile sikkelerin yere düşme hissi verilebilir.
- Burç renkleri hex kodundan okunurken (`DailyHoroscopeDto.luckyColor`), renk string'i `#` ile başlasa da başlamasa da güvenle parse edecek bir extension yazılmalı:
  ```dart
  extension HexColor on String {
    Color toColor() {
      final hex = replaceAll('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    }
  }
  ```

### Fikir Notları (Mimari & Güvenlik):
- `DioClient`'ta Base URL debug modunda `kDebugMode` kontrolüyle:
  - Android Emulator: `http://10.0.2.2:5000/api`
  - Gerçek Cihaz (Termux üzerinden test): Yerel ağ IP'si veya ngrok/tunnel desteği.
- `flutter_secure_storage` Web'de fallback olarak şifreli local storage kullanıyor mu kontrol edilecek.

### Sıradaki Adım:
- `pubspec.yaml` içine temel paketlerin eklenmesi (`flutter_riverpod`, `dio`, `flutter_secure_storage` vb.).
- `lib/core/` temel katmanlarının hazırlanması.
