using Service.Interface;
using Service.Database;
using Manager;
using Manager.Mappers;
using Domain.DTO;
using Domain.User;
using Manager.Interface;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

// --- Servisler ---

builder.Services.AddScoped<JsonService>(ServiceProvider =>
{
    var logger = ServiceProvider.GetRequiredService<ILogger<JsonService>>();
    string dosyaYolu = "C://Oyunumuz/Database/Kullanıcılar.json";
    return new JsonService(dosyaYolu, logger);
});

builder.Services.AddScoped<IKaydedebilir>(ServiceProvider => ServiceProvider.GetRequiredService<JsonService>());
builder.Services.AddScoped<ITumVerileriGetirebilir>(ServiceProvider => ServiceProvider.GetRequiredService<JsonService>());
builder.Services.AddScoped<IMapper<UserRegisterDTO, User>, UserRegisterDtoToUser>();
builder.Services.AddScoped<UserManager>();

// -------------------------

var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseHttpsRedirection();
app.MapControllers();
app.Run();