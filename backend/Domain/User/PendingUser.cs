using Domain.Enums;
using System;

namespace Domain.User
{
    public sealed class PendingUser(string username, string email, string date, Gender gender)
    {
        public Guid Id { get; set; } = Guid.NewGuid();
        public string Username { get; set; } = username;
        public string Email { get; set; } = email;
        public Gender Gender { get; set; } = gender;
        public string Date { get; set; } = date;

        public byte[]? PasswordHash { get; set; }
        public byte[]? PasswordSalt { get; set; }

        public string VerificationCode { get; set; } = string.Empty;
        public DateTime CodeExpiryTime { get; set; }
    }
}