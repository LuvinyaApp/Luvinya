# Luvinya API Contract v3 (MVP)

> Tek doğruluk kaynağı. Kod değil bu dosya haklıdır.
> Backend: C# ASP.NET Core (net10) + SQL Server 2022 (EF Core, `Users` tablosu) + Redis (geçici kullanıcı + reset kodu) + RabbitMQ (e-posta kuyrukları)
> Mobil: Flutter (Dart) -> Dio ile tüketir.
> v3 tarihi: 2026-10-10. v2'den farklar: kalıcı DB JSON'dan SQL Server'a taşındı, Docker desteği eklendi, ForgotPassword/ResetPassword uçları açıldı.
> Değişiklikte bu dosyayı + Swagger'ı aynı PR'da güncelle.

## 0. Ortak Kurallar

- Base URL:
  - `dotnet run` (http profili): `http://10.0.2.2:5073` (emulator) / `http://localhost:5073` (Swagger)
  - Docker (`backend/docker-compose.yml`): host port **5000** -> container 8080. Emulator: `http://10.0.2.2:5000`, PC: `http://localhost:5000`.
  - Fiziksel cihazda `10.0.2.2` çalışmaz; `--dart-define=API_BASE_URL=http://192.168.1.X:5000` (docker) veya `:5073` (dotnet run) ile ezilir.
