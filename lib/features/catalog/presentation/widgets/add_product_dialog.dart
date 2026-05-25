import 'package:flutter/material.dart';

class AddProductDialog extends StatefulWidget {
  final Future<void> Function(String nameAr, String nameEn, double basePrice, String baseUnit, String category) onAdd;

  const AddProductDialog({super.key, required this.onAdd});

  @override
  State<AddProductDialog> createState() => _AddProductDialogState();
}

class _AddProductDialogState extends State<AddProductDialog> {
  late TextEditingController _nameArController;
  late TextEditingController _nameEnController;
  late TextEditingController _priceController;
  late TextEditingController _quantityController;
  String _selectedUnit = 'جم';
  String _selectedCategory = 'أخرى';
  bool _isLoading = false;

  final List<String> _units = ['جم', 'كيلو', 'مل', 'لتر'];
  final List<String> _categories = ['أخرى', 'خضار', 'فواكه', 'مشروبات', 'لحوم'];

  @override
  void initState() {
    super.initState();
    _nameArController = TextEditingController();
    _nameEnController = TextEditingController();
    _priceController = TextEditingController();
    _quantityController = TextEditingController(text: '1');
  }

  @override
  void dispose() {
    _nameArController.dispose();
    _nameEnController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Product'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameArController,
              decoration: const InputDecoration(
                labelText: 'Product Name (Arabic)',
                hintText: 'e.g., تفاح',
                border: OutlineInputBorder(),
              ),
              enabled: !_isLoading,
              autofocus: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nameEnController,
              decoration: const InputDecoration(
                labelText: 'Product Name (English)',
                hintText: 'e.g., Apple',
                border: OutlineInputBorder(),
              ),
              enabled: !_isLoading,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _priceController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Price (YER)',
                      hintText: '0.00',
                      border: OutlineInputBorder(),
                    ),
                    enabled: !_isLoading,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _quantityController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Quantity',
                      hintText: '1',
                      border: OutlineInputBorder(),
                    ),
                    enabled: !_isLoading,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _selectedUnit,
              decoration: const InputDecoration(
                labelText: 'Unit',
                border: OutlineInputBorder(),
              ),
              items: _units.map((unit) => DropdownMenuItem(value: unit, child: Text(unit))).toList(),
              onChanged: _isLoading ? null : (value) => setState(() => _selectedUnit = value ?? 'جم'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: _categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
              onChanged: _isLoading ? null : (value) => setState(() => _selectedCategory = value ?? 'أخرى'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _onAddPressed,
          child: _isLoading ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Add'),
        ),
      ],
    );
  }

  Future<void> _onAddPressed() async {
    final nameAr = _nameArController.text.trim();
    final nameEn = _nameEnController.text.trim();
    final priceStr = _priceController.text.trim();

    if (nameAr.isEmpty || nameEn.isEmpty || priceStr.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    final basePrice = double.tryParse(priceStr);
    if (basePrice == null || basePrice <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid price')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await widget.onAdd(nameAr, nameEn, basePrice, _selectedUnit, _selectedCategory);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
