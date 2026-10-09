using System;
using System.Collections.Generic;
using System.Text;

namespace Service.Interface
{
    public interface ISureliKaydedebilir
    {
        Task SureliKaydet<T>(string anahtar, T veri, TimeSpan sure);
    }
}
