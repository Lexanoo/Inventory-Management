import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/inventory_provider.dart';
import '../../models/product_model.dart';
import '../products/products_list_screen.dart';
import 'forecast_charts_screen.dart';

class ForecastingScreen extends StatefulWidget {
  const ForecastingScreen({super.key});

  @override
  State<ForecastingScreen> createState() => _ForecastingScreenState();
}

class _ForecastingScreenState extends State<ForecastingScreen> {
  ProductModel? _selectedProduct;
  Map<String, dynamic>? _forecastData;
  bool _isLoading = false;

  Future<void> _loadForecast() async {
    if (_selectedProduct == null) return;

    setState(() => _isLoading = true);

    final inventoryProvider =
        Provider.of<InventoryProvider>(context, listen: false);
    final data = await inventoryProvider.getForecastData(_selectedProduct!.id!);

    setState(() {
      _forecastData = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales Forecasting'),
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
                      _forecastData = null;
                    });
                    _loadForecast();
                  }
                },
              ),
            ),
            const SizedBox(height: 16),

            if (_selectedProduct != null && _isLoading)
              const Center(child: CircularProgressIndicator()),

            if (_selectedProduct != null &&
                _forecastData != null &&
                !_isLoading) ...[
              // Forecast Statistics
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Forecast Analysis',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      _ForecastStatCard(
                        label: 'Average Daily Sales',
                        value: _forecastData!['averageDailySales']
                            .toStringAsFixed(2),
                        icon: Icons.trending_up,
                        color: Colors.blue,
                      ),
                      const SizedBox(height: 12),
                      _ForecastStatCard(
                        label: 'Projected Stock Days',
                        value: _forecastData!['projectedStockDays']
                            .toStringAsFixed(1),
                        icon: Icons.calendar_today,
                        color: Colors.orange,
                      ),
                      const SizedBox(height: 12),
                      _ForecastStatCard(
                        label: 'Recommended Reorder',
                        value: _forecastData!['recommendedReorder'].toString(),
                        icon: Icons.shopping_cart,
                        color: Colors.green,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Sales Chart
              if (_forecastData!['salesData'] != null &&
                  (_forecastData!['salesData'] as List).isNotEmpty)
              // Recommendations
              const SizedBox(height: 16),
              Card(
                color: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF1E1E1E)
                    : Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.lightbulb,
                              color: Theme.of(context).colorScheme.primary),
                          const SizedBox(width: 8),
                          Text(
                            'Recommendations',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_forecastData!['projectedStockDays'] < 7)
                        const _RecommendationItem(
                          icon: Icons.warning,
                          color: Colors.red,
                          text:
                              '⚠️ Low stock! Reorder soon to avoid stockout.',
                        ),
                      if (_forecastData!['projectedStockDays'] >= 7 &&
                          _forecastData!['projectedStockDays'] < 30)
                        const _RecommendationItem(
                          icon: Icons.info,
                          color: Colors.orange,
                          text:
                              'Consider reordering within the next few weeks.',
                        ),
                      _RecommendationItem(
                        icon: Icons.shopping_cart,
                        color: Colors.green,
                        text:
                            'Recommended order quantity: ${_forecastData!['recommendedReorder']} units',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // View Charts Button
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ForecastChartsScreen(
                        product: _selectedProduct!,
                        forecastData: _forecastData!,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.show_chart),
                label: const Text('View Detailed Charts'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  backgroundColor: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],

            if (_selectedProduct == null)
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.trending_up,
                      size: 64,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Select a product to view forecasting',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ForecastStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _ForecastStatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              Text(
                value,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RecommendationItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _RecommendationItem({
    required this.icon,
    required this.color,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

