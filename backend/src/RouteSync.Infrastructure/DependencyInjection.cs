using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using RouteSync.Application.Services;
using RouteSync.Infrastructure.Persistence;

namespace RouteSync.Infrastructure;

public static class DependencyInjection
{
    public static IServiceCollection AddInfrastructure(
        this IServiceCollection services,
        string connectionString)
    {
        services.AddDbContext<AppDbContext>(options =>
            options.UseSqlServer(connectionString,
                sql => sql.EnableRetryOnFailure(3)));

        services.AddScoped<IOrderConsolidationService, OrderConsolidationService>();

        return services;
    }
}
