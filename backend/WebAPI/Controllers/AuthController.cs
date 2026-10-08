using Microsoft.AspNetCore.Mvc;
using Domain.DTO;
using Service.Security;
using Manager;
using Service;

namespace WebAPI.Controllers
{
    [ApiController]
    [Route("Auth")]
    public class AuthController : ControllerBase
    {
        private readonly UserManager _manager;
        private readonly TokenService _tokenService;

        public AuthController(UserManager userManager, TokenService tokenService)
        {
            _manager = userManager;
            _tokenService = tokenService;
        }

        [HttpPost("Register")]
        public async Task<IActionResult> Register(UserRegisterDTO userRegisterDTO)
        {
           
            var musaitlik = await _manager.KullaniciMusaitMi(userRegisterDTO.Username, userRegisterDTO.Email);
            if (!musaitlik.Musait)
            {
                return BadRequest(musaitlik.HataMesaji); 
            }

           
            var emailKontrol = SecurityHelper.EmailGecerliMi(userRegisterDTO.Email);
            var tarihKontrol = SecurityHelper.TarihGecerliMi(userRegisterDTO.Date);
            var cinsiyetKontrol = SecurityHelper.CinsiyetGecerliMi(userRegisterDTO.Gender);

            if (!emailKontrol.Basarili) return BadRequest(emailKontrol.HataMesaji);
            if (!tarihKontrol.Basarili) return BadRequest(tarihKontrol.HataMesaji);
            if (!cinsiyetKontrol.Basarili) return BadRequest(cinsiyetKontrol.HataMesaji);

         
            var refreshToken = _tokenService.GenerateRefreshToken();
            var refreshTokenExpiry = DateTime.Now.AddDays(7);

         
            var yeniKullanici = await _manager.Kaydet(userRegisterDTO, refreshToken, refreshTokenExpiry);

         
            var accessToken = _tokenService.CreateToken(yeniKullanici);

           
            return Ok(new
            {
                Message = "Kayıt işlemi başarıyla tamamlandı",
                AccessToken = accessToken,
                RefreshToken = refreshToken
            });
        }

        [HttpPost("Login")]
        public async Task<IActionResult> Login(UserLoginDTO userLoginDTO)
        {
           
            var yeniRefreshToken = _tokenService.GenerateRefreshToken();
            var yeniRefreshTokenExpiry = DateTime.Now.AddDays(7);

          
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