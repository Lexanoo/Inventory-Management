import 'package:flutter/foundation.dart';
import '../models/product_model.dart';
import '../models/transaction_model.dart';
import '../models/supplier_model.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';

class InventoryProvider with ChangeNotifier {
  List<ProductModel> _products = [];
  List<TransactionModel> _transactions = [];
  List<SupplierModel> _suppliers = [];
  bool _isLoading = false;

  List<ProductModel> get products => _products;
  List<TransactionModel> get transactions => _transactions;
  List<SupplierModel> get suppliers => _suppliers;
  bool get isLoading => _isLoading;

  List<ProductModel> get lowStockProducts {
    return _products.where((p) => p.isLowStock).toList();
  }

  Future<void> loadProducts() async {
    _isLoading = true;
    notifyListeners();
    try {
      _products = await DatabaseService.instance.getAllProducts();
      _checkLowStock();
    } catch (e) {
      debugPrint('Error loading products: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadTransactions() async {
    try {
      _transactions = await DatabaseService.instance.getTransactions();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading transactions: $e');
    }
  }

  Future<void> loadSuppliers() async {
    try {
      _suppliers = await DatabaseService.instance.getAllSuppliers();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading suppliers: $e');
    }
  }

  Future<bool> addProduct(ProductModel product) async {
    try {
      await DatabaseService.instance.createProduct(product);
      await loadProducts();
      return true;
    } catch (e) {
      debugPrint('Error adding product: $e');
      return false;
    }
  }

  Future<bool> updateProduct(ProductModel product) async {
    try {
      await DatabaseService.instance.updateProduct(product);
      await loadProducts();
      return true;
    } catch (e) {
      debugPrint('Error updating product: $e');
      return false;
    }
  }

  Future<bool> deleteProduct(int id) async {
    try {
      await DatabaseService.instance.deleteProduct(id);
      await loadProducts();
      return true;
    } catch (e) {
      debugPrint('Error deleting product: $e');
      return false;
    }
  }

  Future<bool> recordTransaction(TransactionModel transaction) async {
    try {
      await DatabaseService.instance.createTransaction(transaction);
      await loadProducts();
      await loadTransactions();
      _checkLowStock();
      _checkAutoReorder(transaction.productId);
      return true;
    } catch (e) {
      debugPrint('Error recording transaction: $e');
      return false;
    }
  }

  Future<bool> addSupplier(SupplierModel supplier) async {
    try {
      await DatabaseService.instance.createSupplier(supplier);
      await loadSuppliers();
      return true;
    } catch (e) {
      debugPrint('Error adding supplier: $e');
      return false;
    }
  }

  Future<bool> updateSupplier(SupplierModel supplier) async {
    try {
      await DatabaseService.instance.updateSupplier(supplier);
      await loadSuppliers();
      return true;
    } catch (e) {
      debugPrint('Error updating supplier: $e');
      return false;
    }
  }

  Future<bool> deleteSupplier(int id) async {
    try {
      await DatabaseService.instance.deleteSupplier(id);
      await loadSuppliers();
      return true;
    } catch (e) {
      debugPrint('Error deleting supplier: $e');
      return false;
    }
  }

  void _checkLowStock() {
    for (var product in lowStockProducts) {
      NotificationService.instance.showLowStockNotification(
        productName: product.name,
        currentStock: product.currentStock,
        minStock: product.minStockLevel,
      );
    }
  }

  Future<void> _checkAutoReorder(int productId) async {
    final product = _products.firstWhere(
      (p) => p.id == productId,
      orElse: () => throw Exception('Product not found'),
    );

    if (product.isLowStock) {
      final suppliers = await DatabaseService.instance
          .getSuppliersForProduct(productId);
      
      for (var supplier in suppliers) {
        if (supplier.autoReorderEnabled) {
          // Simulate auto-reorder
          final reorderQuantity = supplier.reorderThreshold ?? 50;
          
          // Create purchase transaction
          final transaction = TransactionModel(
            productId: productId,
            productName: product.name,
            type: 'purchase',
            quantity: reorderQuantity,
            unitPrice: product.price * 0.8, // Assume 20% discount from supplier
            totalAmount: product.price * 0.8 * reorderQuantity,
            notes: 'Auto-reorder from ${supplier.name}',
          );

          await recordTransaction(transaction);

          NotificationService.instance.showReorderNotification(
            productName: product.name,
            supplierName: supplier.name,
          );
        }
      }
    }
  }

  // Forecasting methods
  Future<Map<String, dynamic>> getForecastData(int productId) async {
    final allTransactions = await DatabaseService.instance.getAllTransactions();
    
    // Filter for the specific product and last 90 days
    final productTransactions = allTransactions
        .where((t) => t.productId == productId && 
                     t.createdAt.isAfter(DateTime.now().subtract(const Duration(days: 90))))
        .toList();

    if (productTransactions.isEmpty) {
      return {
        'averageDailySales': 0.0,
        'projectedStockDays': 0,
        'recommendedReorder': 0,
        'salesData': [],
      };
    }

    // Calculate average daily sales
    final sales = productTransactions
        .where((t) => t.type == 'sale')
        .map((t) => t.quantity)
        .toList();

    final totalSales = sales.fold(0, (sum, qty) => sum + qty);
    const days = 90;
    final averageDailySales = totalSales / days;

    // Get current stock
    final product = _products.firstWhere((p) => p.id == productId);
    final projectedStockDays = product.currentStock / averageDailySales;

    // Recommended reorder quantity (30 days supply)
    final recommendedReorder = (averageDailySales * 30).ceil();

    return {
      'averageDailySales': averageDailySales,
      'projectedStockDays': projectedStockDays,
      'recommendedReorder': recommendedReorder,
      'salesData': sales,
    };
  }
}

