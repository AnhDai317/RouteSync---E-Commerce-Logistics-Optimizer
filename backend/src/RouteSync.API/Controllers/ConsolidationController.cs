using Microsoft.AspNetCore.Mvc;
using RouteSync.Application.DTOs;
using RouteSync.Application.Services;

namespace RouteSync.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Produces("application/json")]
public class ConsolidationController : ControllerBase
{
    private readonly IOrderConsolidationService _consolidationService;
    private readonly ILogger<ConsolidationController> _logger;

    public ConsolidationController(
        IOrderConsolidationService consolidationService,
        ILogger<ConsolidationController> logger)
    {
        _consolidationService = consolidationService;
        _logger = logger;
    }

    /// <summary>
    /// Accepts a list of raw orders and returns consolidated shipping batches.
    /// Batches whose total weight >= 10 kg automatically receive a 40% wholesale discount.
    /// </summary>
    /// <param name="orders">List of pending orders to consolidate.</param>
    /// <returns>Consolidated batches with cost savings breakdown.</returns>
    [HttpPost("run")]
    [ProducesResponseType(typeof(ConsolidationResultDto), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    public ActionResult<ConsolidationResultDto> Run([FromBody] List<OrderInputDto> orders)
    {
        if (orders is null || orders.Count == 0)
            return BadRequest(new { message = "At least one order is required." });

        _logger.LogInformation("Running consolidation for {Count} orders.", orders.Count);

        var result = _consolidationService.Consolidate(orders);

        _logger.LogInformation(
            "Consolidation complete. {BatchCount} batches created. Total saved: {Saved:C}",
            result.Batches.Count, result.TotalSavedAmount);

        return Ok(result);
    }
}
