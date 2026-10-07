# ADR 0003: JWT Güvenli Depolama ve Dio Tekil İstemci Mimarisi

## Durum
Kabul Edildi (Accepted)

## Tarih
2026-10-07

## Karar Özeti ve Arka Plan
Luvinya uygulamasında kullanıcı oturumu JWT (JSON Web Token) tabanlıdır. Mobil cihazlar decompile edilebilir ve `SharedPreferences` düz metin olarak rootlu cihazlarda okunabilir.

Bu güvenlik zafiyetini önlemek amacıyla:
1. **Token Depolama:** Token kesinlikle `SharedPreferences` veya düz metin dosyalarında tutulamaz. Android tarafında KeyStore ile donanımsal şifreleme sağlayan `flutter_secure_storage` kullanılır (anahtar adı: `jwt`).
2. **Tekil Dio İstemcisi:** Ağ istekleri için tek bir `DioClient` (`lib/core/network/dio_client.dart`) örneği kullanılır.
3. **Otomatik Auth Interceptor:** Her giden HTTP isteğine `Authorization: Bearer <token>` başlığı interceptor katmanında otomatik enjekte edilir.
4. **401 Unauthorized Koruması:** Backend 401 döndüğünde interceptor token'ı temizler ve UI'yı login ekranına yönlendirir. UI'da token kontrolü yaparak gizleme gibi güvensiz yaklaşımlara başvurulmaz.

## Yasaklar ve Kısıtlar
- Konsola veya log dosyalarına asla ham JWT token yazdırılamaz (`log(token)` veya `print(token)` yasaktır).
- Backend hata detayları (örn. 500 stacktrace) kullanıcı arayüzünde gösterilmez; genel hata mesajı gösterilir.
