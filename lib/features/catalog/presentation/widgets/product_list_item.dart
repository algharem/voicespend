import 'package:flutter/material.dart';
import '../../../../domain/entities/product_entity.dart';

class ProductListItem extends StatelessWidget {
  final ProductEntity product;
  final VoidCallback onDelete;

  const ProductListItem({
    super.key,
    required this.product,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        product.nameAr,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        '${product.basePrice.toStringAsFixed(2)} YER / ${product.baseQuantity} ${product.baseUnit}',
        style: TextStyle(color: Colors.grey[600]),
      ),
      leading: Icon(
        Icons.local_grocery_store_outlined,
        color: Theme.of(context).colorScheme.primary,
      ),
      trailing: IconButton(
        icon: const Icon(Icons.delete_outline, color: Colors.red),
        onPressed: onDelete,
      ),
    );
  }
}
