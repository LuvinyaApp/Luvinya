using System;
using System.Collections.Generic;
using System.Text;

namespace Domain.DTO
{
    public readonly struct VerifyEmailDTO(string email,string code)
    {
        public string Email { get; init; } = email;
        public string Code { get; init; } = code;
    }
}
