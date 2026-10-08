using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims; 

namespace WebAPI.Controllers
{
    
    [Authorize]
    [ApiController]
    [Route("Profile")]
    public class ProfileController : ControllerBase
    {
        [HttpGet("BilgilerimiGetir")]
        public IActionResult BilgilerimiGetir()
        {
           
            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
            var username = User.FindFirstValue(ClaimTypes.Name);
            var email = User.FindFirstValue(ClaimTypes.Email);

            return Ok(new
            {
                Mesaj = "Güvenlik kapısı geçildi gizli odaya hoş geldin kral",
                GirisYapanAdam = new
                {
                    Id = userId,
                    KullaniciAdi = username,
                    Mail = email
                }
            });
        }
    }
}