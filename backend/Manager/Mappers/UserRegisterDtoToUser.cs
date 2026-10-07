using System;
using System.Collections.Generic;
using System.Text;
using Domain.DTO;
using Domain.User;
using Manager.Interface;

namespace Manager.Mappers
{
    public class UserRegisterDtoToUser : IMapper<UserRegisterDTO,User>
    {
        public User Cevir(UserRegisterDTO userRegisterDto) 
        {
            return new User
            (
                username: userRegisterDto.Username,
                email: userRegisterDto.Email,
                date: userRegisterDto.Date,
                gender: userRegisterDto.Gender
            );    
        }
    }
}
