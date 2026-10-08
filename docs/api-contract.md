# Luvinya API Contract v1 (MVP)

> Tek doğruluk kaynağı. Kod değil bu dosya haklıdır.
> Backend: C# ASP.NET Core 8 + JSON dosya DB
> Mobil: Flutter (Dart) -> Dio ile tüketir.
> Değişiklikte bu dosyayı + Swagger'ı aynı PR'da güncelle.

## 0. Ortak Kurallar

- Base URL (emulator): `http://10.0.2.2:5000/api`
- Swagger (local): `http://localhost:5000/swagger`
- Response zarfı (tüm 200 cevaplar):

```json
{
  "success": true,
  "data": {},
  "message": null
}
```

- Hata: `400` validation, `401` unauthorized, `404` yok, `500` sunucu.
- Tarih: `YYYY/MM/DD` (kesin kural: slash '/' kullanılır, tire '-' kullanılmaz), zaman: ISO8601 UTC.
- Burç `sign`: küçük İngilizce: `aries, taurus, gemini, cancer, leo, virgo, libra, scorpio, sagittarius, capricorn, aquarius, pisces`.
- C# PascalCase -> JSON camelCase (`JsonNamingPolicy.CamelCase`), Dart aynı ismi kullanır.
- Versiyon: `/api/v1/...` yok, MVP `/api/...`. Breaking change v2'de prefix'lenir.

## 1. Auth

### POST /api/auth/register

> **NOT (Frontend Güncellemesi):** Mobil tarafta doğum saati (`birthTime`) ve doğum yeri (`birthPlace`) alanları kaldırılmış, yerine kullanıcı cinsiyetini belirten `gender` alanı (`female`, `male`, `other`) eklenmiştir.

C# DTO:

```csharp
// Dosya: Dtos/Auth/RegisterRequest.cs
// Amaç: Yeni kullanıcı kaydı, doğum tarihi ve cinsiyet profili oluşturmak için şart.
public record RegisterRequest(
    string Name,        // min 2
    string Email,       // unique
    string Password,    // min 6, BCrypt ile hashlenir
    string BirthDate,   // YYYY/MM/DD
    string Gender       // "female", "male", "other"
);
```

Request JSON:

```json
{
  "name": "Merve",
  "email": "merve@mail.com",
  "password": "123456",
  "birthDate": "2000/05/12",
  "gender": "female"
}
```

Response 200 `data`:

```json
{
  "success": true,
  "data": {
    "userId": "guid",
    "token": "jwt...",
    "sign": "taurus"
  },
  "message": null
}
```

### POST /api/auth/login

```json
{ "email": "merve@mail.com", "password": "123456" }
```
Response aynı zarf. Yanlış şifrede 401 + `{"success":false,"message":"Email veya şifre hatalı"}`.

Flutter notu: `token` -> `flutter_secure_storage` key `jwt`. Her istekte `Authorization: Bearer <token>`.

### POST /api/auth/verify-email

> **Amaç:** Kayıt sonrası e-postaya gönderilen 6 haneli doğrulama kodunu (OTP) doğrular ve oturum açma token'ını döner.

C# DTO:

```csharp
// Dosya: Dtos/Auth/VerifyEmailRequest.cs
// Amaç: E-posta doğrulama kodu kontrolü.
public record VerifyEmailRequest(
    string Email,
    string Code // 6 haneli kod (örn: "849201")
);
```

Request JSON:

```json
{
  "email": "merve@mail.com",
  "code": "849201"
}
```

Response 200 `data`:

```json
{
  "success": true,
  "data": {
    "userId": "guid",
    "token": "jwt...",
    "sign": "taurus"
  },
  "message": "E-posta başarıyla doğrulandı."
}
```

Hatalar:
- `400 Bad Request`: `{"success": false, "data": null, "message": "Geçersiz veya süresi dolmuş doğrulama kodu."}`

### POST /api/auth/resend-code

> **Amaç:** Süresi dolan veya ulaşmayan doğrulama kodunu yeniden e-postaya gönderir (60s cooldown).

C# DTO:

```csharp
// Dosya: Dtos/Auth/ResendCodeRequest.cs
public record ResendCodeRequest(
    string Email
);
```

Request JSON:

```json
{
  "email": "merve@mail.com"
}
```

Response 200 `data`:

```json
{
  "success": true,
  "data": null,
  "message": "Doğrulama kodu tekrar gönderildi."
}
```

Hatalar:
- `429 Too Many Requests`: `{"success": false, "data": null, "message": "Lütfen yeni kod istemeden önce 60 saniye bekleyin."}`

