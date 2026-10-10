// Dosya: WebAPI/RateLimiting/RateLimitOptions.cs
// Amaç: Rate limit değerlerini appsettings.json'dan okunabilir hale getirir.
// Backend bağı: Yok (sunucu tarafı yapılandırma).
// Sahip: AI Agent (Sadece bu entegrasyon). Sorular için: Backend Dev.

using System.ComponentModel.DataAnnotations;

namespace WebAPI.RateLimiting;

/// <summary>
/// appsettings.json içindeki "RateLimiting" bölümüne bağlanır.
///
/// NEDEN options sınıfı: Limit sayıları kod içine gömülürse üretimde
/// değiştirmek için yeniden derleme ve deploy gerekir. Options pattern ile
/// değerler dışarıdan gelir; ValidateDataAnnotations + ValidateOnStart ile
/// hatalı yapılandırma uygulama ayağa kalkmadan önce raporlanır.
///
/// SOLID (Interface Segregation): Bu sınıf yalnızca yapılandırmayı taşır,
/// hiçbir davranış (rate limiting) içermez. Davranış Program.cs'teki
/// AddRateLimiter kaydında ve DI tarafındadır.
/// </summary>
public sealed class RateLimitOptions
{
    /// <summary>appsettings.json içindeki bölüm adı.</summary>
    public const string SectionName = "RateLimiting";

    /// <summary>Giriş ucu için kova tanımı.</summary>
    [Required]
    public RateLimitPolicyOptions Login { get; set; } = new() { PermitLimit = 10, WindowMinutes = 1 };

    /// <summary>Kayıt ucu için kova tanımı.</summary>
    [Required]
    public RateLimitPolicyOptions Register { get; set; } = new() { PermitLimit = 5, WindowMinutes = 10 };
}

/// <summary>
/// Tek bir politikanın kova (bucket) tanımı.
///
/// NEDEN tek sınıf iki kez kullanılıyor: Login ve Register kovaları aynı
/// şekilde davranır (IP başına sabit pencere). Her biri için ayrı sınıf
/// açmak tekrar olurdu; ayrım değerlerdedir, tipte değil.
/// </summary>
public sealed class RateLimitPolicyOptions
{
    /// <summary>Pencere içinde izin verilen istek sayısı.</summary>
    [Range(1, 10_000)]
    public int PermitLimit { get; set; }

    /// <summary>Kayan pencerenin uzunluğu (dakika).</summary>
    [Range(1, 1_440)]
    public int WindowMinutes { get; set; }
}
