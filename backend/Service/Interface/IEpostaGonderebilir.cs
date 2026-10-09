using System.Threading.Tasks;

namespace Service.Interface
{
    public interface IEPostaGonderebilir
    {
        Task EpostaGonderAsync(string aliciEmail, string konu, string govde);
    }
}