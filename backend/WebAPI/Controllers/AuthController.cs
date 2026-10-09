using System;
using System.Threading.Tasks;
using Domain.DTO;
using Manager;
using Microsoft.AspNetCore.Mvc;
using Service;
using Service.Interface;
using Service.Security;

namespace WebAPI.Controllers;

[ApiController]
[Route("Auth")]
public class AuthController(UserManager userManager,PendingUserManager pendingManager, TokenService tokenService, IKuyrugaGonderebilir kuyrukServisi) : ControllerBase
{
    private readonly UserManager _manager = userManager;
    private readonly PendingUserManager _pendingManager = pendingManager;
    private readonly TokenService _tokenService = tokenService;
    private readonly IKuyrugaGonderebilir _kuyrukServisi = kuyrukServisi;

    [HttpPost("Register")]
    public async Task<IActionResult> Register(UserRegisterDTO userRegisterDTO)
    {
        var musaitlik = await _manager.KullaniciMusaitMi(userRegisterDTO.Username, userRegisterDTO.Email);
        if (!musaitlik.Musait) return BadRequest(musaitlik.HataMesaji);

        var emailKontrol = SecurityHelper.EmailGecerliMi(userRegisterDTO.Email);
        var tarihKontrol = SecurityHelper.TarihGecerliMi(userRegisterDTO.Date);
        var cinsiyetKontrol = SecurityHelper.CinsiyetGecerliMi(userRegisterDTO.Gender);

        if (!emailKontrol.Basarili) return BadRequest(emailKontrol.HataMesaji);
        if (!tarihKontrol.Basarili) return BadRequest(tarihKontrol.HataMesaji);
        if (!cinsiyetKontrol.Basarili) return BadRequest(cinsiyetKontrol.HataMesaji);

        // 1. Kodu üret ve Redis'e yaz (~1 ms)
        var kod = await _pendingManager.GeciciKullaniciOlustur(userRegisterDTO);

        // 2. Mesajı RabbitMQ kuyruğuna bırak (~1 ms)
        await _kuyrukServisi.KuyrugaGonder("email-dogrulama-kuyrugu", new EmailKuyrukMesajiDTO(
            userRegisterDTO.Email,
            userRegisterDTO.Username,
            kod
        ));

        // 3. Kullanıcıya hemen cevap dön
        return Ok(new
        {
            Message = "Kayıt talebiniz alındı. E-posta adresinize gönderilen doğrulama kodunu giriniz.",
            VerificationCodeDebug = kod
        });
    }

    [HttpPost("VerifyEmail")]
    public async Task<IActionResult> VerifyEmail(VerifyEmailDTO verifyEmailDTO)
    {
        if (string.IsNullOrWhiteSpace(verifyEmailDTO.Email) || string.IsNullOrWhiteSpace(verifyEmailDTO.Code))
        {
            return BadRequest("E-posta adresi ve doğrulama kodu boş bırakılamaz!");
        }

        string email = verifyEmailDTO.Email.Trim();
        string code = verifyEmailDTO.Code.Trim();

        var pendingUser = await _pendingManager.BekleyenKullaniciyiGetir(email);

        if (pendingUser == null)
        {
            return BadRequest("Bu e-posta adresine ait bekleyen bir kayıt bulunamadı veya süresi dolmuş.");
        }

        if (pendingUser.CodeExpiryTime < DateTime.UtcNow)
        {
            await _pendingManager.GeciciKullaniciSil(email);
            return BadRequest("Doğrulama kodunun süresi dolmuş. Lütfen tekrar kayıt olun.");
        }

        if (pendingUser.VerificationCode != code)
        {
            return BadRequest("Girilen doğrulama kodu hatalı!");
        }

        var refreshToken = _tokenService.GenerateRefreshToken();
        var refreshTokenExpiry = DateTime.UtcNow.AddDays(7);

        var yeniKullanici = await _manager.OnayliKullaniciyiKaydet(pendingUser, refreshToken, refreshTokenExpiry);
        var accessToken = _tokenService.CreateToken(yeniKullanici);

        await _pendingManager.GeciciKullaniciSil(email);

        return Ok(new
        {
            Message = "E-posta başarıyla doğrulandı, hesap aktif edildi!",
            AccessToken = accessToken,
            RefreshToken = refreshToken
        });
    }

    [HttpPost("Login")]
    public async Task<IActionResult> Login(UserLoginDTO userLoginDTO)
    {
        var yeniRefreshToken = _tokenService.GenerateRefreshToken();
        var yeniRefreshTokenExpiry = DateTime.UtcNow.AddDays(7);

        var girisYapanKullanici = await _manager.GirisYap(userLoginDTO, yeniRefreshToken, yeniRefreshTokenExpiry);

        if (girisYapanKullanici == null)
        {
            return Unauthorized("Kullanıcı adı veya şifre hatalı!");
        }

        var accessToken = _tokenService.CreateToken(girisYapanKullanici);

        return Ok(new
        {
            Message = "Giriş işlemi başarıyla tamamlandı!",
            AccessToken = accessToken,
            RefreshToken = yeniRefreshToken
        });
    }

    [HttpPost("KuyrukStresTesti")]
    public async Task<IActionResult> KuyrukStresTesti([FromQuery] int adet = 1000)
    {
        // Belirtilen adet kadar mesajı tek seferde paralel olarak RabbitMQ'ya basar
        var gorevler = Enumerable.Range(1, adet).Select(i =>
            _kuyrukServisi.KuyrugaGonder("email-dogrulama-kuyrugu", new EmailKuyrukMesajiDTO(
                $"stress_{i}@luvinya.com",
                $"stress_user_{i}",
                "123456"
            ))
        );

        await Task.WhenAll(gorevler);

        return Ok(new
        {
            Mesaj = $"{adet} adet mesaj asenkron olarak RabbitMQ kuyruğuna fırlatıldı!",
            GonderilenAdet = adet
        });
    }
}

