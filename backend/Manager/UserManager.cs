using System;
using System.Collections.Generic;
using System.Text;
using Service.Interface;
using Domain.DTO;
using Domain.User;
using Manager.Mappers;
using Manager.Interface;
using Service.Security;

namespace Manager
{
    public sealed class UserManager(IKaydedebilir kaydetmeServisi, ITumVerileriGetirebilir tumVerileriGetirmeServisi, IMapper<UserRegisterDTO, User> ıMapper)
    {
        public IKaydedebilir KaydetmeServisi = kaydetmeServisi;
        public ITumVerileriGetirebilir TumVerileriGetirebilir = tumVerileriGetirmeServisi;
        public IMapper<UserRegisterDTO, User> Imapper = ıMapper;

       
        public async Task<User> Kaydet(UserRegisterDTO userRegisterDTO, string refreshToken, DateTime expiryTime)
        {
            var yeniKullanici = Imapper.Cevir(userRegisterDTO);

        
            SecurityHelper.CreatePasswordHash(userRegisterDTO.Password, out byte[] Hash, out byte[] Salt);
            yeniKullanici.PasswordHash = Hash;
            yeniKullanici.PasswordSalt = Salt;

           
            yeniKullanici.RefreshToken = refreshToken;
            yeniKullanici.RefreshTokenExpiryTime = expiryTime;

            var mevcutKullanicilar = await TumVerileriGetirebilir.ButunVerileriGetir<User>();
            mevcutKullanicilar.Add(yeniKullanici);

            await KaydetmeServisi.Kaydet(mevcutKullanicilar);

            
            return yeniKullanici;
        }

   
        public async Task<User?> GirisYap(UserLoginDTO userLoginDTO, string yeniRefreshToken, DateTime yeniExpiryTime)
        {
            var mevcutKullanicilar = await TumVerileriGetirebilir.ButunVerileriGetir<User>();

            
            var user = mevcutKullanicilar.FirstOrDefault(u => u.Username == userLoginDTO.Username);
            if (user == null) return null; 

           
            if (user.PasswordHash == null || user.PasswordSalt == null)
            {
                return null;
            }

            
            bool sifreDogruMu = SecurityHelper.VerifyPasswordHash(userLoginDTO.Password, user.PasswordHash, user.PasswordSalt);
            if (!sifreDogruMu) return null;

           
            user.RefreshToken = yeniRefreshToken;
            user.RefreshTokenExpiryTime = yeniExpiryTime;

           
            await KaydetmeServisi.Kaydet(mevcutKullanicilar);

            return user; 
        }

       
        public async Task<(bool Musait, string HataMesaji)> KullaniciMusaitMi(string username, string email)
        {
           
            var mevcutKullanicilar = await TumVerileriGetirebilir.ButunVerileriGetir<User>();

      
            if (mevcutKullanicilar.Any(u => u.Email == email))
            {
                return (false, "Bu e-posta adresi zaten sistemde kayıtlı!");
            }

        
            if (mevcutKullanicilar.Any(u => u.Username == username))
            {
                return (false, "Bu kullanıcı adı daha önce alınmış, lütfen başka bir tane deneyin!");
            }

        
            return (true, string.Empty);
        }
    }
}