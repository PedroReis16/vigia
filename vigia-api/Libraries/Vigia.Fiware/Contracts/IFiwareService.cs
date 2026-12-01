using Vigia.Fiware.Models.DeviceDTOs;
using Vigia.Models.Enums;

namespace Vigia.Fiware.Contracts;

public interface IFiwareService
{
    /// <summary>
    /// Verifica se o serviço do FIWARE está disponível conforme as configurações definidas nas configurações do projeto.
    /// Quando o serviço não esta dísponível ou as configurações divergem dos valores definidos, o serviço é registrado ou atualizado
    /// </summary>
    Task<bool> AddOrUpdateServiceAsync();

    /// <summary>
    /// Compara o schema de <c>Fiware:Devices</c> com o último valor persistido em
    /// <c>FiwareProperties</c>. Se houver divergência, atualiza os devices no IoT Agent
    /// via PUT e persiste o novo schema no banco.
    /// </summary>
    Task<bool> SyncDevicesSchemaAsync();

    /// <summary>
    /// Garante as subscrições Orion definidas em <c>Fiware:Subscriptions</c>
    /// para todos os devices do IoT Agent. Idempotente: reaproveita a subscrição
    /// correta e remove duplicatas da mesma URL.
    /// </summary>
    Task<bool> SyncSubscriptionsAsync();

    /// <summary>
    /// Provisiona um device no IoT Agent com o schema canônico de
    /// <c>Fiware:Devices</c> e a apikey do serviço (obrigatória para MQTT
    /// Ultralight não criar clone <c>Sensor:{deviceId}</c>), sincroniza a
    /// registration de comandos no Orion (<c>Fiware:ProviderUrl</c>, norte NGSI
    /// do IoT Agent) e as subscrições de <c>Fiware:Subscriptions</c>.
    /// Idempotente: remove shadows e registrations órfãs (path Traefik /iot),
    /// reprovisiona se faltar apikey, e reforça registration/subscrições.
    /// </summary>
    Task<bool> RegisterSensorAsync(Guid deviceId, string deviceName);

    /// <summary>
    /// Garante que cada device da lista esteja provisionado no IoT Agent com
    /// apikey MQTT alinhada (reconcilia órfãos e clones auto-criados).
    /// </summary>
    Task<bool> EnsureDevicesProvisionedAsync(IReadOnlyCollection<(Guid DeviceId, string DeviceName)> devices);

    /// <summary>
    /// Garante que o pool mock (<c>MockDevicesSeed</c>) esteja provisionado
    /// no IoT Agent, com registration de comandos e subscrições do Orion. Idempotente.
    /// Só roda com <c>MockDevices:Enabled</c>.
    /// </summary>
    Task<bool> EnsureSeedDeviceAsync(bool includeEdgeTestDevice);

    Task DeleteSensorAsync(Guid id, string name);
    Task<bool> SendCommandAsync(string deviceName, DeviceCommands command, string? commandValue = null);

    /// <summary>
    /// Lista uma página de devices provisionados no IoT Agent.
    /// </summary>
    Task<(List<IotAgentDeviceDTO> Devices, int TotalCount)> ListDevicesPageAsync(int offset, int limit);
}
