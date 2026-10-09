using System;
using System.Collections.Generic;
using System.Text;

namespace Domain.DTO
{
    public struct VerifyEmailDTO
    {
        public string Email { get; init; }
        public string Code { get; init; }
    }
}
