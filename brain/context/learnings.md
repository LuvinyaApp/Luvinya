# Öğrenilen Dersler & Tuzaklar Kütüğü (Learnings & Gotchas)

> **Amaç:** AI Agent'ın daha önce karşılaştığı teknik engelleri, ortam kısıtlarını ve mimari çözümleri unutmamasını sağlayarak aynı hataya iki kez düşmesini engelleyen episodik hafıza tablosudur.

---

## 📱 1. Termux & Mobil Donanım Kısıtları
- **Gotcha 1 (OOM & Isınma):** Termux üzerinde yerel `flutter build apk` veya `gradlew assemble` komutları çalıştırıldığında Android işletim sistemi RAM yetersizliğinden (OOM) derleme sürecini veya Termux'u öldürür.
  - **Çözüm:** Telefonda yerel derleme denenmez. Her `git push` ile GitHub Actions bulutta derler; telefondan `./scripts/get-apk.sh` ile çekilir.
- **Gotcha 2 (Dosya İzinleri):** Yeni oluşturulan `.sh` betiklerinin Termux'ta çalışabilmesi için `chmod +x <dosya>` yapılması zorunludur.

---

## 🌐 2. Ağ, API ve Dio İstemcisi
- **Gotcha 3 (Android Emulator vs Fiziksel Cihaz IP'si):**
  - Android Emulator localhost'u `10.0.2.2:PORT`'tur; **PORT = 5073** (backend launchSettings http profili). v1'deki 5000 YANLIŞ.
  - Ancak Termux/fiziksel telefon üzerinde test ederken `10.0.2.2` çalışmaz; yerel ağ IP'si (örn. `192.168.1.X:5073`) veya ngrok/cloudflare tüneli gerekir.
  - **Çözüm:** `--dart-define=API_BASE_URL=http://192.168.1.X:5073` ile ezilir.
- **Gotcha 4 (Dio Timeout Güvencesi):** Mobil ağ bağlantıları kararsız olabilir. Dio varsayılan olarak sonsuz bekleme yapmamalıdır (`connectTimeout: 5000ms`, `receiveTimeout: 5000ms` set edilmeli).
- **Gotcha 5 (401 Sonsuz Döngüsü):** `AuthInterceptor` içinde 401 hatası yakalanırken, logout isteği veya refresh token isteği tekrar 401 dönerse sonsuz döngüye girilmemesi için `extra['isRetry']` veya benzeri koruma bayrağı konmalıdır.
- **Gotcha 14 (Backend'de Response Zarfı Yok):** Backend `{success,data,message}` zarfı KULLANMAZ; her endpoint kendi anonim gövdesini döner ve hata olarak **düz string** (Accept: application/json iken tırnaklı JSON string literali) gönderir. Parse `ApiErrorParser` ile merkezidir.
- **Gotcha 15 (Enum Sayısal serialize edilir):** Backend'de `JsonStringEnumConverter` YOK. `gender` alanı string değil **sayı** gönderilmeli (Erkek=1, Kadın=2, Belirtilmemiş=3); string `female` gönderimi model bağlamada 400 döner.
- **Gotcha 16 (Login username ile, userId JWT'ten):** Backend girişi sadece `username` ile yapar (e-posta eşleşmesi yok). Yanıtlarda `userId`/`sign` dönmez; userId token payload'ındaki `nameid` claim'inden çıkarılır (`JwtPayloadParser`).
- **Gotcha 17 (Username unique + min 2, tek değer):** Kayıt ilk alanı gerçek isim değil unique `username` alanıdır (her kişide bir tane). Backend `UserManager.KullaniciMusaitMi` çakışmada 400 + `Bu kullanıcı adı daha önce alınmış...` döner; Flutter `ApiErrorParser._mapKnownMessage` ile sabit Türkçe mesaja çevirir. İstemci validasyonu sözleşmeyle aynıdır: min 2, desen `^[a-zA-Z0-9._]+$`. Dart'ta isim `username` (camelCase), C#'ta `Username` (PascalCase).

---

## 🎨 3. UI/UX & Flutter Ekosistemi
- **Gotcha 6 (Hex Renk Formatı):** Backend `DailyHoroscopeDto.luckyColor` alanını bazen `#E8B4B8`, bazen `E8B4B8` şeklinde gönderebilir.
  - **Çözüm:** `String.toColor()` extension'ı başında `#` olup olmadığını temizlemeli ve `0xFF` alfa kanalını eklemelidir.
- **Gotcha 7 (Riverpod ref.read vs ref.watch):**
  - `build()` fonksiyonu içinde asla `ref.read` kullanılmaz; UI reaktivitesi için `ref.watch` zorunludur.
  - Buton tıklama event'lerinde (`onPressed`) ise rebuild tetiklememek için `ref.read` tercih edilir.
- **Gotcha 8 (Burç İsimleri Standartı):** Backend İngilizce küçük harf bekler (`aries, taurus, gemini...`). UI'da kullanıcıya Türkçe başlık ("Koç", "Boğa") gösterilirken API isteğine mutlaka İngilizce karşılığı gönderilmelidir.

---

## 🔒 4. Güvenlik
- **Gotcha 9 (Loglarda Token İfşası):** Dio `LogInterceptor` kullanılırken `requestHeader: false` veya token alanını maskeleyen özel interceptor kullanılmalıdır. `flutter_secure_storage`'daki token asla console loglarına basılmaz.

---

## 🐙 5. Git, GitHub & Ekip İşbirliği (Branch, PR, Conflict)
- **Gotcha 10 (Uzun Ömürlü Dal Tuzağı):** Kişi adına açılan dallar (`yigit`, `ahmet`) zamanla ana daldan (`main`) kopar ve devasa çakışmalara yol açar.
  - **Kural:** Her iş için kısa ömürlü dal açılır (`ai/flutter-...` veya `backend/...`). İş tamamlanıp PR merge edilince o dal silinir.
- **Gotcha 11 (Eski Main Üzerine PR Açma):** Dal geliştirilirken arkadaşın `main`'e yeni kod eklemişse doğrudan merge etmek yerine dal içinde `git fetch origin && git merge origin/main` yapılarak çakışma erkenden kendi dalında çözülmelidir.
- **Gotcha 12 (Commit Kalabalığı vs Squash Merge):** Geliştirme sürecindeki onlarca ufak commit'in `main` geçmişini kirletmemesi için PR birleştirilirken mutlaka **Squash and Merge** (`gh pr merge --squash --delete-branch`) kullanılır.
- **Gotcha 13 (Termux GH CLI Pratikliği):** Termux'ta `gh` CLI kurulu ve oturumu açıktır. Tarayıcıya geçmeye gerek kalmadan `gh pr create` ile doğrudan terminalden PR açılabilir.