## 2. Günlük Burç

### GET /api/horoscope/daily?sign=taurus

Auth: gerekli (401 yoksa).

C# DTO:

```csharp
// Dtos/Horoscope/DailyHoroscopeDto.cs
// NEDEN: `score` 0-100, UI yıldız + progress bar için. `luckyColor` hex, Flutter Color() ile parse eder.
public record DailyHoroscopeDto(
    string Sign,
    string Date,        // YYYY/MM/DD
    string Title,
    string Comment,     // 2-3 cümle, şablon bazlı (AI yok)
    int Score,          // 0-100
    string LuckyColor,  // "#E8B4B8"
    string LuckyNumber
);
```

Response:

```json
{
  "success": true,
  "data": {
    "sign": "taurus",
    "date": "2026/10/07",
    "title": "Sakin ve üretken gün",
    "comment": "Bugün Venüs seni destekliyor...",
    "score": 82,
    "luckyColor": "#E8B4B8",
    "luckyNumber": "7"
  },
  "message": null
}
```

Dart model: `lib/features/horoscope/data/horoscope_model.dart` `fromJson` aynı alanlar.

## 3. Enerji Dengesi (Yin-Yang)

### GET /api/energy/today?userId={guid}

C# DTO:

```csharp
// Dtos/Energy/EnergyDto.cs
// NEDEN: Backend 0-10 gönderirse Flutter x10 yapar. Sözleşme: 0-100 gönder, dönüşüm yok.
public record EnergyDto(
    string Date, // YYYY/MM/DD
    int Yin,   // 0-100
    int Yang,  // 0-100, toplam 100 olmak zorunda değil
    string Tip, // "yin_agirlikli" | "dengeli" | "yang_agirlikli"
    string Oneri // tek cümle yoga/ritüel önerisi
);
```

Response:

```json
{
  "success": true,
  "data": {
    "date": "2026/10/07",
    "yin": 65,
    "yang": 35,
    "tip": "yin_agirlikli",
    "oneri": "Sabah 10 dk güneş selamlaması yap."
  },
  "message": null
}
```

## 4. I Ching

### POST /api/iching/cast

Request:

```json
{ "userId": "guid", "question": "Bugün önemli kararı vermeli miyim?" }
```

C# DTO:

```csharp
public record IchingResultDto(int Number, string Name, string Summary, string Advice);
```

Response:

```json
{
  "success": true,
  "data": {
    "number": 8,
    "name": "Bi - Birlik",
    "summary": "Uyum arayışı...",
    "advice": "Acele etme, birleş."
  },
  "message": null
}
```

NEDEN: `number` 1-64 arası hexagram no. Flutter lokalde isim listesi tutmaz, backend'den geleni gösterir.

## 5. Yoga Listesi

### GET /api/yoga/list?mood=yorgun

`mood`: `yorgun | stresli | mutlu | dengesiz | enerjik`

Response:

```json
{
  "success": true,
  "data": [
    {
      "id": "y1",
      "title": "10 dk Yin Yoga",
      "durationMin": 10,
      "level": "baslangic",
      "videoUrl": "https://...",
      "mood": "yorgun"
    }
  ],
  "message": null
}
```

Flutter: `videoUrl` boşsa kartta `play` gösterme. Offline için Hive cache.

## 6. Backend Beklenen Dosya Yapısı (Arkadaşın için)

```text
backend/
  src/Luvinya.Api/
    Program.cs            // port 5000, Swagger, JWT, CORS, CamelCase JSON
    Controllers/AuthController.cs
    Controllers/HoroscopeController.cs
    Controllers/EnergyController.cs
    Controllers/IchingController.cs
    Controllers/YogaController.cs
    Dtos/...              // bu dosyadaki record'lar birebir
    Data/
      AppDbContext.cs  // YOK - JSON dosya DB kullanılıyor
      users.json       // kullanıcılar (id, name, email, hash, birth*)
      horoscopes.json  // 12 burç x yorum şablonları
      iching.json      // 64 hexagram
      yoga.json        // video listesi
    Services/JsonDb.cs // dosya oku/yaz, lock'lu, atomic write (temp + move)
  README.md               // tek komut: dotnet run --project src/Luvinya.Api
```

Seed: en az 12 burç x 7 günlük yorum + 5 yoga videosu `HasData` ile.

---
v1 kilit: 2026-10-07. Sonraki değişimde versiyon artır + AGENTS.md 4. maddeye uy.
