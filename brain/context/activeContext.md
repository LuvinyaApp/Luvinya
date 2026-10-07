# Canlı Oturum Bağlamı (Active Context - Working Memory)

> **Amaç:** Her yeni oturumda veya chat değişiminde AI Agent'ın sıfır bağlam kaybıyla anında işe devam edebilmesini sağlayan canlı çalışma hafızasıdır. Her seansın başında ve sonunda güncellenir.

---

## 🎯 Şu Anki Aktif Odak
- **Faz / Konu:** Living Memory Bank 2.0 İleri Düzey Güçlendirmesi Tamamlandı
- **Sırada:** Faz 1: Mobil Çekirdek Paketleri (`mobile/pubspec.yaml`) & `lib/core/` Dizin Mimarisi
- **Aktif Çalışılan Dosyalar:**
  - `brain/context/activeContext.md`
  - `brain/context/learnings.md`
  - `brain/mocks/*.json`
  - `scripts/verify-brain.sh`
  - `AGENTS.md`

---

## 🕒 Son 3 Adımda Ne Yapıldı?
1. `brain/context/activeContext.md` (canlı seans köprüsü) ve `brain/context/learnings.md` (tuzaklar ve tecrübe kütüğü) oluşturuldu.
2. `docs/api-contract.md` ile birebir uyumlu 6 adet JSON yanıt şablonu `brain/mocks/` altına yerleştirildi.
3. `scripts/verify-brain.sh` doğrulama betiği yazılarak çalıştırıldı (0 hata, 0 uyarı ile tam doğrulandı) ve `AGENTS.md` güncellendi.

---

## ⏭️ Sıradaki Acil Adımlar (Immediate Next Steps)
1. [ ] `mobile/pubspec.yaml` bağımlılıklarının eklenmesi (`flutter_riverpod`, `dio`, `flutter_secure_storage`, `hive_flutter`, `intl`, `google_fonts`).
2. [ ] `lib/core/` çekirdek yapısının kurulması (`network/dio_client.dart`, `constants/api_paths.dart`, `theme/app_colors.dart`).
3. [ ] `test/` altında ilk unit testlerin yazılması ve GitHub Actions ile ilk APK derlemesinin tetiklenmesi.

---

## ⚠️ Aktif Blokajlar & Risk Notları
- **Backend Durumu:** C# backend geliştiricisi (`yalnizkodlamaci`) henüz API'yi canlıya almadı; tüm testler `brain/mocks/` üzerinden %100 sözleşme uyumlu yapılacak.
- **Termux Kısıtı:** Telefonda yerel Gradle/APK build çalıştırılmayacak; bulutta GitHub Actions kullanılacak.
