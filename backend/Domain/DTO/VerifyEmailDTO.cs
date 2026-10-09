using System;
using System.Collections.Generic;
using System.Text;

namespace Domain.DTO
{
    public readonly struct VerifyEmailDTO
    {
        public string Email { get; init; }
        public string Code { get; init; }
    }
}
