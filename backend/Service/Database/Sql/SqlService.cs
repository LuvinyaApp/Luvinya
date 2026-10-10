using System.Collections.Generic;
using System.Threading.Tasks;
using Microsoft.EntityFrameworkCore;
using Service.Interface;

namespace Service.Database.Sql;

public class SqlService : IKaydedebilir, ITumVerileriGetirebilir
{
    private readonly DbContext _context;

    public SqlService(DbContext context)
    {
        _context = context;
    }

    public async Task Kaydet<Veri>(Veri veri)
    {
    
        if (veri == null) return;

        if (veri is System.Collections.IEnumerable liste)
        {
            foreach (var item in liste)
            {
                if (_context.Entry(item).State == EntityState.Detached)
                    _context.Add(item);
            }

            await _context.SaveChangesAsync();
            return; 
        }

       
        if (_context.Entry(veri).State == EntityState.Detached)
            _context.Add(veri);
        else
            _context.Update(veri);

        await _context.SaveChangesAsync();
    }

    public async Task<List<T>> ButunVerileriGetir<T>() where T : class
    {
        return await _context.Set<T>().ToListAsync();
    }
}