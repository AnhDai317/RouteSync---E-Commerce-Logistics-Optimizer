namespace RouteSync.Application.DTOs;

public record ConsolidatedBatchDto(
    string DestinationZipCode,
    int OrderCount,
    decimal TotalWeightKg,
    decimal OriginalShippingTotal,
    decimal DiscountedShippingTotal,
    decimal SavedAmount,
    bool DiscountApplied,
    IReadOnlyList<OrderInputDto> Orders
);

public record ConsolidationResultDto(
    IReadOnlyList<ConsolidatedBatchDto> Batches,
    decimal TotalSavedAmount
);
