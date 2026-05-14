using RouteSync.Application.DTOs;

namespace RouteSync.Application.Services;

public interface IOrderConsolidationService
{
    ConsolidationResultDto Consolidate(IEnumerable<OrderInputDto> orders);
}
