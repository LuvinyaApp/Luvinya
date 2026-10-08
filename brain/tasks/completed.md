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

## 📅 2026-10-08
- [x] **Faz 1: Minimalist Auth, Onboarding & Güvenlik Altyapısı (`ai/flutter-auth-feature`):**
  - **Tasarım Sistemi:** Warm Ceramic & Sage Zen renk ve editoryal tipografi sistemi (`app_colors.dart`, `app_typography.dart`, `app_theme.dart`) kuruldu.
  - **Core & Ağ Altyapısı:** Riverpod, Dio tekil istemci, `flutter_secure_storage` (Android Keystore şifreli JWT depolama), API zarfı (`ApiResponse<T>`) ve `ApiPaths` oluşturuldu.
  - **Auth Modülü:** `RegisterRequestDto`, `LoginRequestDto`, `AuthResponseDto`, `UserSession`, `AuthRemoteDatasource`, `AuthRepositoryImpl`, `AuthController` Clean Architecture prensipleriyle kodlandı.
  - **Ekranlar & Akış:** `WelcomeScreen`, `LoginScreen`, `RegisterScreen` (Takvimli doğum tarihi seçici, 3 seçenekli cinsiyet seçici, göksel karşılama dialogu) ve oturum durumuna göre yönlendiren `AuthGate` hayata geçirildi.
  - **Sözleşme & Doğrulama:** `docs/api-contract.md` güncellendi, C# `RegisterRequest` DTO'su ile mobil DTO tam senkronize edildi.
  - **Test & CI:** `test/auth_dto_test.dart` ve `test/widget_test.dart` testleri yazıldı, GitHub Actions üzerinde APK bulut derlemesi başarıyla doğrulandı.

