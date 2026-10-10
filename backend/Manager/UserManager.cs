using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using Service.Interface;
using Domain.DTO;
using Domain.User;
using Manager.Interface;
using Service.Security;

namespace Manager
{
    public sealed class UserManager(IKaydedebilir kaydetmeServisi, ITumVerileriGetirebilir tumVerileriGetirmeServisi, IMapper<UserRegisterDTO, User> ıMapper)
    {
        public IKaydedebilir KaydetmeServisi = kaydetmeServisi;
        public ITumVerileriGetirebilir TumVerileriGetirebilir = tumVerileriGetirmeServisi;
        public IMapper<UserRegisterDTO, User> Imapper = ıMapper;

        public async Task<User> OnayliKullaniciyiKaydet(PendingUser pendingUser, string refreshToken, DateTime expiryTime)
        {
            var yeniKullanici = new User(pendingUser.Username, pendingUser.Email, pendingUser.Date, pendingUser.Gender)
            {
                PasswordHash = pendingUser.PasswordHash,
                PasswordSalt = pendingUser.PasswordSalt,
                RefreshToken = refreshToken,
                RefreshTokenExpiryTime = expiryTime
            };

            var mevcutKullanicilar = await TumVerileriGetirebilir.ButunVerileriGetir<User>();
            mevcutKullanicilar.Add(yeniKullanici);

            await KaydetmeServisi.Kaydet(mevcutKullanicilar);
            return yeniKullanici;
        }

        public async Task<User?> GirisYap(UserLoginDTO userLoginDTO, string yeniRefreshToken, DateTime yeniExpiryTime)
        {
            var mevcutKullanicilar = await TumVerileriGetirebilir.ButunVerileriGetir<User>();

            // NEDEN: Kullanici tek kutuya ister kullanici adini ister e-postasini yazabilir.
            // O yuzden Username alanindan gelen deger HEM kullanici adinda HEM e-posta
            // sutununda aranir; hangisinde bulduysa giris kabul edilir.
            var deger = userLoginDTO.Username?.Trim();

            var user = mevcutKullanicilar.FirstOrDefault(u =>
                u.Username == deger ||
                u.Email.Equals(deger, StringComparison.OrdinalIgnoreCase));

            if (user == null || user.PasswordHash == null || user.PasswordSalt == null) return null;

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

        public async Task<User?> KullaniciyiEmailIleGetir(string email)
        {
            var mevcutKullanicilar = await TumVerileriGetirebilir.ButunVerileriGetir<User>();
            return mevcutKullanicilar.FirstOrDefault(u => u.Email.Equals(email, StringComparison.OrdinalIgnoreCase));
        }

        public async Task SifreGuncelle(string email, string yeniSifre)
        {
            var mevcutKullanicilar = await TumVerileriGetirebilir.ButunVerileriGetir<User>();
            var user = mevcutKullanicilar.FirstOrDefault(u => u.Email.Equals(email, StringComparison.OrdinalIgnoreCase));

            if (user != null)
            {
                SecurityHelper.CreatePasswordHash(yeniSifre, out byte[] hash, out byte[] salt);
                user.PasswordHash = hash;
                user.PasswordSalt = salt;

            
                user.RefreshToken = string.Empty;
                user.RefreshTokenExpiryTime = DateTime.MinValue;

                await KaydetmeServisi.Kaydet(mevcutKullanicilar);
            }
        }
    }
}