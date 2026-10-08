using Microsoft.AspNetCore.Mvc;
using Domain.DTO;
using Service.Security;
using Manager;

namespace WebAPI.Controllers
{
    [ApiController]
    [Route("Auth")]
    public class AuthController : ControllerBase
    {
       
        private readonly UserManager _manager;

        public AuthController(UserManager userManager)
        {
            _manager = userManager;
        }

        [HttpPost("Register")]
        public async Task<IActionResult> Register(UserRegisterDTO userRegisterDTO)
        {
            var emailKontrol = SecurityHelper.EmailGecerliMi(userRegisterDTO.Email);
            var tarihKontrol = SecurityHelper.TarihGecerliMi(userRegisterDTO.Date);
            var cinsiyetKontrol = SecurityHelper.CinsiyetGecerliMi(userRegisterDTO.Gender);

            if (!emailKontrol.Basarili)
            {
                return BadRequest(emailKontrol.HataMesaji);
            }

            if (!tarihKontrol.Basarili)
            {
                return BadRequest(tarihKontrol.HataMesaji);
            }

            if (!cinsiyetKontrol.Basarili)
            {
                return BadRequest(cinsiyetKontrol.HataMesaji);
            }

            await _manager.Kaydet(userRegisterDTO);

   
            return Ok("Kayıt işlemi başarıyla tamamlandı!");
        }

        [HttpPost("Login")]
        public async Task<IActionResult> Login()
        {
            return Ok();
        }
    }
}