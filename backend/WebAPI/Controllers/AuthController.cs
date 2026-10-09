using Microsoft.AspNetCore.Mvc;
using Domain.DTO;
using Service.Security;
using Manager;
using Service;
using Service.Interface;
using System;
using System.Threading.Tasks;

namespace WebAPI.Controllers
{
    [ApiController]
    [Route("Auth")]
    public class AuthController(UserManager userManager,PendingUserManager pendingManager,TokenService tokenService,IEPostaGonderebilir emailService) : ControllerBase
    {
        private readonly UserManager _manager = userManager;
        private readonly PendingUserManager _pendingManager = pendingManager;
        private readonly TokenService _tokenService = tokenService;
        private readonly IEPostaGonderebilir _emailService = emailService;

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


            string mailIcerigi = $@"
<table width=""100%"" border=""0"" cellspacing=""0"" cellpadding=""0"" bgcolor=""#bacbb7"" style=""background-color: #bacbb7; padding: 45px 12px; font-family: 'Georgia', 'Times New Roman', serif;"">
    <tr>
        <td align=""center"">
            <!-- Ana Zen Kartı -->
            <table width=""100%"" border=""0"" cellspacing=""0"" cellpadding=""0"" style=""max-width: 500px; background-color: #ffffff; border-radius: 28px; border: 2px solid #a3b89f; box-shadow: 0 16px 40px rgba(45, 65, 45, 0.12); overflow: hidden; text-align: center;"">
                
                <!-- Üst Çiçekli Zen Çelengi -->
                <tr>
                    <td style=""background-color: #f4f7f2; padding: 18px 20px 14px 20px; border-bottom: 1px dashed #c9d8c5;"">
                        <span style=""font-size: 15px; letter-spacing: 6px; color: #52795d;"">🌿 🌸 ☯️ 🪷 🌿</span>
                    </td>
                </tr>

                <!-- Logo ve Başlık -->
                <tr>
                    <td style=""padding: 30px 30px 10px 30px;"">
                        <!-- Luvinya Mor Yin-Yang Logosu -->
                        <div style=""display: inline-block; background: #faf5ff; border: 1px solid #e9d5ff; border-radius: 16px; padding: 10px 14px; margin-bottom: 12px;"">
                            <span style=""font-size: 34px; line-height: 1;"">☯️</span>
                        </div>
                        
                        <div style=""font-size: 13px; letter-spacing: 7px; color: #405d45; font-weight: 700; text-transform: uppercase; margin-bottom: 16px;"">
                            L U V I N Y A
                        </div>
                        
                        <h1 style=""color: #1e2d20; font-size: 24px; font-weight: normal; margin: 0 0 14px 0; font-style: italic;"">
                            🪷 Denge ve İç Huzura Hoş Geldin 🪷
                        </h1>

                        <!-- Zarif Çiçekli Ayraç -->
                        <div style=""color: #8da38f; font-size: 13px; letter-spacing: 4px; margin-bottom: 20px;"">
                            ── ❀ ☯ ❀ ──
                        </div>
                        
                        <p style=""color: #3e4f40; font-size: 15px; line-height: 1.85; margin: 0 0 24px 0; font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;"">
                            Sevgili <b>{userRegisterDTO.Username}</b>,<br>
                            Zihnini sakinleştireceğin, enerjini dengeleyeceğin ve kadim bilgelikle buluşacağın bu içsel yolculuğa adım atmana yalnızca bir nefes kaldı. 🍃
                        </p>

                        <!-- Kod Kutusu (Bambu & Doğal Taş Dokulu) -->
                        <table align=""center"" border=""0"" cellspacing=""0"" cellpadding=""0"" style=""margin: 15px auto 20px auto;"">
                            <tr>
                                <td style=""background-color: #ebf3e9; border: 2px dashed #7a9e77; border-radius: 18px; padding: 18px 40px;"">
                                    <span style=""font-size: 36px; font-weight: 700; color: #1e2d20; letter-spacing: 12px; font-family: 'SF Mono', Consolas, Monaco, monospace;"">{kod}</span>
                                </td>
                            </tr>
                        </table>

                        <p style=""color: #5c745e; font-size: 13px; margin: 0 0 25px 0; font-style: italic;"">
                            🍃 Bu kapı <b>15 dakika</b> boyunca açık kalacaktır.
                        </p>
                    </td>
                </tr>

                <!-- Alt Kısım / Bahçe Kapanışı -->
                <tr>
                    <td style=""background-color: #f1f6ef; border-top: 1px solid #d4e2d0; padding: 24px 28px; font-size: 12px; color: #5f7461; line-height: 1.7; font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;"">
                        <div style=""font-size: 16px; margin-bottom: 6px;"">🎋 🌸 🍵 🌸 🎋</div>
                        <b>Nefesine odaklan, akışta kal.</b> ✨<br>
                        Bu niyeti sen başlatmadıysan bu mesajı huzurla göz ardı edebilirsin.<br><br>
                        © 2026 <b>Luvinya</b> • Zihin, Beden ve Ruh Dengesi ☯️
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>";

            try
            {
                await _emailService.EpostaGonderAsync(
                    userRegisterDTO.Email,
                    "Luvinya Hesap Doğrulama Kodu 🔐",
                    mailIcerigi
                );
            }
            catch (Exception ex)
            {
                Console.WriteLine($"[SMTP HATA]: Mail iletilemedi: {ex.Message}");
            }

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
    }
}