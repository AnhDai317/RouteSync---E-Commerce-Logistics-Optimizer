namespace RouteSync.Domain.Entities;

public enum OrderStatus
{
    Pending,
    Consolidated,
    Shipped
}

public class Order
{
    public Guid Id { get; private set; }
    public string SellerId { get; private set; } = string.Empty;
    public string DestinationZipCode { get; private set; } = string.Empty;
    public decimal WeightKg { get; private set; }
    public decimal ShippingCost { get; private set; }
    public OrderStatus Status { get; private set; }

    // EF Core constructor
    private Order() { }

    public Order(string sellerId, string destinationZipCode, decimal weightKg, decimal shippingCost)
    {
        Id = Guid.NewGuid();
        SellerId = sellerId ?? throw new ArgumentNullException(nameof(sellerId));
        DestinationZipCode = destinationZipCode ?? throw new ArgumentNullException(nameof(destinationZipCode));
        WeightKg = weightKg > 0 ? weightKg : throw new ArgumentException("Weight must be positive.", nameof(weightKg));
        ShippingCost = shippingCost >= 0 ? shippingCost : throw new ArgumentException("Shipping cost cannot be negative.", nameof(shippingCost));
        Status = OrderStatus.Pending;
    }

    public void MarkConsolidated() => Status = OrderStatus.Consolidated;
    public void MarkShipped() => Status = OrderStatus.Shipped;
}
