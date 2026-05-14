// ============================================================
//  RouteSync Flutter App — models/consolidation_models.dart
// ============================================================

class OrderInput {
  final String sellerId;
  final String destinationZipCode;
  final double weightKg;
  final double shippingCost;

  const OrderInput({
    required this.sellerId,
    required this.destinationZipCode,
    required this.weightKg,
    required this.shippingCost,
  });

  Map<String, dynamic> toJson() => {
        'sellerId': sellerId,
        'destinationZipCode': destinationZipCode,
        'weightKg': weightKg,
        'shippingCost': shippingCost,
      };
}

class ConsolidatedBatch {
  final String destinationZipCode;
  final int orderCount;
  final double totalWeightKg;
  final double originalShippingTotal;
  final double discountedShippingTotal;
  final double savedAmount;
  final bool discountApplied;

  const ConsolidatedBatch({
    required this.destinationZipCode,
    required this.orderCount,
    required this.totalWeightKg,
    required this.originalShippingTotal,
    required this.discountedShippingTotal,
    required this.savedAmount,
    required this.discountApplied,
  });

  factory ConsolidatedBatch.fromJson(Map<String, dynamic> json) =>
      ConsolidatedBatch(
        destinationZipCode: json['destinationZipCode'] as String,
        orderCount: json['orderCount'] as int,
        totalWeightKg: (json['totalWeightKg'] as num).toDouble(),
        originalShippingTotal:
            (json['originalShippingTotal'] as num).toDouble(),
        discountedShippingTotal:
            (json['discountedShippingTotal'] as num).toDouble(),
        savedAmount: (json['savedAmount'] as num).toDouble(),
        discountApplied: json['discountApplied'] as bool,
      );
}

class ConsolidationResult {
  final List<ConsolidatedBatch> batches;
  final double totalSavedAmount;

  const ConsolidationResult({
    required this.batches,
    required this.totalSavedAmount,
  });

  factory ConsolidationResult.fromJson(Map<String, dynamic> json) =>
      ConsolidationResult(
        batches: (json['batches'] as List)
            .map((b) => ConsolidatedBatch.fromJson(b as Map<String, dynamic>))
            .toList(),
        totalSavedAmount: (json['totalSavedAmount'] as num).toDouble(),
      );
}
