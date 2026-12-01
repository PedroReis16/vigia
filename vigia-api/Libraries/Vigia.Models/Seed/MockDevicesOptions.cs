using Microsoft.Extensions.Configuration;

namespace Vigia.Models.Seed;

/// <summary>
/// Liga o pool de devices simulados (<see cref="MockDevicesSeed"/>), usado pelo worker vigia-devices:
/// seed no banco ligado ao grupo do admin, provisionamento no FIWARE e thumbnails de fallback.
/// Desligado no appsettings.json e ligado no appsettings.Development.json; na VM de demo,
/// <c>MockDevices__Enabled=true</c> no default.env.
/// </summary>
public sealed class MockDevicesOptions
{
    public const string SectionName = "MockDevices";

    public bool Enabled { get; init; }

    /// <summary>Inclui também o device de teste do edge real (<see cref="TestDeviceSeed"/>).</summary>
    public bool IncludeEdgeTestDevice { get; init; }

    public static MockDevicesOptions From(IConfiguration configuration) => new()
    {
        Enabled = configuration.GetValue<bool>($"{SectionName}:Enabled"),
        IncludeEdgeTestDevice = configuration.GetValue<bool>($"{SectionName}:IncludeEdgeTestDevice"),
    };
}
