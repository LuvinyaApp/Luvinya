using Domain.DTO;
using Domain.User;
using Manager;
using Manager.Interface;
using Manager.Mappers;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.HttpOverrides;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi;
using Service;
using Service.BackgroundService;
using Service.Database;
using Service.Database.Json;
using Service.Database.Sql;
using Service.Interface;
using StackExchange.Redis;
using System.IO;
using System.Text;
using System.Threading.RateLimiting;
using WebAPI.BackgroundServices;
using WebAPI.RateLimiting;

var builder = WebApplication.CreateBuilder(args);

// Rate limiting: altyapi seviyesinde DEGIL, uygulama ici politika olarak.
// Global limit yoktur; yalnizca [EnableRateLimiting] attribute'u tasiyan
// endpoint'ler (AuthController Login/Register) limitlenir.
builder.Services.AddLuvinyaRateLimiting(builder.Configuration);

// Controllers
builder.Services.AddControllers();

// Swagger
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(c =>
{
    c.AddSecurityDefinition("Bearer", new OpenApiSecurityScheme
    {
        Description = "JWT token giriniz.",
        Name = "Authorization",
        In = ParameterLocation.Header,
        Type = SecuritySchemeType.Http,
        Scheme = "bearer",
        BearerFormat = "JWT"
    });

    c.AddSecurityRequirement(document => new OpenApiSecurityRequirement
    {
        [new OpenApiSecuritySchemeReference("Bearer", document)] = []
    });
});

// JWT Authentication
builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuerSigningKey = true,
            IssuerSigningKey = new SymmetricSecurityKey(
                Encoding.UTF8.GetBytes(
                    builder.Configuration.GetSection("AppSettings:Token").Value!
                )
            ),
            ValidateIssuer = false,
            ValidateAudience = false
        };
    });

// ==========================================
// 1. REDIS BAĞLANTISI VE SERVİSLERİ
// ==========================================
var redisHost = builder.Configuration.GetConnectionString("Redis") ?? "localhost:6379";
builder.Services.AddSingleton<IConnectionMultiplexer>(ConnectionMultiplexer.Connect(redisHost));

builder.Services.AddScoped<RedisService>();
builder.Services.AddScoped<ISureliKaydedebilir>(sp => sp.GetRequiredService<RedisService>());
builder.Services.AddScoped<IAnahtarlaGetirebilir>(sp => sp.GetRequiredService<RedisService>());

// ==========================================
// 2. RABBITMQ VE ARKA PLAN DİNLEYİCİSİ
// ==========================================

builder.Services.AddSingleton<IKuyrugaGonderebilir, RabbitMqService>();


builder.Services.AddHostedService<EmailKuyrukDinleyicisi>();


builder.Services.AddHostedService<SifreSifirlamaKuyrukDinleyicisi>();

// ==========================================
// 3. E-POSTA VE YARDIMCI SERVİSLER
// ==========================================

builder.Services.AddScoped<IEPostaGonderebilir, EmailService>();
builder.Services.AddScoped<TokenService>();

// Mapper Kayıtları
builder.Services.AddScoped<IMapper<UserRegisterDTO, User>, UserRegisterDtoToUser>();
builder.Services.AddScoped<IMapper<UserRegisterDTO, PendingUser>, UserRegisterDtoToPendingUser>();

// ==========================================
// 4. MANAGER KAYITLARI
// ==========================================

// JSON
//builder.Services.AddScoped<UserManager>(serviceProvider =>
//{
//  var logger = serviceProvider.GetRequiredService<ILogger<JsonService>>();
//  var mapper = serviceProvider.GetRequiredService<IMapper<UserRegisterDTO, User>>();
// string userDosyaYolu = Path.Combine(AppContext.BaseDirectory, "Data", "kullanicilar.json");

// var userJsonService = new JsonService(userDosyaYolu, logger);
//  return new UserManager(userJsonService, userJsonService, mapper);
//});
//

//builder.Services.AddScoped<PendingUserManager>();

//SQL


builder.Services.AddDbContext<AppDbContext>(options =>
{
    var connectionString = builder.Configuration.GetConnectionString("DefaultConnection")
                           ?? "Server=localhost;Database=LuvinyaDb;Trusted_Connection=True;TrustServerCertificate=True;";
    options.UseSqlServer(connectionString);
});


builder.Services.AddScoped<DbContext>(provider => provider.GetRequiredService<AppDbContext>());


builder.Services.AddScoped<SqlService>();


builder.Services.AddScoped<UserManager>(serviceProvider =>
{
    var sqlService = serviceProvider.GetRequiredService<SqlService>();
    var mapper = serviceProvider.GetRequiredService<IMapper<UserRegisterDTO, User>>();

    return new UserManager(sqlService, sqlService, mapper);
});


builder.Services.AddScoped<PendingUserManager>();

// ==========================================

var app = builder.Build();

using (var scope = app.Services.CreateScope())
{
    var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
    db.Database.EnsureCreated();
}

if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

// NEDEN sirasi: ForwardedHeaders, rate limiter'in dogru IP okuması icin ONCE
// gelmelidir. Middleware sirasi kayit sirasiyla ayni degildir; bu yuzden
// ayrica burada cagriliyor.
app.UseForwardedHeaders();
// (options DI tarafindan AddLuvinyaRateLimiting icinde yapilandirildi)

app.UseRateLimiter();

app.UseHttpsRedirection();
app.UseAuthentication();
app.UseAuthorization();
app.MapControllers();
app.Run();