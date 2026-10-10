// Dosya: WebAPI/RateLimiting/RateLimiterRegistrationExtensions.cs
// Amaç: AddRateLimiter kaydını Program.cs'ten ayırmak (SRP).
// Backend bağı: Yok (sunucu tarafı altyapı kaydı).
// Sahip: AI Agent (Sadece bu entegrasyon). Sorular için: Backend Dev.

using System.Threading.RateLimiting;
using Microsoft.AspNetCore.HttpOverrides;
using Microsoft.AspNetCore.RateLimiting;

namespace WebAPI.RateLimiting;

/// <summary>
/// Rate limiting kaydını tek bir yerden toplayan uzantı metotları.
///
/// NEDEN extension: Program.cs zaten controller, JWT, Redis, RabbitMQ ve
/// mapper kayıtlarıyla dolu. Rate limiting ayrıntılarını buraya taşımak
/// Single Responsibility Principle'ı korur ve Program.cs okunabilir kalır.
///
/// SOLID (Dependency Inversion): Bu sınıf ASP.NET Core'un somut
/// RateLimiterOptions tipine bağlıdır ama uygulamanın geri kalanı bu tipi
/// bilmez; controller'lar yalnızca politika ADI tanır.
/// </summary>
public static class RateLimiterRegistrationExtensions
{
    /// <summary>
    /// Politikaları kaydeder. Global limit tanımlanmaz; limit yalnızca
    /// [EnableRateLimiting] attribute'u taşıyan endpoint'lere uygulanır.
    /// </summary>
    /// <param name="services">DI servis koleksiyonu.</param>
    /// <param name="configuration">RateLimiting bölümünü okuyacak yapılandırma.</param>
    public static IServiceCollection AddLuvinyaRateLimiting(
        this IServiceCollection services,
        IConfiguration configuration)
    {
        // NEDEN services.Configure: ForwardedHeadersOptions, options altyapisinin
        // zaten kayitli oldugu tip oldugu icin dogrudan Configure ile baglanir.
        // Boylece hem DI tarafi hem de middleware ayni ayarlari gorur.
        // NEDEN KnownIPNetworks (proxy arayuzu): Tailscale Funnel gercek IP'yi
        // X-Forwarded-For ile tasir, ancak istek uygulamaya Docker'in published
        // port yonlendiricisi (docker-proxy) uzerinden ulasir. .NET 8 ve sonrasi
        // bilinmeyen bir proxy'den gelen XFF header'ini guvenilmez sayar ve
        // YOK SAYAR; KnownIPNetworks/KnownProxies bos birakilirsa bu olur ve
        // butun kullanicilar tek IP kovasina duser (olculdu 2026-10-10: 12 farkli
        // sahte XFF degeri tek kovada birlestirildi).
        //
        // Burada guvenilir proxyyi AÇIKÇA tanimlayarak XFF islemini etkinlestiriyoruz.
        // degerler appsettings.json > RateLimiting > TrustedProxies'ten okunur ve
        // ortam degiskeniyle (RateLimiting__TrustedProxies__0) degistirilebilir.
        services.Configure<ForwardedHeadersOptions>(options =>
        {
            options.ForwardedHeaders =
                ForwardedHeaders.XForwardedFor | ForwardedHeaders.XForwardedProto;

            foreach (var proxy in ReadTrustedProxies(configuration))
            {
                if (System.Net.IPNetwork.TryParse(proxy, out var network))
                {
                    options.KnownIPNetworks.Add(network);
                }
                else if (System.Net.IPAddress.TryParse(proxy, out var address))
                {
                    options.KnownProxies.Add(address);
                }
                else
                {
                    // Hatali bir deger sessizce yoksayilmamali; konfigurasyon
                    // hatasi uretimde fark edilmelidir.
                    throw new InvalidOperationException(
                        $"RateLimiting:TrustedProxies icindeki '{proxy}' gecerli bir " +
                        "IP adresi veya CIDR degil (orn. 172.20.0.2 veya 172.20.0.0/16).");
                }
            }
        });

        services.AddRateLimiter(options =>
        {
            // 429 döndüğünde gövde boş kalır; mobil istemci Retry-After
            // başlığına bakarak kendi zamanlamasını yönetir.
            options.RejectionStatusCode = StatusCodes.Status429TooManyRequests;

            options.AddPolicy(RateLimitPolicies.Login, httpContext =>
                CreateBucket(httpContext, configuration, RateLimitPolicyNames.Login));

            options.AddPolicy(RateLimitPolicies.Register, httpContext =>
                CreateBucket(httpContext, configuration, RateLimitPolicyNames.Register));
        });

        return services;
    }

    /// <summary>
    /// IP başına sabit pencere kovası üretir.
    /// </summary>
    /// <remarks>
    /// partitionKey = gerçek istemci IP'si. ForwardedHeaders middleware'i bu
    /// değeri Connection.RemoteIpAddress'e yazdığı için uygulama proxy arkasında
    /// olsa bile kova doğru kişiye uygulanır. Anahtar IP bilinemiyorsa tüm
    /// bilinmeyenler tek kovada toplanır; bu bilinçli bir tercihtir (bilinmeyen
    /// kovayı korumak, kovayı bilinmeyenler arasında bölmekten güvenlidir).
    /// </remarks>
    /// <summary>
    /// X-Forwarded-For islemini guvenilir kilan proxy adreslerini okur.
    /// </summary>
    /// <remarks>
    /// Varsayilan deger Docker'in published port yonlendiricisini kapsar
    /// (172.20.0.0/16). Bu deger VPS'e ozgudur; farkli bir ortamda
    /// RateLimiting__TrustedProxies__0 ortam degiskeniyle verilmelidir.
    /// </remarks>
    private static IReadOnlyList<string> ReadTrustedProxies(IConfiguration configuration)
    {
        var configured = configuration
            .GetSection(RateLimitOptions.SectionName)
            .GetSection("TrustedProxies")
            .Get<string[]>();

        return configured is { Length: > 0 } ? configured : DefaultTrustedProxies;
    }

    /// <summary>Yapılandırmada yoksa kullanılacak güvenilir proxy aralığı.</summary>
    private static readonly string[] DefaultTrustedProxies = { "172.20.0.0/16" };

    private static RateLimitPartition<string> CreateBucket(
        HttpContext httpContext,
        IConfiguration configuration,
        string policyName)
    {
        var settings = configuration
            .GetSection(RateLimitOptions.SectionName)
            .GetSection(policyName);

        int permitLimit = settings.GetValue(nameof(RateLimitPolicyOptions.PermitLimit), DefaultPermitLimit);
        int windowMinutes = settings.GetValue(nameof(RateLimitPolicyOptions.WindowMinutes), DefaultWindowMinutes);

        var partitionKey = httpContext.Connection.RemoteIpAddress?.ToString() ?? UnknownClientKey;

        return RateLimitPartition.GetFixedWindowLimiter(
            partitionKey: partitionKey,
            factory: _ => new FixedWindowRateLimiterOptions
            {
                PermitLimit = permitLimit,
                Window = TimeSpan.FromMinutes(windowMinutes),
                QueueLimit = 0,
                AutoReplenishment = true
            });
    }

    /// <summary>Yapılandırmada değer yoksa kullanılacak izin sayısı.</summary>
    private const int DefaultPermitLimit = 10;

    /// <summary>Yapılandırmada değer yoksa kullanılacak pencere uzunluğu (dk).</summary>
    private const int DefaultWindowMinutes = 1;

    /// <summary>İstemci IP'si çözülemediğinde kullanılacak kova anahtarı.</summary>
    private const string UnknownClientKey = "unknown";
}
