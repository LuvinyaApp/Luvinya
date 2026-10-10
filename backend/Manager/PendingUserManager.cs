using System;
using System.Threading.Tasks;
using Domain.DTO;
using Domain.User;
using Manager.Interface;
using Service.Interface;
using Service.Security;

namespace Manager
{
    public sealed class PendingUserManager(ISureliKaydedebilir sureliKaydetmeServisi,IAnahtarlaGetirebilir anahtarlaGetirmeServisi,IMapper<UserRegisterDTO, PendingUser> mapper)
    {
        public ISureliKaydedebilir SureliKaydetmeServisi { get; } = sureliKaydetmeServisi;
        public IAnahtarlaGetirebilir AnahtarlaGetirmeServisi { get; } = anahtarlaGetirmeServisi;
        public IMapper<UserRegisterDTO, PendingUser> Mapper { get; } = mapper;

        private static string AnahtarUret(string email) => $"pending:{email.Trim().ToLower()}";

        public async Task<string> GeciciKullaniciOlustur(UserRegisterDTO dto)
        {
            SecurityHelper.CreatePasswordHash(dto.Password, out byte[] hash, out byte[] salt);
            string kod = Random.Shared.Next(100000, 999999).ToString();

            var pendingUser = Mapper.Cevir(dto);
            pendingUser.PasswordHash = hash;
            pendingUser.PasswordSalt = salt;
            pendingUser.VerificationCode = kod;
            pendingUser.CodeExpiryTime = DateTime.UtcNow.AddMinutes(15);

            await SureliKaydetmeServisi.SureliKaydet(AnahtarUret(dto.Email), pendingUser, TimeSpan.FromMinutes(15));

            return kod;
        }

        public async Task<PendingUser?> BekleyenKullaniciyiGetir(string email)
        {
            return await AnahtarlaGetirmeServisi.AnahtarlaGetir<PendingUser>(AnahtarUret(email));
        }

        public async Task GeciciKullaniciSil(string email)
        {
            await AnahtarlaGetirmeServisi.AnahtarlaSil(AnahtarUret(email));
        }

        private static string SifreSifirlamaAnahtariUret(string email) => $"reset:{email.Trim().ToLower()}";

        public async Task<string> SifreSifirlamaKoduOlustur(string email)
        {
            string kod = Random.Shared.Next(100000, 999999).ToString();
            await SureliKaydetmeServisi.SureliKaydet(SifreSifirlamaAnahtariUret(email), kod, TimeSpan.FromMinutes(10));
            return kod;
        }

        public async Task<string?> SifreSifirlamaKoduGetir(string email)
        {
            return await AnahtarlaGetirmeServisi.AnahtarlaGetir<string>(SifreSifirlamaAnahtariUret(email));
        }

        public async Task SifreSifirlamaKoduSil(string email)
        {
            await AnahtarlaGetirmeServisi.AnahtarlaSil(SifreSifirlamaAnahtariUret(email));
        }
    }
}