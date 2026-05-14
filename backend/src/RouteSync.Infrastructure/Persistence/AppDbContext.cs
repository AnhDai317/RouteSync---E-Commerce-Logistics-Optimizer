using Microsoft.EntityFrameworkCore;
using RouteSync.Domain.Entities;

namespace RouteSync.Infrastructure.Persistence;

public class AppDbContext : DbContext
{
    public AppDbContext(DbContextOptions<AppDbContext> options) : base(options) { }

    public DbSet<Order> Orders => Set<Order>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        modelBuilder.Entity<Order>(entity =>
        {
            entity.HasKey(o => o.Id);
            entity.Property(o => o.SellerId).IsRequired().HasMaxLength(100);
            entity.Property(o => o.DestinationZipCode).IsRequired().HasMaxLength(20);
            entity.Property(o => o.WeightKg).HasPrecision(10, 3);
            entity.Property(o => o.ShippingCost).HasPrecision(18, 2);
            entity.Property(o => o.Status).HasConversion<string>().HasMaxLength(20);

            entity.HasIndex(o => o.DestinationZipCode);
            entity.HasIndex(o => new { o.Status, o.DestinationZipCode });
        });
    }
}
