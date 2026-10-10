using System;
using System.Collections.Generic;
using System.Text;

namespace Service.Interface
{
    public interface ITumVerileriGetirebilir
    {
        public Task<List<T>> ButunVerileriGetir<T>() where T : class;
    }
}
