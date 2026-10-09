# Luvinya API Contract v2 (MVP)

> Tek doğruluk kaynağı. Kod değil bu dosya haklıdır.
> Backend: C# ASP.NET Core (net10) + Redis (geçici kullanıcı) + RabbitMQ (e-posta kuyruğu) + JSON dosya DB (`kullanicilar.json`)
> Mobil: Flutter (Dart) -> Dio ile tüketir.
> v2 tarihi: 2026-10-09. Bu sürüm, backend'in **gerçekleşen** koduyla senkronlanmıştır (v1'den büyük sapmalar var, bkz Bölüm 7).
> Değişiklikte bu dosyayı + Swagger'ı aynı PR'da güncelle.

## 0. Ortak Kurallar

- Base URL (emulator): `http://10.0.2.2:5073`
  - **NOT (v2):** Backend `launchSettings.json` http profilinde port **5073**'te dinler. v1'deki 5000 YANLIŞTIR.
  - **NOT (v2):** Route'larda `/api` prefix'i **YOK**. Uçlar `/Auth/Register` şeklindedir (ASP.NET Core routing case-insensitive: `/auth/register` da çalışır).
- Swagger (local): `http://localhost:5073/swagger` (sadece Development ortamında açık).
- Response zarfı **YOK**: Backend `{ success, data, message }` zarfı KULLANMAZ. Her endpoint kendi anonim gövdesini döner (camelCase).
- Hata formatı: `BadRequest("metin")` / `Unauthorized("metin")` -> HTTP 400/401 + **düz string gövde** (Accept: application/json iken tırnaklı JSON string literali).
- Tarih: `YYYY/MM/DD` (slash kilit, tire yasak). `SecurityHelper.TarihGecerliMi` bunu zorlar.
- C# PascalCase -> JSON camelCase. Enum'lar **sayı** olarak serialize edilir (Program.cs'de `JsonStringEnumConverter` YOK).
- Token: `TokenService.CreateToken` -> access token **15 dakika** geçerli; ayrıca refresh token üretilir (7 gün) ve kullanıcı kaydına yazılır, **ancak refresh endpoint'i henüz yoktur**.
- TODO(BACKEND): Access token süresi dolduğunda Flutter 401 alıp oturumu temizler; refresh endpoint eklenince kalıcı oturum mümkün olacak.

## 1. Auth (backend: `WebAPI/Controllers/AuthController.cs`, route prefix `Auth`)

### POST /Auth/Register

> Amaç: Kaydı başlatır. Kullanıcı **kalıcı olarak kaydedilmez**; Redis'te 15 dakikalık `pending:{email}` anahtarıyla tutulur, 6 haneli OTP kodu RabbitMQ kuyruğuna (`email-dogrulama-kuyrugu`) yazılır. Token **dönmez**.

C# DTO (`Domain/DTO/UserRegisterDTO.cs`):

```csharp
public readonly struct UserRegisterDTO(
    string Username,   // min 2, unique
    string Email,      // unique
    string Password,   // HMACSHA512 hash/salt ile saklanır
    string Date,       // YYYY/MM/DD
    Gender Gender      // enum sayı: Erkek=1, Kadın=2, Belirtilmemiş=3
);
```

Request JSON:

```json
{
  "username": "merve",
  "email": "merve@mail.com",
  "password": "123456",
  "date": "2000/05/12",
  "gender": 2
}
```

- **NOT (v2):** `name`/`birthDate` alanları YOK; backend `username` ve `date` bekler.
- **NOT (v2):** `gender` string (`"female"`) değil **sayı** olmalıdır; string gönderilirse model bağlama 400 döner.

Response 200 (anonim):

```json
{
  "message": "Kayıt talebiniz alındı. E-posta adresinize gönderilen doğrulama kodunu giriniz.",
  "verificationCodeDebug": "849201"
}
```

- `verificationCodeDebug`: backend geliştiricisinin manuel testi içindir; mobil uygulama bunu ASLA göstermez/saklamaz.

Hatalar (düz string gövde):
- `400`: `Bu e-posta adresi zaten sistemde kayıtlı!` / `Bu kullanıcı adı daha önce alınmış, lütfen başka bir tane deneyin!` / e-posta-tarih-cinsiyet doğrulama mesajları.

### POST /Auth/Login

> **NOT (v2):** Giriş **kullanıcı adı** ile yapılır. `UserManager.GirisYap` sadece `Username` alanına bakar; e-posta ile eşleşme YOKTUR.

