namespace RouteSync.Application.DTOs;

public record OrderInputDto(
    string SellerId,
    string DestinationZipCode,
    decimal WeightKg,
    decimal ShippingCost
);
