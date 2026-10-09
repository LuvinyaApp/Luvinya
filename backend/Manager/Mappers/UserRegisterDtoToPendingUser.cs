using Domain.DTO;
using Domain.User;
using Manager.Interface;

namespace Manager.Mappers
{
    public class UserRegisterDtoToPendingUser : IMapper<UserRegisterDTO, PendingUser>
    {
        public PendingUser Cevir(UserRegisterDTO dto)
        {
            return new PendingUser(
                username: dto.Username,
                email: dto.Email,
                date: dto.Date,
                gender: dto.Gender
            );
        }
    }
}