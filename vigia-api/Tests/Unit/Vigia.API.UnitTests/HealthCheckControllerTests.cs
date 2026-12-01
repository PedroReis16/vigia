using System.Reflection;
using Microsoft.AspNetCore.Authorization;
using Vigia.API.Controllers;

namespace Vigia.API.UnitTests;

public class HealthCheckControllerTests
{
    [Fact]
    public void Get_IsAnonymous()
    {
        // A FallbackPolicy exige usuário autenticado; o health-check precisa responder sem token.
        MethodInfo? method = typeof(HealthCheckController).GetMethod(nameof(HealthCheckController.Get));
        Assert.NotNull(method);
        Assert.NotNull(method!.GetCustomAttribute<AllowAnonymousAttribute>());
    }
}
