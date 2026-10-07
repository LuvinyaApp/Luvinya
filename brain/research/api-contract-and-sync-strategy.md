# API Sözleşmesi, Senkronizasyon ve Çevrimdışı Önbellek Stratejisi

## 1. Tek Doğruluk Kaynağı: `docs/api-contract.md`
Luvinya projesinde kod dokümanı değil, `docs/api-contract.md` kodu yönetir.
- Backend tarafı bir endpoint veya alan değiştirdiğinde, önce veya aynı PR'da sözleşmeyi güncellemelidir.
- Frontend (AI Agent), yalnızca bu sözleşmede tanımlanmış alanları tüketir; sözleşmede olmayan alanları talep etmez veya uydurmaz.

---

## 2. DTO Eşleşme Matrisi (C# ASP.NET Core 8 <-> Dart Flutter)

| Endpoint | C# DTO | Dart DTO | Temel Alanlar |
| :--- | :--- | :--- | :--- |
| `POST /api/auth/register` | `RegisterRequest` | `RegisterRequestDto` | `name`, `email`, `password`, `birthDate`, `birthTime`, `birthPlace` |
| `POST /api/auth/login` | `LoginRequest` | `LoginRequestDto` | `email`, `password` |
| `Auth Cevap` | `AuthResponse` | `AuthResponseDto` | `userId`, `token`, `sign` |
| `GET /api/horoscope/daily`| `DailyHoroscopeDto`| `DailyHoroscopeDto` | `sign`, `date`, `title`, `comment`, `score`, `luckyColor` |
| `GET /api/energy/today` | `EnergyTodayDto` | `EnergyTodayDto` | `userId`, `date`, `yin`, `yang`, `suggestion` |
| `POST /api/iching/cast` | `IChingResultDto` | `IChingResultDto` | `hexagramNumber`, `hexagramName`, `lines`, `judgement` |
| `GET /api/yoga/list` | `List<YogaSessionDto>`| `List<YogaSessionDto>`| `id`, `title`, `mood`, `durationMinutes`, `poses`, `imageUrl` |

---

## 3. Yanıt Zarfı ve Hata Yönetimi Standardı
Tüm başarılı yanıtlar `ApiResponse<T>` zarfında paketlenir:
```json
{
  "success": true,
  "data": { ... },
  "message": null
}
```

- **400 Validation Error:** Alan doğrulama hatası (ör. geçersiz doğum tarihi). UI form alanında kırmızı uyarı gösterilir.
- **401 Unauthorized:** Token geçersiz veya süresi dolmuş. `AuthInterceptor` devreye girer, token silinir ve login'e yönlendirilir.
- **404 Not Found:** Veri bulunamadı. Boş durum (Empty State) widget'ı basılır.
- **500 Internal Server Error:** Sunucu hatası. Kullanıcıya "Gökyüzü bağlantısı şu an kurulamıyor, lütfen tekrar deneyin" denir; teknik hata konsola basılır.

---

## 4. Çevrimdışı Önbellek (Offline Cache - Hive) Kuralı
- **KATI KURAL:** Flutter koduna gömülü yapay / sahte burç veya enerji yorumu yazmak yasaktır.
- Kullanıcı internetsiz kaldığında:
  1. Daha önce backend'den çekilip Hive'a kaydedilmiş **en son geçerli yanıt** ekranda gösterilir.
  2. Başlığın altında *"Son güncelleme: Dün"* rozeti ve bir "Tekrar Dene" butonu yer alır.
  3. Hive'da hiç veri yoksa zarif bir *"İnternet bağlantınızı kontrol edin"* ekranı sunulur; kesinlikle uydurma veri üretilmez.
