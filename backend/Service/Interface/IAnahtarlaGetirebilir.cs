using System.Threading.Tasks;

namespace Service.Interface;

public interface IAnahtarlaGetirebilir
{
    Task<T?> AnahtarlaGetir<T>(string anahtar);
    Task<bool> AnahtarlaSil(string anahtar);
}