# Yapılacaklar Listesi (Backlog & Roadmap)

## 📌 Faz 1: Mobil Çekirdek Altyapı & Tema Kurulumu
- [ ] **Temel Bağımlılıkların Eklenmesi (`pubspec.yaml`):**
  - [ ] `flutter_riverpod`, `dio`, `flutter_secure_storage`, `hive_flutter`, `intl`, `google_fonts`.
- [ ] **Ağ & İstemci Katmanı (`lib/core/network/`):**
  - [ ] `dio_client.dart` tekil örneği ve timeout yapılandırması.
  - [ ] `api_paths.dart` sabitleri (`/api/auth/login`, `/api/horoscope/daily` vb.).
  - [ ] `auth_interceptor.dart` (JWT Bearer otomatik ekleme ve 401 yakalama).
  - [ ] `api_response.dart` standart cevap zarfı (`success`, `data`, `message`).
- [ ] **Tasarım & Tema Sistemi (`lib/core/theme/`):**
  - [ ] Mistik & wellness pastel renk paleti (Lavanta, adaçayı, gül kurusu, derin uzay moru).
  - [ ] Tipografi ve genel `ThemeData` (Dark/Light uyumlu zarafet).
- [ ] **Navigasyon İskeleti:**
  - [ ] Ana `BottomNavigationBar` (Ana Sayfa, Burç, Enerji, I Ching, Yoga, Profil).

---

## 🔐 Faz 2: Kimlik Doğrulama & Oturum (Auth)
- [ ] **Kayıt Ol Ekranı (`features/auth/presentation/register_screen.dart`):**
  - [ ] İsim, e-posta, şifre, doğum tarihi (DatePicker), doğum saati, doğum yeri alanları.
  - [ ] `POST /api/auth/register` entegrasyonu.
- [ ] **Giriş Yap Ekranı (`features/auth/presentation/login_screen.dart`):**
  - [ ] E-posta & şifre formu, doğrulama kuralları.
  - [ ] `POST /api/auth/login` entegrasyonu.
  - [ ] JWT token'ın `flutter_secure_storage`'a güvenli yazılması.
- [ ] **Açılış & Oturum Kontrolü (Splash / Auth Gate):**
  - [ ] Kayıtlı token kontrolü ve otomatik ana sayfaya yönlendirme.

---

## 🔮 Faz 3: Günlük Burç & Astroloji Modülü (Horoscope)
- [ ] **Data & Domain:**
  - [ ] `DailyHoroscopeDto` model ve parser.
  - [ ] `horoscope_repository.dart` ve `horoscope_provider.dart`.
- [ ] **Presentation:**
  - [ ] Burç seçim çubuğu (12 burç sembolü).
  - [ ] Günün skoru (0-100), uğurlu rengi (hex renk kutusu) ve yorum kartı.
  - [ ] Loading, offline cache ve "Tekrar dene" hata durumu.

---

## ☯️ Faz 4: Yin-Yang Enerji Dengesi Modülü (Energy)
- [ ] **Data & Domain:**
  - [ ] `EnergyResponseDto` modeli (`yin`, `yang`, `balanceScore`, `suggestion`).
  - [ ] `energy_provider.dart`.
- [ ] **Presentation:**
  - [ ] Dairesel Yin-Yang enerji dengesi görseli / göstergesi.
  - [ ] Denge önerisi ve günlük farkındalık ipucu kartı.

---

## 🪙 Faz 5: I Ching Kehanet & Bilgelik Modülü (I Ching)
- [ ] **Data & Domain:**
  - [ ] `IChingCastRequest` ve `IChingResultDto` modelleri.
  - [ ] `iching_provider.dart`.
- [ ] **Presentation:**
  - [ ] Taktil sikke atma butonu ve görsel hekzagram (6 çizgi) animasyonu.
  - [ ] Hekzagram ismi, bilgelik metni ve tavsiye okuma ekranı.

---

## 🧘‍♀️ Faz 6: Yoga & Meditasyon Akışları (Yoga)
- [ ] **Data & Domain:**
  - [ ] `YogaSessionDto` modeli (`title`, `mood`, `durationMinutes`, `poses`, `imageUrl`).
  - [ ] `yoga_provider.dart`.
- [ ] **Presentation:**
  - [ ] Ruh hali filtre çipleri (*yorgun, stresli, enerjik, sakin, uykusuz*).
  - [ ] Yoga seans listesi ve detay sayfası.

---

## 👤 Faz 7: Profil, Ayarlar & Güvenlik
- [ ] Profil ekranında doğum haritası bilgileri görünümü.
- [ ] Güvenli çıkış yap (Logout - token temizleme).
- [ ] Çevrimdışı önbellek temizleme seçeneği.

---

## 🧪 Faz 8: Test & Doğrulama
- [ ] `test/` altında model ve repository birim testleri.
- [ ] `flutter analyze` sıfır hata/uyarı doğrulaması.
- [ ] GitHub Actions CI ile APK üretimi ve telefon üzerinde canlı test (`./scripts/get-apk.sh`).
