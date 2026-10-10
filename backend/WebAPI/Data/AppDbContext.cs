using Domain.User;
using Microsoft.EntityFrameworkCore;
using System.Reflection.Emit;

namespace Service.Database;

public class AppDbContext : DbContext
{
    public AppDbContext(DbContextOptions<AppDbContext> options) : base(options) { }

    // Veritabanındaki tablomuz
    public DbSet<User> Users { get; set; }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<User>().ToTable("Users");
        base.OnModelCreating(modelBuilder);
    }
}