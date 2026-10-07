using System;
using System.Collections.Generic;
using System.Text;

namespace Manager.Interface
{
    public interface IMapper<TKaynak,THedef>
    {
        THedef Cevir(TKaynak Kaynak);
    }
}
