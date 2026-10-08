using Domain.DTO;
using Domain.User;
using Manager;
using Manager.Interface;
using Manager.Mappers;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi;
using Service;
using Service.Database;
using Service.Interface;
using System.Text;

var builder = WebApplication.CreateBuilder(args);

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
                    builder.Configuration
                        .GetSection("AppSettings:Token")
                        .Value!
                )
            ),

            ValidateIssuer = false,
            ValidateAudience = false
        };
    });

// --- Servisler ---

builder.Services.AddScoped<JsonService>(serviceProvider =>
{
    var logger = serviceProvider.GetRequiredService<ILogger<JsonService>>();

    string dosyaYolu = Path.Combine(
        AppContext.BaseDirectory,
        "Data",
        "kullanicilar.json"
    );

    return new JsonService(dosyaYolu, logger);
});

builder.Services.AddScoped<TokenService>();

builder.Services.AddScoped<IKaydedebilir>(
    serviceProvider =>
        serviceProvider.GetRequiredService<JsonService>()
);

builder.Services.AddScoped<ITumVerileriGetirebilir>(
    serviceProvider =>
        serviceProvider.GetRequiredService<JsonService>()
);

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


app.UseAuthentication();
app.UseAuthorization();


app.MapControllers();

app.Run();