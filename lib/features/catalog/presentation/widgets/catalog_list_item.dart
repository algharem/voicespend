import 'package:flutter/material.dart';
import '../../../../domain/entities/catalog_entity.dart';

class CatalogListItem extends StatelessWidget {
  final CatalogEntity catalog;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const CatalogListItem({
    super.key,
    required this.catalog,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        catalog.name,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: catalog.description != null ? Text(catalog.description!) : null,
      leading: Icon(
        Icons.inventory_2_outlined,
        color: Theme.of(context).colorScheme.primary,
      ),
      trailing: IconButton(
        icon: const Icon(Icons.delete_outline, color: Colors.red),
        onPressed: onDelete,
      ),
      onTap: onTap,
    );
  }
}
