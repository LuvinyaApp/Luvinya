using System;
using System.Collections.Generic;
using System.IdentityModel.Tokens.Jwt;
using System.Linq;
using System.Security.Claims;
using System.Threading.Tasks;
using Domain.DTO;
using Manager;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;
using Service;
using Service.Interface;
using Service.Security;
using WebAPI.RateLimiting;

namespace WebAPI.Controllers;

[ApiController]
[Route("Auth")]
public class AuthController(UserManager userManager, PendingUserManager pendingManager, TokenService tokenService, IKuyrugaGonderebilir kuyrukServisi) : ControllerBase
{
    private readonly UserManager _manager = userManager;
    private readonly PendingUserManager _pendingManager = pendingManager;
    private readonly TokenService _tokenService = tokenService;
    private readonly IKuyrugaGonderebilir _kuyrukServisi = kuyrukServisi;

    // NEDEN limit: Kayit ucu spam ve toplu hesap acmaya acik. Politika
    // IP bazlidir; degerler appsettings.json > RateLimiting > Register'dan okunur.
    [EnableRateLimiting(RateLimitPolicies.Register)]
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

        var kod = await _pendingManager.GeciciKullaniciOlustur(userRegisterDTO);

        await _kuyrukServisi.KuyrugaGonder("email-dogrulama-kuyrugu", new EmailKuyrukMesajiDTO(
            userRegisterDTO.Email,
            userRegisterDTO.Username,
            kod
        ));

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

    
        var claims = new List<Claim>
        {
            new Claim(JwtRegisteredClaimNames.NameId, yeniKullanici.Id.ToString()),
            new Claim(JwtRegisteredClaimNames.UniqueName, yeniKullanici.Username),
            new Claim(JwtRegisteredClaimNames.Email, yeniKullanici.Email)
        };

        var accessToken = _tokenService.CreateToken(claims);

        await _pendingManager.GeciciKullaniciSil(email);

        return Ok(new
        {
            Message = "E-posta başarıyla doğrulandı, hesap aktif edildi!",
            AccessToken = accessToken,
            RefreshToken = refreshToken
        });
    }

    // NEDEN limit: Kaba kuvvet parola denemesinin birincil hedefi. Politika
    // IP bazlidir; degerler appsettings.json > RateLimiting > Login'dan okunur.
    [EnableRateLimiting(RateLimitPolicies.Login)]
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

      
        var claims = new List<Claim>
        {
            new Claim(JwtRegisteredClaimNames.NameId, girisYapanKullanici.Id.ToString()),
            new Claim(JwtRegisteredClaimNames.UniqueName, girisYapanKullanici.Username),
            new Claim(JwtRegisteredClaimNames.Email, girisYapanKullanici.Email)
        };

        var accessToken = _tokenService.CreateToken(claims);

        return Ok(new
        {
            Message = "Giriş işlemi başarıyla tamamlandı!",
            AccessToken = accessToken,
            RefreshToken = yeniRefreshToken
        });
    }

    [HttpPost("ForgotPassword")]
    public async Task<IActionResult> ForgotPassword(ForgotPasswordDTO forgotPasswordDTO)
    {
        var user = await _manager.KullaniciyiEmailIleGetir(forgotPasswordDTO.Email);
        if (user == null)
        {
            return BadRequest("Bu e-posta adresine ait bir hesap bulunamadı.");
        }

        var kod = await _pendingManager.SifreSifirlamaKoduOlustur(user.Email);

        await _kuyrukServisi.KuyrugaGonder("sifre-sifirlama-kuyrugu", new EmailKuyrukMesajiDTO(
            user.Email,
            user.Username,
            kod
        ));

        return Ok(new
        {
            Message = "Şifre sıfırlama kodu e-posta adresinize gönderildi.",
            VerificationCodeDebug = kod 
        });
    }

    [HttpPost("ResetPassword")]
    public async Task<IActionResult> ResetPassword(ResetPasswordDTO resetPasswordDTO)
    {
        var kayitliKod = await _pendingManager.SifreSifirlamaKoduGetir(resetPasswordDTO.Email);

        if (string.IsNullOrEmpty(kayitliKod))
        {
            return BadRequest("Şifre sıfırlama talebi bulunamadı veya süresi dolmuş. Lütfen tekrar talep ediniz.");
        }

        if (kayitliKod != resetPasswordDTO.Code)
        {
            return BadRequest("Girilen doğrulama kodu hatalı!");
        }

        await _manager.SifreGuncelle(resetPasswordDTO.Email, resetPasswordDTO.NewPassword);
        await _pendingManager.SifreSifirlamaKoduSil(resetPasswordDTO.Email);

        return Ok(new
        {
            Message = "Şifreniz başarıyla güncellendi. Yeni şifrenizle giriş yapabilirsiniz."
        });
    }

    [HttpPost("KuyrukStresTesti")]
    public async Task<IActionResult> KuyrukStresTesti([FromQuery] int adet = 1000)
    {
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