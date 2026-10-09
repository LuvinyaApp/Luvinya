using System;
using System.Collections.Generic;
using System.Text;

namespace Domain.DTO
{
    public readonly struct UserLoginDTO(string username, string password)
    {
        public string Username { get; init; } = username;
        public string Password { get; init; } = password;
    }
}
