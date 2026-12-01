using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Vigia.API.Controllers;

[ApiController]
[Route("[controller]")]
public class HealthCheckController : ControllerBase
{
    // Sem token: monitoramento externo chama esta rota. A FallbackPolicy exige usuário autenticado no resto.
    [AllowAnonymous]
    [HttpGet]
    public IActionResult Get()
    {
        return Ok(new { message = "Vigia, cuidar de quem você ama nunca foi tão fácil" });
    }
}