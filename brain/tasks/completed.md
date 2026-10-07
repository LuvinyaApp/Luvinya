# Tamamlanan Görevler Tarihçesi (Completed Tasks)

## 📅 2026-10-07
- [x] **Proje İskeleti & Kural Sözleşmesi:**
  - `AGENTS.md` oluşturuldu; katı frontend-backend sınırları belirlendi (Flutter=AI, Backend=İnsan).
  - `docs/api-contract.md` sözleşmesi tanımlandı (v1 MVP).
- [x] **Mobil Proje Başlangıcı (`mobile/`):**
  - Flutter projesi iskeleti oluşturuldu.
- [x] **Bulut Derleme (CI/CD) & Mobil İş Akışı:**
  - Telefonda yerel derleme yasaklandı (OOM ve aşırı ısınmayı önleme kararı).
  - `.github/workflows/build-apk.yml` oluşturuldu (GitHub Actions ile otomatik APK üretimi).
  - `scripts/get-apk.sh` yazıldı (Termux üzerinden tek komutla telefonun İndirilenler klasörüne APK indirme ve kurulum başlatma).
- [x] **Living Memory Bank (`brain/`) Kurulumu & 2.0 İleri Güçlendirmesi:**
  - İkinci beyin mimarisi kuruldu, bağlam, kararlar ve görev şablonları eklendi.
  - `brain/context/activeContext.md` (Canlı seans köprüsü - Working memory) entegre edildi.
  - `brain/context/learnings.md` (Episodik tecrübe kütüğü & tuzaklar) oluşturuldu.
  - `brain/mocks/` altına sözleşmeye %100 uyumlu 6 adet JSON yanıt şablonu yerleştirildi.
  - `scripts/verify-brain.sh` doğrulama otomasyonu yazıldı ve yeşil doğrulandı.
  - `AGENTS.md` ve `brain/README.md` yeni hafıza mimarisiyle güncellendi.

