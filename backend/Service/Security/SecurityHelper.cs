using Domain.Enums;
using System;
using System.Linq;
using System.Security.Cryptography;
using System.Text;

namespace Service.Security
{
    public static class SecurityHelper
    {
       
        public static bool OyunKoduGecerliMi(string oyunKodu)
        {
            return oyunKodu == "GAME1" || oyunKodu == "GAME2";
        }

        public static (bool Basarili, string HataMesaji) CinsiyetGecerliMi(Gender gender) 
        {
         
            if (!Enum.IsDefined(typeof(Gender), gender))
            {
                return (false, "Geçersiz cinsiyet seçimi! Lütfen 1 (Erkek), 2 (Kadın) veya 3 (Belirtilmemiş) değerini girin.");
            }
            return (true, string.Empty);
        }

        public static (bool Basarili, string HataMesaji) EmailGecerliMi(string email)
        {
            if (string.IsNullOrEmpty(email))
            {
                return (false, "E-posta alanı boş bırakılamaz.");
            }

            
            if (email.Contains(" "))
            {
                return (false, "E-posta adresi boşluk içeremez.");
            }

           
            int atIndex = email.IndexOf('@');
            if (atIndex <= 0 || atIndex != email.LastIndexOf('@'))
            {
                return (false, "Geçersiz e-posta formatı! '@' işareti hatalı.");
            }

            string domainBolumu = email.Substring(atIndex + 1);
            if (!domainBolumu.Contains(".") || domainBolumu.StartsWith(".") || domainBolumu.EndsWith("."))
            {
                return (false, "Geçersiz e-posta domain (uzantı) formatı.");
            }

            return (true, string.Empty);
        }

       
        public static (bool Basarili, string HataMesaji) TarihGecerliMi(string year)
        {
            if (string.IsNullOrEmpty(year))
            {
                return (false, "Yıl alanı boş bırakılamaz.");
            }

            var parcalar = year.Split('/');
            if (parcalar.Length != 3 ||
                !int.TryParse(parcalar[0], out int yil) ||
                !int.TryParse(parcalar[1], out int ay) ||
                !int.TryParse(parcalar[2], out int gun))
            {
                return (false, "Geçersiz format Tarih YYYY/MM/DD şeklinde sayısal olmalıdır.");
            }

            if (yil < 1900 || yil > 2026 || ay < 1 || ay > 12 || gun < 1 || gun > 31)
            {
                return (false, "Geçersiz tarih aralığı Lütfen mantıklı bir yıl, ay (1-12) ve gün (1-31) girin.");
            }

            return (true, string.Empty);
        }

        public static void CreatePasswordHash(string password, out byte[] passwordHash, out byte[] passwordSalt)
        {
            using var hmac = new HMACSHA512();
            passwordSalt = hmac.Key;
            passwordHash = hmac.ComputeHash(Encoding.UTF8.GetBytes(password));
        }

      
        public static bool VerifyPasswordHash(string password, byte[] passwordHash, byte[] passwordSalt)
        {
           
            using (var hmac = new System.Security.Cryptography.HMACSHA512(passwordSalt))
            {
                var computedHash = hmac.ComputeHash(System.Text.Encoding.UTF8.GetBytes(password));
                return computedHash.SequenceEqual(passwordHash);
            }
        }


    }
}