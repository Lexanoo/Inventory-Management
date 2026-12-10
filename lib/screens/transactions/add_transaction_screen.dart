import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/product_model.dart';
import '../../models/transaction_model.dart';
import '../../providers/inventory_provider.dart';
import '../products/products_list_screen.dart';

class AddTransactionScreen extends StatefulWidget {
  final ProductModel? product;
  final String? type;

  const AddTransactionScreen({super.key, this.product, this.type});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  ProductModel? _selectedProduct;
  String _selectedType = 'sale';
  final _quantityController = TextEditingController();
  final _unitPriceController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedProduct = widget.product;
    _selectedType = widget.type ?? 'sale';
    if (_selectedProduct != null) {
      _unitPriceController.text = _selectedProduct!.price.toString();
    }
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _unitPriceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveTransaction() async {
    if (_selectedProduct == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a product')),
      );
      return;
    }

    final quantity = int.tryParse(_quantityController.text);
    if (quantity == null || quantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid quantity')),
      );
      return;
    }

    final unitPrice = double.tryParse(_unitPriceController.text);
    if (unitPrice == null || unitPrice <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid price')),
      );
      return;
    }

    // Check if sale would result in negative stock
    if (_selectedType == 'sale' && _selectedProduct!.currentStock < quantity) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Insufficient Stock'),
          content: Text(
            'Current stock: ${_selectedProduct!.currentStock}\n'
            'Requested: $quantity\n\n'
            'This will result in negative stock. Continue?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Continue'),
            ),
          ],
        ),
      );
      if (confirm != true) return;
    }

    final transaction = TransactionModel(
      productId: _selectedProduct!.id!,
      productName: _selectedProduct!.name,
      type: _selectedType,
      quantity: quantity,
      unitPrice: unitPrice,
      totalAmount: unitPrice * quantity,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    );

    final inventoryProvider =
        Provider.of<InventoryProvider>(context, listen: false);
    final success = await inventoryProvider.recordTransaction(transaction);

    if (success && mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transaction recorded successfully')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Transaction'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Product Selection
            Card(
              child: ListTile(
                leading: const Icon(Icons.inventory_2),
                title: Text(
                  _selectedProduct?.name ?? 'Select Product',
                  style: TextStyle(
                    fontWeight: _selectedProduct != null
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
                subtitle: _selectedProduct != null
                    ? Text('Stock: ${_selectedProduct!.currentStock}')
                    : const Text('Tap to select a product'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () async {
                  final product = await Navigator.of(context).push<ProductModel>(
                    MaterialPageRoute(
                      builder: (_) => const ProductsListScreen(),
                    ),
                  );
                  if (product != null) {
                    setState(() {
                      _selectedProduct = product;
                      _unitPriceController.text = product.price.toString();
                    });
                  }
                },
              ),
            ),
            const SizedBox(height: 16),

            // Transaction Type
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'sale', label: Text('Sale')),
                ButtonSegment(value: 'purchase', label: Text('Purchase')),
              ],
              selected: {_selectedType},
              onSelectionChanged: (Set<String> selection) {
                setState(() => _selectedType = selection.first);
              },
            ),
            const SizedBox(height: 16),

            // Quantity
            TextField(
              controller: _quantityController,
              decoration: const InputDecoration(
                labelText: 'Quantity *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.numbers),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),

            // Unit Price
            TextField(
              controller: _unitPriceController,
              decoration: const InputDecoration(
                labelText: 'Unit Price *',
                prefixText: '₱ ',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.attach_money),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),

            // Total Amount (calculated)
            if (_quantityController.text.isNotEmpty &&
                _unitPriceController.text.isNotEmpty)
              Card(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Amount:',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        '₱${((double.tryParse(_quantityController.text) ?? 0) * (double.tryParse(_unitPriceController.text) ?? 0)).toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),

            // Notes
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (Optional)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.note),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),

            // Save Button
            ElevatedButton(
              onPressed: _saveTransaction,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Record Transaction'),
            ),
          ],
        ),
      ),
    );
  }
}

