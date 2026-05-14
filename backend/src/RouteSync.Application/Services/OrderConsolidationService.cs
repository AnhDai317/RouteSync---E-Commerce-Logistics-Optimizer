using RouteSync.Application.DTOs;

namespace RouteSync.Application.Services;

/// <summary>
/// Core business logic: groups orders by DestinationZipCode.
/// Batches with total weight >= 10 kg receive a 40% wholesale discount on shipping.
/// </summary>
public class OrderConsolidationService : IOrderConsolidationService
{
    private const decimal ConsolidationThresholdKg = 10m;
    private const decimal WholesaleDiscountRate = 0.40m;

    public ConsolidationResultDto Consolidate(IEnumerable<OrderInputDto> orders)
    {
        if (orders is null) throw new ArgumentNullException(nameof(orders));

        // Only process Pending orders (simulate filtering by status)
        var pendingOrders = orders.ToList();

        // Group by destination zip code
        var groups = pendingOrders
            .GroupBy(o => o.DestinationZipCode)
            .Select(group => BuildBatch(group.Key, group.ToList()))
            .OrderByDescending(b => b.SavedAmount)
            .ToList();

        var totalSaved = groups.Sum(b => b.SavedAmount);

        return new ConsolidationResultDto(groups, totalSaved);
    }

    private static ConsolidatedBatchDto BuildBatch(string zipCode, List<OrderInputDto> orders)
    {
        var totalWeight = orders.Sum(o => o.WeightKg);
        var originalShipping = orders.Sum(o => o.ShippingCost);

        bool discountApplied = totalWeight >= ConsolidationThresholdKg;

        var discountedShipping = discountApplied
            ? originalShipping * (1 - WholesaleDiscountRate)
            : originalShipping;

        var saved = originalShipping - discountedShipping;

        return new ConsolidatedBatchDto(
            DestinationZipCode: zipCode,
            OrderCount: orders.Count,
            TotalWeightKg: totalWeight,
            OriginalShippingTotal: originalShipping,
            DiscountedShippingTotal: discountedShipping,
            SavedAmount: saved,
            DiscountApplied: discountApplied,
            Orders: orders.AsReadOnly()
        );
    }
}
