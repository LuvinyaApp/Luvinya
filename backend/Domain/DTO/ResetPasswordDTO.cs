using System;
using System.Collections.Generic;
using System.Text;

namespace Domain.DTO
{

    public readonly struct ResetPasswordDTO(string email, string code, string newPassword)
    {
        public string Email { get; init; } = email;
        public string Code { get; init; } = code;
        public string NewPassword { get; init; } = newPassword;
    }
}