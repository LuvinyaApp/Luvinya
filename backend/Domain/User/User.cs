using Domain.Enums;
using System;
using System.Collections.Generic;
using System.Text;
using static System.Runtime.InteropServices.JavaScript.JSType;

namespace Domain.User
{
    public sealed class User(string username, string email, string date, Gender gender)
    {
        public Guid Id { get; set; } = Guid.NewGuid();
        public string Username { get; set; } = username;
        public string Email { get; set; } = email;
        public Gender Gender { get; set; } = gender;
        public string Date { get; set; } = date;

        public byte[]? PasswordHash { get; set; }
        public byte[]? PasswordSalt { get; set; }

        public string? RefreshToken { get; set; }
        public DateTime? RefreshTokenExpiryTime { get; set; }
    }
}
