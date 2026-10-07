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
    public sealed class UserManager(IKaydedebilir kaydetmeServisi,ITumVerileriGetirebilir tumVerileriGetirmeServisi,IMapper<UserRegisterDTO,User> ıMapper)
    {
        public IKaydedebilir KaydetmeServisi = kaydetmeServisi;
        public ITumVerileriGetirebilir TumVerileriGetirebilir = tumVerileriGetirmeServisi;
        public IMapper<UserRegisterDTO,User> Imapper = ıMapper;


        public async Task Kaydet(UserRegisterDTO userRegisterDTO)
        {
            var yeniKullanici = Imapper.Cevir(userRegisterDTO);
            SecurityHelper.CreatePasswordHash(userRegisterDTO.Password, out byte[] Hash, out byte[] Salt);
            yeniKullanici.PasswordHash = Hash;
            yeniKullanici.PasswordSalt = Salt;

     
            var mevcutKullanicilar = await TumVerileriGetirebilir.ButunVerileriGetir<User>();

      
            mevcutKullanicilar.Add(yeniKullanici);

       
            await KaydetmeServisi.Kaydet(mevcutKullanicilar);
        }
    }
}
