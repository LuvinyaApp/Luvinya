using System;
using System.Collections.Generic;
using System.Text;
using Domain.Enums;

namespace Domain.DTO
{
    public readonly struct UserRegisterDTO(string username,string password,string email, string date,Gender gender)
    {
        public string Username { get; init; } = username;
        public string Email { get; init; } = email;
        public string Password { get; init; } = password;
        public Gender Gender { get; init; } = gender;
        public string Date { get; init; } = date;
    }
}
