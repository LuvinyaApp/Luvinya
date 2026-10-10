using System.Text;
using System.Text.Json;
using Domain.DTO;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using RabbitMQ.Client;
using RabbitMQ.Client.Events;
using Service.Interface;

namespace WebAPI.BackgroundServices;

public class SifreSifirlamaKuyrukDinleyicisi : BackgroundService
{
    private readonly IServiceProvider _serviceProvider;
    private readonly IConfiguration _configuration;
    private readonly ILogger<SifreSifirlamaKuyrukDinleyicisi> _logger;
    // DİKKAT: Kuyruk adını özel olarak ayırdık!
    private const string KuyrukAdi = "sifre-sifirlama-kuyrugu";

    public SifreSifirlamaKuyrukDinleyicisi(
        IServiceProvider serviceProvider,
        IConfiguration configuration,
        ILogger<SifreSifirlamaKuyrukDinleyicisi> logger)
    {
        _serviceProvider = serviceProvider;
        _configuration = configuration;
        _logger = logger;
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        var factory = new ConnectionFactory
        {
            HostName = _configuration["RabbitMQ:HostName"] ?? "localhost",
            Port = int.Parse(_configuration["RabbitMQ:Port"] ?? "5672"),
            UserName = _configuration["RabbitMQ:UserName"] ?? "guest",
            Password = _configuration["RabbitMQ:Password"] ?? "guest"
        };

        var connection = await factory.CreateConnectionAsync(stoppingToken);
        var channel = await connection.CreateChannelAsync(cancellationToken: stoppingToken);

        await channel.QueueDeclareAsync(
            queue: KuyrukAdi,
            durable: true,
            exclusive: false,
            autoDelete: false,
            arguments: null,
            cancellationToken: stoppingToken
        );


        await channel.BasicQosAsync(prefetchSize: 0, prefetchCount: 1, global: false, cancellationToken: stoppingToken);

        var consumer = new AsyncEventingBasicConsumer(channel);

        consumer.ReceivedAsync += async (sender, ea) =>
        {
            var body = ea.Body.ToArray();
            var json = Encoding.UTF8.GetString(body);
            var emailPaketi = JsonSerializer.Deserialize<EmailKuyrukMesajiDTO>(json);

            using var scope = _serviceProvider.CreateScope();
            var emailService = scope.ServiceProvider.GetRequiredService<IEPostaGonderebilir>();

            string html = SablonHazirla(emailPaketi.Username, emailPaketi.Kod);

            try
            {
                // Mail başlığı artık "Hoş geldin" değil, "Şifre Sıfırlama" oldu
                await emailService.EpostaGonderAsync(emailPaketi.Email, "Luvinya Güvenlik Kodu 🔐", html);
                _logger.LogInformation("Şifre sıfırlama maili başarıyla iletildi: {Email}", emailPaketi.Email);
                await channel.BasicAckAsync(deliveryTag: ea.DeliveryTag, multiple: false);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Şifre maili iletimi başarısız oldu, kuyruğa geri alınıyor: {Email}", emailPaketi.Email);
                await channel.BasicNackAsync(deliveryTag: ea.DeliveryTag, multiple: false, requeue: true);
            }
        };

        await channel.BasicConsumeAsync(queue: KuyrukAdi, autoAck: false, consumer: consumer, cancellationToken: stoppingToken);

        await Task.Delay(Timeout.Infinite, stoppingToken);
    }

    private static string SablonHazirla(string username, string kod)
    {
        return $@"
<table width=""100%"" border=""0"" cellspacing=""0"" cellpadding=""0"" bgcolor=""#bacbb7"" style=""background-color: #bacbb7; padding: 45px 12px; font-family: 'Georgia', 'Times New Roman', serif;"">
    <tr>
        <td align=""center"">
            <table width=""100%"" border=""0"" cellspacing=""0"" cellpadding=""0"" style=""max-width: 500px; background-color: #ffffff; border-radius: 28px; border: 2px solid #a3b89f; box-shadow: 0 16px 40px rgba(45, 65, 45, 0.12); overflow: hidden; text-align: center;"">
                <tr>
                    <td style=""background-color: #f4f7f2; padding: 18px 20px 14px 20px; border-bottom: 1px dashed #c9d8c5;"">
                        <span style=""font-size: 15px; letter-spacing: 6px; color: #52795d;"">🌿 🌸 ☯️ 🪷 🌿</span>
                    </td>
                </tr>
                <tr>
                    <td style=""padding: 30px 30px 10px 30px;"">
                        <div style=""display: inline-block; background: #fff0f0; border: 1px solid #ffcccc; border-radius: 16px; padding: 10px 14px; margin-bottom: 12px;"">
                            <span style=""font-size: 34px; line-height: 1;"">🔐</span>
                        </div>
                        <div style=""font-size: 13px; letter-spacing: 7px; color: #405d45; font-weight: 700; text-transform: uppercase; margin-bottom: 16px;"">
                            L U V I N Y A
                        </div>
                        <h1 style=""color: #1e2d20; font-size: 24px; font-weight: normal; margin: 0 0 14px 0; font-style: italic;"">
                            🪷 Güvenlik Doğrulaması 🪷
                        </h1>
                        <div style=""color: #8da38f; font-size: 13px; letter-spacing: 4px; margin-bottom: 20px;"">
                            ── ❀ ☯ ❀ ──
                        </div>
                        <p style=""color: #3e4f40; font-size: 15px; line-height: 1.85; margin: 0 0 24px 0; font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;"">
                            Sevgili <b>{username}</b>,<br>
                            Şifreni sıfırlamak için bir talepte bulunduğunu görüyoruz. Hesabına tekrar güvenle erişebilmen için gereken kod aşağıdadır: 🍃
                        </p>
                        <table align=""center"" border=""0"" cellspacing=""0"" cellpadding=""0"" style=""margin: 15px auto 20px auto;"">
                            <tr>
                                <td style=""background-color: #ebf3e9; border: 2px dashed #7a9e77; border-radius: 18px; padding: 18px 40px;"">
                                    <span style=""font-size: 36px; font-weight: 700; color: #1e2d20; letter-spacing: 12px; font-family: 'SF Mono', Consolas, Monaco, monospace;"">{kod}</span>
                                </td>
                            </tr>
                        </table>
                        <p style=""color: #5c745e; font-size: 13px; margin: 0 0 25px 0; font-style: italic;"">
                            🍃 Güvenliğin için bu kod <b>10 dakika</b> sonra geçersiz olacaktır.
                        </p>
                    </td>
                </tr>
                <tr>
                    <td style=""background-color: #f1f6ef; border-top: 1px solid #d4e2d0; padding: 24px 28px; font-size: 12px; color: #5f7461; line-height: 1.7; font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;"">
                        <div style=""font-size: 16px; margin-bottom: 6px;"">🎋 🌸 🍵 🌸 🎋</div>
                        <b>Eğer bu işlemi sen yapmadıysan panik yapma, şifren hala güvende.</b> ✨<br>
                        Sadece bu mesajı görmezden gel ve iç huzurunu bozma.<br><br>
                        © 2026 <b>Luvinya</b> • Zihin, Beden ve Ruh Dengesi ☯️
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>";
    }
}