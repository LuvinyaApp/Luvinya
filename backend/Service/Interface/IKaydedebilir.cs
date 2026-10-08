using System;
using System.Collections.Generic;
using System.Text;

namespace Service.Interface
{
    public interface IKaydedebilir
    {
        Task Kaydet<T>(T veri);
    }
}
