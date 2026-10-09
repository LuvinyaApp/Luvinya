using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using Domain.DTO;
using Domain.User;
using Manager.Interface;
using Service.Interface;
using Service.Security;

namespace Manager
{
    public sealed class PendingUserManager(IKaydedebilir kaydetmeServisi,ITumVerileriGetirebilir tumVerileriGetirmeServisi, IMapper<UserRegisterDTO, PendingUser> mapper)
    {
        public IKaydedebilir KaydetmeServisi { get; } = kaydetmeServisi;
        public ITumVerileriGetirebilir TumVerileriGetirebilir { get; } = tumVerileriGetirmeServisi;
        public IMapper<UserRegisterDTO, PendingUser> Mapper { get; } = mapper;

        public async Task<string> GeciciKullaniciOlustur(UserRegisterDTO dto)
        {
            var mevcutlar = await TumVerileriGetirebilir.ButunVerileriGetir<PendingUser>();
            mevcutlar.RemoveAll(x => x.Email == dto.Email);

            SecurityHelper.CreatePasswordHash(dto.Password, out byte[] hash, out byte[] salt);
            string kod = Random.Shared.Next(100000, 999999).ToString();

            var pendingUser = Mapper.Cevir(dto);
            pendingUser.PasswordHash = hash;
            pendingUser.PasswordSalt = salt;
            pendingUser.VerificationCode = kod;
            pendingUser.CodeExpiryTime = DateTime.UtcNow.AddMinutes(15);

            mevcutlar.Add(pendingUser);
            await KaydetmeServisi.Kaydet(mevcutlar);

            return kod;
        }

        public async Task<PendingUser?> BekleyenKullaniciyiGetir(string email)
        {
            var liste = await TumVerileriGetirebilir.ButunVerileriGetir<PendingUser>();
            return liste.FirstOrDefault(u => u.Email == email);
        }

        public async Task GeciciKullaniciSil(string email)
        {
            var liste = await TumVerileriGetirebilir.ButunVerileriGetir<PendingUser>();
            liste.RemoveAll(u => u.Email == email);
            await KaydetmeServisi.Kaydet(liste);
        }
    }
}