- Route'larda `/api` prefix'i **YOK**. Uçlar `/Auth/Register` şeklindedir (routing case-insensitive).
- Swagger (local): `http://localhost:5073/swagger` (dotnet run) veya `http://localhost:5000/swagger` (docker). Sadece Development ortamında açık.
- Response zarfı **YOK**: her endpoint kendi anonim gövdesini döner (camelCase).
- Hata formatı: `BadRequest("metin")` / `Unauthorized("metin")` -> HTTP 400/401 + **düz string gövde**.
- Tarih: `YYYY/MM/DD` (slash kilit, tire yasak). `SecurityHelper.TarihGecerliMi` bunu zorlar (1900-2026, ay 1-12, gün 1-31).
- C# PascalCase -> JSON camelCase. Enum'lar **sayı** olarak serialize edilir (`JsonStringEnumConverter` YOK).
- Token: `TokenService.CreateToken(IEnumerable<Claim>)` -> access token **15 dakika** geçerli (claim'ler: `nameid`=userId, `unique_name`=username, `email`). Refresh token 7 gün, kullanıcı kaydına yazılır; **refresh endpoint'i henüz yoktur**.
- TODO(BACKEND): Access token süresi dolunca Flutter 401 alıp oturumu temizler; refresh endpoint eklenince kalıcı oturum mümkün olacak.

## 1. Auth (backend: `WebAPI/Controllers/AuthController.cs`, route prefix `Auth`)

### POST /Auth/Register

> Kaydı başlatır. Kullanıcı kalıcı kaydedilmez; Redis'te 15 dakikalık `pending:{email}` anahtarıyla tutulur, 6 haneli OTP `email-dogrulama-kuyrugu` kuyruğuna yazılır. Token **dönmez**.

C# DTO (`Domain/DTO/UserRegisterDTO.cs`): `Username` (min 2, unique), `Email` (unique), `Password`, `Date` (YYYY/MM/DD), `Gender` (enum sayı: Erkek=1, Kadın=2, Belirtilmemiş=3).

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

Response 200:

```json
{
  "message": "Kayıt talebiniz alındı. E-posta adresinize gönderilen doğrulama kodunu giriniz.",
  "verificationCodeDebug": "849201"
}
```

- `verificationCodeDebug`: yalnızca Swagger ile manuel test içindir; mobil uygulama bunu ASLA göstermez/saklamaz.

Hatalar (düz string): `400`: `Bu e-posta adresi zaten sistemde kayıtlı!` / `Bu kullanıcı adı daha önce alınmış...` / e-posta-tarih-cinsiyet doğrulama mesajları.

### POST /Auth/Login

> Giriş **kullanıcı adı** ile yapılır. `UserManager.GirisYap` sadece `Username` alanına bakar; e-posta eşleşmesi YOKTUR.

C# DTO (`Domain/DTO/UserLoginDTO.cs`): `Username`, `Password`.

Request JSON: `{ "username": "merve", "password": "123456" }`

Response 200:

```json
{
  "message": "Giriş işlemi başarıyla tamamlandı!",
  "accessToken": "jwt...",
  "refreshToken": "base64..."
}
```

- `userId` ve `sign` dönmez. userId yalnızca access token payload'ındaki `nameid` claim'indedir; Flutter JWT decode ile alır.
- Hata: `401` + `Kullanıcı adı veya şifre hatalı!`

### POST /Auth/VerifyEmail

> Redis'teki bekleyen kaydı onaylar, kalıcı kullanıcıyı SQL Server `Users` tablosuna yazar, pending kaydını siler ve token döner.

C# DTO (`Domain/DTO/VerifyEmailDTO.cs`): `Email`, `Code`.

Request JSON: `{ "email": "merve@mail.com", "code": "849201" }`

Response 200:

```json
{
  "message": "E-posta başarıyla doğrulandı, hesap aktif edildi!",
  "accessToken": "jwt...",
  "refreshToken": "base64..."
}
```

Hatalar (düz string): `400`: `E-posta adresi ve doğrulama kodu boş bırakılamaz!` / `Bu e-posta adresine ait bekleyen bir kayıt bulunamadı veya süresi dolmuş.` / `Doğrulama kodunun süresi dolmuş...` / `Girilen doğrulama kodu hatalı!`

### POST /Auth/ForgotPassword (v3 YENİ)

> Kayıtlı e-postaya 6 haneli sıfırlama kodu gönderir. Kod Redis'te 10 dakikalık `reset:{email}` anahtarıyla tutulur, `sifre-sifirlama-kuyrugu` kuyruğuna yazılır (`SifreSifirlamaKuyrukDinleyicisi` e-postalar).

C# DTO (`Domain/DTO/ForgotPasswordDTO.cs`): `Email`.

Request JSON: `{ "email": "merve@mail.com" }`

Response 200:

```json
{
  "message": "Şifre sıfırlama kodu e-posta adresinize gönderildi.",
  "verificationCodeDebug": "123456"
}
```

- `verificationCodeDebug`: register'daki kuralın aynısı — yalnızca Swagger testi içindir, mobil ASLA göstermez.
- Hata: `400` + `Bu e-posta adresine ait bir hesap bulunamadı.`

### POST /Auth/ResetPassword (v3 YENİ)

> Kodu doğrulayıp şifreyi günceller (HMACSHA512 hash/salt yenilenir, refresh token sıfırlanır). Başarıda login ekranına dönülür.

C# DTO (`Domain/DTO/ResetPasswordDTO.cs`): `Email`, `Code`, `NewPassword`.

Request JSON: `{ "email": "merve@mail.com", "code": "123456", "newPassword": "yeni123" }`

Response 200: `{ "message": "Şifreniz başarıyla güncellendi. Yeni şifrenizle giriş yapabilirsiniz." }`

Hatalar (düz string): `400`: `Şifre sıfırlama talebi bulunamadı veya süresi dolmuş...` / `Girilen doğrulama kodu hatalı!`

### POST /Auth/ResendCode

> **DURUM: YOK.** Flutter buton akışını korur; backend eklenene kadar istek 404 döner.
> TODO(BACKEND): 60 saniye cooldown ile kod yeniden üretecek endpoint eklenecek.

### POST /Auth/KuyrukStresTesti?adet=1000

> Yük testi ucu. `email-dogrulama-kuyrugu` kuyruğuna N adet mesaj basar, `{mesaj, gonderilenAdet}` döner. Mobil uygulama bu ucu ÇAĞIRMAZ (yalnızca Swagger/manuel test).

### GET /Profile/BilgilerimiGetir (Auth gerekli)

> JWT koruma kapısını sınayan örnek korumalı uç.

Response 200: `{ "mesaj": "...", "girisYapanAdam": { "id": "guid", "kullaniciAdi": "merve", "mail": "merve@mail.com" } }`

## 2-5. Astroloji / Enerji / I Ching / Yoga

> **DURUM: YOK.** `Horoscope/Energy/Iching/Yoga` controller'ları henüz mevcut değildir. Flutter yolları `ApiPaths` içinde rezerve, TODO(BACKEND) işaretli.

## 6. Backend Altyapı (v3 gerçekleşen)

```text
backend/
  Domain/       # User, PendingUser, Gender, DTO'lar (Forgot/Reset dahil)
  Manager/      # UserManager (SQL), PendingUserManager (Redis), Mappers
  Service/      # Database/Sql/SqlService, Database/Json/JsonService (pasif),
                # RedisService, BackgroundService/RabbitMqService,
                # BackgroundService/EmailKuyrukDinleyicisi,
                # BackgroundService/SifreSifirlamaKuyrukDinleyicisi,
                # EmailService, TokenService (claims tabanlı), SecurityHelper
  WebAPI/       # Program.cs, Controllers/(Auth, Profile), Data/AppDbContext,
                # Migrations/, appsettings.json, Dockerfile, docker-compose.yml
```

- Kalıcı kullanıcılar: SQL Server `LuvinyaDb.dbo.Users` (EF Core). `Program.cs` açılışta `db.Database.EnsureCreated()` çalıştırır — tablo **otomatik** kurulur, manuel migration gerekmez.
- Bekleyen kayıtlar: Redis (`pending:{email}` 15 dk, `reset:{email}` 10 dk).
- E-posta: RabbitMQ kuyrukları (`email-dogrulama-kuyrugu`, `sifre-sifirlama-kuyrugu`) + SMTP (Gmail).
- Docker: `backend/docker-compose.yml` 4 servis (api:5000->8080, sql:1433, redis:6379, rabbitmq:5672+15672). API connection string'leri compose env'den gelir (`ConnectionStrings__DefaultConnection`, `ConnectionStrings__Redis`, `RabbitMQ__HostName`).
- UYARI (backend'e iletildi): `backend/Dockerfile` `sdk:8.0`/`aspnet:8.0` kullanırken `WebAPI.csproj` `net10.0` hedefler; imaj `sdk:10.0`/`aspnet:10.0` olmalıdır, aksi halde `docker build` başarısız olur. AI `backend/` dosyasına dokunamaz, düzeltme backend PR'ında yapılmalıdır.

## 7. v2 -> v3 Fark Özeti (Frontend'in uyarladığı noktalar)

| Konu | v2 | v3 (gerçek backend) |
| :--- | :--- | :--- |
| Kalıcı DB | `kullanicilar.json` | SQL Server `LuvinyaDb.dbo.Users` (EF Core, EnsureCreated otomatik) |
| Local çalıştırma | `dotnet run` (5073) | Aynı + Docker alternatifi (host 5000) |
| ForgotPassword | Yok | `POST /Auth/ForgotPassword` (Flutter eklendi, debug kodu gizli) |
| ResetPassword | Yok | `POST /Auth/ResetPassword` (Flutter eklendi) |
| TokenService | `CreateToken(User)` | `CreateToken(IEnumerable<Claim>)` (yanıt şeması aynı, 15 dk) |
| Kuyruk dinleyici | 1 (e-posta doğrulama) | 2 (doğrulama + şifre sıfırlama) |

---
v3 kilit: 2026-10-10 (frontend senkronu: `ai/flutter-forgot-password-sync`).
