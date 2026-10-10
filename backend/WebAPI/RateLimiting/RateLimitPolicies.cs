// Dosya: WebAPI/RateLimiting/RateLimitPolicies.cs
// Amaç: Rate limiting politika adlarının tek kaynağı.
// Backend bağı: Yok (saf sunucu tarafı politika adları).
// Sahip: AI Agent (Sadece bu entegrasyon). Sorular için: Backend Dev.

namespace WebAPI.RateLimiting;

/// <summary>
/// Politika adları: hem [EnableRateLimiting] attribute'u hem de yapılandırma
/// bölümü (appsettings.json) bu sabitleri tüketir.
///
/// NEDEN: Attribute'a gömülü string literal yerine sabit kullanılır. Böylece
/// AddRateLimiter kaydı ile controller'daki attribute arasındaki isim eşleşmesi
/// tek yerden yönetilir; yazım hatası runtime'a sızmaz.
///
/// SOLID: Yeni politika eklemek için buraya tek bir sabit eklemek yeterlidir;
/// mevcut hiçbir kodu değiştirmek gerekmez (Open/Closed).
/// </summary>
public static class RateLimitPolicies
{
    /// <summary>Kaba kuvvet parola denemesine karşı giriş politikası.</summary>
    public const string Login = "AuthPolicy.Login";

    /// <summary>Toplu hesap açma (register spam) politikası.</summary>
    public const string Register = "AuthPolicy.Register";
}

/// <summary>
/// appsettings.json "RateLimiting" bölümündeki alt bölüm adları.
///
/// NEDEN ayrı sınıf: Politika ADI (attribute tarafı) ile yapılandırma bölümü
/// ADI (appsettings tarafı) kavramsal olarak farklıdır ve birbirine karışmamalıdır.
/// Biri yanlış yazılırsa diğeri değişmeden derleme/çalışma zamanında yakalanır.
/// </summary>
public static class RateLimitPolicyNames
{
    /// <summary>appsettings.json içindeki "RateLimiting:Login" bölümü.</summary>
    public const string Login = nameof(RateLimitPolicies.Login);

    /// <summary>appsettings.json içindeki "RateLimiting:Register" bölümü.</summary>
    public const string Register = nameof(RateLimitPolicies.Register);
}
