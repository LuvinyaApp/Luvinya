using System;
using System.Collections.Generic;
using System.Text;

namespace Domain.DTO
{
    public readonly struct ForgotPasswordDTO(string email)
    {
        public string Email { get; init; } = email;
    }
}