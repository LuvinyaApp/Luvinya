namespace Domain.DTO;

public readonly struct EmailKuyrukMesajiDTO(string email,string username,string kod)
{
    public string Email { get; init; } = email;
    public string Username { get; init; } = username;
    public string Kod { get; init; } = kod;
}