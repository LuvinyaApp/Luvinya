using System;
using System.Collections.Generic;
using System.IO;
using System.Text.Json;
using System.Threading;
using System.Threading.Tasks;
using Microsoft.Extensions.Logging;
using Service.Interface;

namespace Service.Database.Json
{
    public class JsonService : IKaydedebilir, ITumVerileriGetirebilir
    {
        private readonly string _dosyaYolu;
        private readonly string _yedekDosyaYolu;
        private readonly ILogger<JsonService> _logger;
        private static readonly SemaphoreSlim _fileLock = new(1, 1);

        JsonSerializerOptions options = new()
        {
            WriteIndented = true
        };

        public JsonService(string dosyaYolu, ILogger<JsonService> logger)
        {
            _dosyaYolu = dosyaYolu;
            _yedekDosyaYolu = dosyaYolu.Replace(".json", "_yedek.json");
            _logger = logger;

            var klasorYolu = Path.GetDirectoryName(_dosyaYolu);
            if (!string.IsNullOrEmpty(klasorYolu) && !Directory.Exists(klasorYolu))
            {
                Directory.CreateDirectory(klasorYolu);
            }
        }

        public async Task Kaydet<Veri>(Veri veri)
        {
            await _fileLock.WaitAsync(); 
            try
            {
                await KaydetInternal(veri);
            }
            finally
            {
                _fileLock.Release(); 
            }
        }

        public async Task<List<T>> ButunVerileriGetir<T>() where T : class
        {
            await _fileLock.WaitAsync(); 
            try
            {
                if (File.Exists(_dosyaYolu) && new FileInfo(_dosyaYolu).Length > 0)
                {
                    try
                    {
                        var json = await File.ReadAllTextAsync(_dosyaYolu);
                        var liste = JsonSerializer.Deserialize<List<T>>(json, options);
                        if (liste != null) return liste;
                    }
                    catch (Exception ex)
                    {
                        _logger.LogError(ex, "LOGGER : DİKKAT Ana Kullanicilar.json dosyası bozulmuş Yedekten kurtarma operasyonu başlatılıyor...");
                    }
                }

                if (File.Exists(_yedekDosyaYolu) && new FileInfo(_yedekDosyaYolu).Length > 0)
                {
                    try
                    {
                        _logger.LogInformation("LOGGER : Yedek dosyadan veriler başarıyla kurtarılıyor...");
                        var yedekJson = await File.ReadAllTextAsync(_yedekDosyaYolu);
                        var yedekListe = JsonSerializer.Deserialize<List<T>>(yedekJson, options);

                        if (yedekListe != null)
                        {
              
                            await KaydetInternal(yedekListe);
                            return yedekListe;
                        }
                    }
                    catch (Exception ex)
                    {
                        _logger.LogError(ex, "LOGGER : Yedek dosya da bozuk");
                    }
                }
                return new List<T>();
            }
            finally
            {
                _fileLock.Release();
            }
        }
        private async Task KaydetInternal<Veri>(Veri veri)
        {
            var json = JsonSerializer.Serialize(veri, options);
            if (File.Exists(_dosyaYolu) && new FileInfo(_dosyaYolu).Length > 0)
            {
                try
                {
                    File.Copy(_dosyaYolu, _yedekDosyaYolu, overwrite: true);
                }
                catch (Exception ex)
                {
                    _logger.LogWarning(ex, "LOGGER : Yedek alma sırasında bir uyarı oluştu, ancak ana kayıt devam ediyor.");
                }
            }
            await File.WriteAllTextAsync(_dosyaYolu, json);
        }
    }
}