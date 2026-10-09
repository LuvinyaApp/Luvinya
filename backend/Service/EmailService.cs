using System.Net;
using System.Net.Mail;
using System.Threading.Tasks;
using Microsoft.Extensions.Configuration;
using Service.Interface;

namespace Service;

public class EmailService(IConfiguration configuration) : IEPostaGonderebilir
{
    public async Task EpostaGonderAsync(string aliciEmail, string konu, string govde)
    {
        var host = configuration["EmailSettings:Host"];
        var port = int.Parse(configuration["EmailSettings:Port"] ?? "587");
        var senderEmail = configuration["EmailSettings:SenderEmail"];
        var password = configuration["EmailSettings:Password"];
        var enableSsl = bool.Parse(configuration["EmailSettings:EnableSsl"] ?? "true");

        using var client = new SmtpClient(host, port)
        {
            EnableSsl = enableSsl,
            UseDefaultCredentials = false, 
            Credentials = new NetworkCredential(senderEmail, password)
        };

        using var mailMessage = new MailMessage
        {
            From = new MailAddress(senderEmail!, "Luvinya"),
            Subject = konu,
            Body = govde,
            IsBodyHtml = true
        };

        mailMessage.To.Add(aliciEmail);

        await client.SendMailAsync(mailMessage);
    }
}