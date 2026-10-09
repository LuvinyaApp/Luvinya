using System;
using System.Text.Json;
using System.Threading.Tasks;
using Service.Interface;
using StackExchange.Redis;

namespace Service.Database;

public class RedisService(IConnectionMultiplexer redis) : ISureliKaydedebilir, IAnahtarlaGetirebilir
{
    private readonly IDatabase _db = redis.GetDatabase();

    public async Task SureliKaydet<T>(string anahtar, T veri, TimeSpan sure)
    {
        var json = JsonSerializer.Serialize(veri);
        await _db.StringSetAsync(anahtar, json, sure);
    }

    public async Task<T?> AnahtarlaGetir<T>(string anahtar)
    {
        var json = await _db.StringGetAsync(anahtar);
        if (json.IsNullOrEmpty) return default;

        return JsonSerializer.Deserialize<T>(json.ToString());
    }

    public async Task<bool> AnahtarlaSil(string anahtar)
    {
        return await _db.KeyDeleteAsync(anahtar);


    }
}