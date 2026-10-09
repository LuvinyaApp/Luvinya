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

public class EmailKuyrukDinleyicisi : BackgroundService
{
    private readonly IServiceProvider _serviceProvider;
    private readonly IConfiguration _configuration;
    private readonly ILogger<EmailKuyrukDinleyicisi> _logger;
    private const string KuyrukAdi = "email-dogrulama-kuyrugu";

    public EmailKuyrukDinleyicisi( IServiceProvider serviceProvider,IConfiguration configuration,ILogger<EmailKuyrukDinleyicisi> logger)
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

        // SMTP sunucusunu boğmamak için aynı anda tek mesaj işle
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
                // Gerçek mail göndermeyi yoruma al:
                // await emailService.EpostaGonderAsync(emailPaketi.Email, "Luvinya Doğrulama Kodu 🔐", html);

                // 10 ms sahte bekleme koy:
                await Task.Delay(10);

                _logger.LogInformation("Kuyruktan mail başarıyla iletildi: {Email}", emailPaketi.Email);
                await channel.BasicAckAsync(deliveryTag: ea.DeliveryTag, multiple: false);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Mail iletimi başarısız oldu, kuyruğa geri alınıyor: {Email}", emailPaketi.Email);
                await channel.BasicNackAsync(deliveryTag: ea.DeliveryTag, multiple: false, requeue: true);
            }
        };

        await channel.BasicConsumeAsync(queue: KuyrukAdi, autoAck: false, consumer: consumer, cancellationToken: stoppingToken);

        // Uygulama kapanana kadar kanalı açık tut
        await Task.Delay(Timeout.Infinite, stoppingToken);
    }

    private static string SablonHazirla(string username, string kod)
    {
        return $@"
<table width=""100%"" border=""0"" cellspacing=""0"" cellpadding=""0"" bgcolor=""#bacbb7"" style=""background-color: #bacbb7; padding: 45px 15px; font-family: 'Georgia', 'Times New Roman', serif;"">
    <tr>
        <td align=""center"">
            <table border=""0"" cellspacing=""0"" cellpadding=""0"" style=""max-width: 530px; width: 100%;"">
                <tr>
                    <td width=""36"" height=""36"" style=""border-top: 3px solid #344833; border-left: 3px solid #344833;"">&nbsp;</td>
                    <td>&nbsp;</td>
                    <td width=""36"" height=""36"" style=""border-top: 3px solid #344833; border-right: 3px solid #344833;"">&nbsp;</td>
                </tr>
                <tr>
                    <td>&nbsp;</td>
                    <td style=""padding: 10px 10px;"">
                        <table width=""100%"" border=""0"" cellspacing=""0"" cellpadding=""0"" style=""background-color: #ffffff; border: 1px solid #94aa92; text-align: center; padding: 40px 32px;"">
                            <tr>
                                <td>
                                    <div style=""font-size: 13px; letter-spacing: 9px; color: #344833; font-weight: 700; text-transform: uppercase; margin-bottom: 8px;"">L U V I N Y A</div>
                                    <div style=""width: 48px; height: 1px; background-color: #344833; margin: 0 auto 20px auto;""></div>
                                    <h1 style=""color: #1a261a; font-size: 21px; font-weight: normal; margin: 0 0 16px 0;"">Denge ve İç Huzura Hoş Geldiniz</h1>
                                    <p style=""color: #3f523e; font-size: 14px; line-height: 1.85; margin: 0 0 28px 0; font-family: sans-serif;"">
                                        Sayın <b>{username}</b>,<br>kadim yolculuğunuza adım atmak için doğrulama kodunuz aşağıdadır:
                                    </p>
                                    <table align=""center"" border=""0"" cellspacing=""0"" cellpadding=""0"" style=""margin: 0 auto 26px auto;"">
                                        <tr>
                                            <td style=""background-color: #f4f8f3; border: 1px solid #758e74; padding: 16px 42px;"">
                                                <span style=""font-size: 34px; font-weight: 600; color: #1a261a; letter-spacing: 11px; font-family: monospace;"">{kod}</span>
                                            </td>
                                        </tr>
                                    </table>
                                    <p style=""color: #657e64; font-size: 12px; margin: 0 0 24px 0;"">Bu kod <b>15 dakika</b> geçerlidir.</p>
                                </td>
                            </tr>
                        </table>
                    </td>
                    <td>&nbsp;</td>
                </tr>
                <tr>
                    <td width=""36"" height=""36"" style=""border-bottom: 3px solid #344833; border-left: 3px solid #344833;"">&nbsp;</td>
                    <td>&nbsp;</td>
                    <td width=""36"" height=""36"" style=""border-bottom: 3px solid #344833; border-right: 3px solid #344833;"">&nbsp;</td>
                </tr>
            </table>
        </td>
    </tr>
</table>";
    }
}