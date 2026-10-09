using System.Threading.Tasks;

namespace Service.Interface;

public interface IKuyrugaGonderebilir
{
    Task KuyrugaGonder<T>(string kuyrukAdi, T mesaj);
}