C# DTO (`Domain/DTO/UserLoginDTO.cs`):

```csharp
public readonly struct UserLoginDTO(string Username, string Password);
```

Request JSON:

```json
{ "username": "merve", "password": "123456" }
```

Response 200 (anonim):

```json
{
  "message": "Giriş işlemi başarıyla tamamlandı!",
  "accessToken": "jwt...",
  "refreshToken": "base64..."
}
```

- **NOT (v2):** `userId` ve `sign` dönmez. userId yalnızca access token payload'ındaki `nameid` claim'indedir; Flutter bunu JWT decode ile alır.
- Hata: `401` + `Kullanıcı adı veya şifre hatalı!`

### POST /Auth/VerifyEmail

> Amaç: Redis'teki bekleyen kaydı onaylar, kalıcı kullanıcıyı `kullanicilar.json`'a yazar, pending kaydını siler ve token döner.

C# DTO (`Domain/DTO/VerifyEmailDTO.cs`):

```csharp
public readonly struct VerifyEmailDTO(string Email, string Code);
```

Request JSON:

```json
{ "email": "merve@mail.com", "code": "849201" }
```

Response 200 (anonim):

```json
{
  "message": "E-posta başarıyla doğrulandı, hesap aktif edildi!",
  "accessToken": "jwt...",
  "refreshToken": "base64..."
}
```

Hatalar (düz string gövde):
- `400`: `E-posta adresi ve doğrulama kodu boş bırakılamaz!`
- `400`: `Bu e-posta adresine ait bekleyen bir kayıt bulunamadı veya süresi dolmuş.`
- `400`: `Doğrulama kodunun süresi dolmuş. Lütfen tekrar kayıt olun.`
- `400`: `Girilen doğrulama kodu hatalı!`

### POST /Auth/ResendCode

> **DURUM: YOK.** v1 sözleşmesinde vardı; backend'de implemente edilmedi.
> Flutter tarafı buton akışını korur; backend eklenene kadar istek 404 döner.
> TODO(BACKEND): 60 saniye cooldown ile kod yeniden üretip kuyruğa atacak endpoint eklenecek.

### GET /Profile/BilgilerimiGetir (Auth: gerekli)

> Amaç: JWT doğrulamasını (koruma kapısını) sınamak için örnek korumalı uç.

Response 200 (anonim):

```json
{
  "mesaj": "...",
  "girisYapanAdam": { "id": "guid", "kullaniciAdi": "merve", "mail": "merve@mail.com" }
}
```

## 2-5. Astroloji / Enerji / I Ching / Yoga

> **DURUM: YOK.** Backend'de `Horoscope/Energy/Iching/Yoga` controller'ları henüz mevcut değildir.
> Flutter tarafında yollar `ApiPaths` içinde rezerve edilmiştir ve TODO(BACKEND) ile işaretlidir.
> Bu modüller eklenince v1'deki DTO şemaları temel alınıp buraya taşınacak.

## 6. Backend Beklenen Dosya Yapısı (gerçekleşen)

```text
backend/
  Domain/       # User, PendingUser, Gender, DTO'lar
  Manager/      # UserManager, PendingUserManager, Mappers
  Service/      # JsonService, RedisService, RabbitMqService, EmailService, TokenService, SecurityHelper
  WebAPI/       # Program.cs, Controllers/(Auth, Profile), appsettings.json, launchSettings.json
```

## 7. v1 -> v2 Fark Özeti (Frontend'in uyarladığı noktalar)

| Konu | v1 (eski sözleşmede) | v2 (gerçek backend) |
| :--- | :--- | :--- |
| Base URL | `http://10.0.2.2:5000/api` | `http://10.0.2.2:5073` (prefix yok) |
| Response zarfı | `{success,data,message}` | Yok; anonim gövde + düz string hata |
| Register | `{name,birthDate,gender:string}` -> token döner | `{username,date,gender:int}` -> token DÖNMEZ |
| Login | `email` | `username` |
| VerifyEmail yanıt | `{userId,token,sign}` | `{message,accessToken,refreshToken}` |
| Burç (sign) | Register yanıtında | Hiçbir yanıtta YOK (TODO) |
| Resend code | 200 / 429 | Endpoint YOK (404) |
| Token süresi | 7 gün | 15 dakika (refresh endpoint yok) |

---
v2 kilit: 2026-10-09 (frontend senkronu: `ai/flutter-backend-sync`). Sonraki değişimde versiyon artır + AGENTS.md Bölüm 9'a uy.
