# Backend - Luvinya API (C#)

Sahip: @yalnizkodlamaci
Stack: .NET 8 LTS, ASP.NET Core Web API, EF Core, PostgreSQL, JWT, Swashbuckle.

## Çalıştırma (sabit)

```bash
dotnet run --project src/Luvinya.Api
```

- Port: `5000` (değiştirme, Flutter `http://10.0.2.2:5000/api` bekler)
- Swagger: `http://localhost:5000/swagger`
- API sözleşmesi: `../docs/api-contract.md` (tek kaynak)

## Beklenen yapı

```text
backend/
  src/Luvinya.Api/
    Program.cs
    Controllers/
      AuthController.cs
      HoroscopeController.cs
      EnergyController.cs
      IchingController.cs
      YogaController.cs
    Dtos/
    Data/
      AppDbContext.cs
      *.json (statik içerik: burç şablonları, iching, yoga)
    README.md (bu dosya)
```

## Kurallar (bkz /AGENTS.md)

- Her action üstünde `/// <summary>` + response code.
- Karmaşık hesap üstünde `// NEDEN:` Türkçe.
- Endpoint değişirse `docs/api-contract.md` aynı PR'da güncellenir.
- `mobile/` klasörüne dokunma.
