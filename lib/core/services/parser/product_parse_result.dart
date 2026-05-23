class ProductParseResult {
  final bool success;
  final String? error;

  final String? productId;
  final String? productName;

  final double? quantity;
  final String? unit;

  final String? baseUnit;
  final double? normalizedQuantity;

  final double? unitPrice;
  final double? totalPrice;

  final double? similarity;

  final String? category;

  const ProductParseResult({
    required this.success,
    this.error,
    this.productId,
    this.productName,
    this.quantity,
    this.unit,
    this.baseUnit,
    this.normalizedQuantity,
    this.unitPrice,
    this.totalPrice,
    this.similarity,
    this.category,
  });

  @override
  String toString() =>
      'ProductParseResult(success: $success, product: $productName, quantity: $quantity, totalPrice: $totalPrice, category: $category)';
}
