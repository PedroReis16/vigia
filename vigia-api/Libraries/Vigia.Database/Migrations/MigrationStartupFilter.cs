using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Hosting;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;
using Vigia.Models.Seed;

namespace Vigia.Database.Migrations;

public class MigrationStartupFilter<TContext> : IStartupFilter where TContext : DbContext
{
    public Action<IApplicationBuilder> Configure(Action<IApplicationBuilder> next)
    {
        return app =>
            {
                using (IServiceScope scope = app.ApplicationServices.CreateScope())
                {
                    ILogger<MigrationStartupFilter<TContext>>? logger = scope.ServiceProvider.GetService<ILogger<MigrationStartupFilter<TContext>>>();
                    MockDevicesOptions mockDevices = MockDevicesOptions.From(
                        scope.ServiceProvider.GetRequiredService<IConfiguration>());
                    try
                    {
                        foreach (TContext context in scope.ServiceProvider.GetServices<TContext>())
                        {
                            context.Database.SetCommandTimeout(0);
                            context.Database.Migrate();

                            if (mockDevices.Enabled && context is VigiaDbContext db)
                                TestDeviceLocalSeed.Apply(db, logger, mockDevices.IncludeEdgeTestDevice);
                        }
                    }
                    catch (Exception ex)
                    {
                        logger?.LogCritical(ex, "Erro durante a execução das Migrations no banco de dados: {0}", ex.Message);
                    }
                }
                next(app);
            };
    }

}
