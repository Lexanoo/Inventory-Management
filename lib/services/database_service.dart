import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../models/product_model.dart';
import '../models/transaction_model.dart';
import '../models/supplier_model.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  FirebaseDatabase? _database;

  DatabaseService._init();

  FirebaseDatabase get database => _database ?? FirebaseDatabase.instance;

  FirebaseDatabase get _db => _database ?? FirebaseDatabase.instance;

  Future<void> initDatabase() async {
    _database = FirebaseDatabase.instance;
    // Enable offline persistence where supported (may throw on web).
    try {
      _database!.setPersistenceEnabled(true);
    } catch (e) {
      // ignore: avoid_print
      print('RTDB persistence not supported: $e');
    }
  }

  // ==================== USERS ====================
  Future<bool> createUser(UserModel user) async {
    try {
      debugPrint('DatabaseService: Creating user ${user.email}...');
      await _db.ref('users/${user.id}').set(user.toMap()).timeout(const Duration(seconds: 10));
      debugPrint('DatabaseService: User ${user.email} created successfully.');
      return true;
    } catch (e) {
      debugPrint('Error creating user: $e');
      return false;
    }
  }

  Future<UserModel?> getUserById(int id) async {
    try {
      final snapshot = await _db.ref('users/$id').get();
      if (snapshot.exists) {
        return UserModel.fromMap(Map<String, dynamic>.from(snapshot.value as Map));
      }
      return null;
    } catch (e) {
      print('Error getting user: $e');
      return null;
    }
  }

  Future<UserModel?> getUserByEmail(String email) async {
    try {
      final snapshot = await _db.ref('users').get();
      if (snapshot.exists) {
        for (var child in snapshot.children) {
          final user = UserModel.fromMap(Map<String, dynamic>.from(child.value as Map));
          if (user.email == email) {
            return user;
          }
        }
      }
      return null;
    } catch (e) {
      print('Error getting user by email: $e');
      return null;
    }
  }

  Future<List<UserModel>> getAllUsers() async {
    try {
      final snapshot = await _db.ref('users').get();
      final users = <UserModel>[];
      if (snapshot.exists) {
        for (var child in snapshot.children) {
          users.add(UserModel.fromMap(Map<String, dynamic>.from(child.value as Map)));
        }
      }
      return users;
    } catch (e) {
      print('Error getting users: $e');
      return [];
    }
  }

  Future<bool> updateUser(UserModel user) async {
    try {
      await _db.ref('users/${user.id}').update(user.toMap());
      return true;
    } catch (e) {
      print('Error updating user: $e');
      return false;
    }
  }

  Future<bool> deleteUser(int id) async {
    try {
      await _db.ref('users/$id').remove();
      return true;
    } catch (e) {
      print('Error deleting user: $e');
      return false;
    }
  }

  // ==================== PRODUCTS ====================
  Future<bool> addProduct(ProductModel product) async {
    try {
      final id = _db.ref('products').push().key;
      final productWithId = product.copyWith(id: int.parse(id?.hashCode.toString() ?? '0'));
      await _db.ref('products/$id').set(productWithId.toMap());
      return true;
    } catch (e) {
      print('Error adding product: $e');
      return false;
    }
  }

  Future<ProductModel?> getProductById(int id) async {
    try {
      final snapshot = await _db.ref('products').get();
      if (snapshot.exists) {
        for (var child in snapshot.children) {
          final product = ProductModel.fromMap(Map<String, dynamic>.from(child.value as Map));
          if (product.id == id) {
            return product;
          }
        }
      }
      return null;
    } catch (e) {
      print('Error getting product: $e');
      return null;
    }
  }

  Future<List<ProductModel>> getAllProducts() async {
    try {
      debugPrint('DatabaseService: Fetching all products...');
      final snapshot = await _db.ref('products').get().timeout(const Duration(seconds: 10));
      final products = <ProductModel>[];
      if (snapshot.exists) {
        for (var child in snapshot.children) {
          products.add(ProductModel.fromMap(Map<String, dynamic>.from(child.value as Map)));
        }
      }
      debugPrint('DatabaseService: Fetched ${products.length} products.');
      return products;
    } catch (e) {
      debugPrint('Error getting products: $e');
      return [];
    }
  }

  Future<ProductModel?> getProductByBarcode(String barcode) async {
    try {
      final snapshot = await _db.ref('products').get();
      if (snapshot.exists) {
        for (var child in snapshot.children) {
          final product = ProductModel.fromMap(Map<String, dynamic>.from(child.value as Map));
          if (product.barcode == barcode) {
            return product;
          }
        }
      }
      return null;
    } catch (e) {
      print('Error getting product by barcode: $e');
      return null;
    }
  }

  Future<bool> updateProduct(ProductModel product) async {
    try {
      final snapshot = await _db.ref('products').get();
      if (snapshot.exists) {
        for (var child in snapshot.children) {
          final p = ProductModel.fromMap(Map<String, dynamic>.from(child.value as Map));
          if (p.id == product.id) {
            await _db.ref('products/${child.key}').update(product.toMap());
            return true;
          }
        }
      }
      return false;
    } catch (e) {
      print('Error updating product: $e');
      return false;
    }
  }

  Future<bool> deleteProduct(int id) async {
    try {
      final snapshot = await _db.ref('products').get();
      if (snapshot.exists) {
        for (var child in snapshot.children) {
          final p = ProductModel.fromMap(Map<String, dynamic>.from(child.value as Map));
          if (p.id == id) {
            await _db.ref('products/${child.key}').remove();
            return true;
          }
        }
      }
      return false;
    } catch (e) {
      print('Error deleting product: $e');
      return false;
    }
  }

  // ==================== TRANSACTIONS ====================
  Future<bool> addTransaction(TransactionModel transaction) async {
    try {
      await _db.ref('transactions').push().set(transaction.toMap());
      return true;
    } catch (e) {
      print('Error adding transaction: $e');
      return false;
    }
  }

  Future<List<TransactionModel>> getTransactionsByProductId(int productId) async {
    try {
      final snapshot = await _db.ref('transactions').get();
      final transactions = <TransactionModel>[];
      if (snapshot.exists) {
        for (var child in snapshot.children) {
          final transaction = TransactionModel.fromMap(Map<String, dynamic>.from(child.value as Map));
          if (transaction.productId == productId) {
            transactions.add(transaction);
          }
        }
      }
      return transactions;
    } catch (e) {
      print('Error getting transactions: $e');
      return [];
    }
  }

  Future<List<TransactionModel>> getAllTransactions() async {
    try {
      final snapshot = await _db.ref('transactions').get();
      final transactions = <TransactionModel>[];
      if (snapshot.exists) {
        for (var child in snapshot.children) {
          transactions.add(TransactionModel.fromMap(Map<String, dynamic>.from(child.value as Map)));
        }
      }
      // Sort by date descending
      transactions.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return transactions;
    } catch (e) {
      print('Error getting all transactions: $e');
      return [];
    }
  }

  Future<bool> deleteTransaction(String id) async {
    try {
      await _db.ref('transactions/$id').remove();
      return true;
    } catch (e) {
      print('Error deleting transaction: $e');
      return false;
    }
  }

  // ==================== SUPPLIERS ====================
  Future<bool> addSupplier(SupplierModel supplier) async {
    try {
      await _db.ref('suppliers').push().set(supplier.toMap());
      return true;
    } catch (e) {
      print('Error adding supplier: $e');
      return false;
    }
  }

  Future<SupplierModel?> getSupplierById(int id) async {
    try {
      final snapshot = await _db.ref('suppliers').get();
      if (snapshot.exists) {
        for (var child in snapshot.children) {
          final supplier = SupplierModel.fromMap(Map<String, dynamic>.from(child.value as Map));
          if (supplier.id == id) {
            return supplier;
          }
        }
      }
      return null;
    } catch (e) {
      print('Error getting supplier: $e');
      return null;
    }
  }

  Future<List<SupplierModel>> getAllSuppliers() async {
    try {
      debugPrint('DatabaseService: Fetching all suppliers...');
      final snapshot = await _db.ref('suppliers').get().timeout(const Duration(seconds: 10));
      final suppliers = <SupplierModel>[];
      if (snapshot.exists) {
        for (var child in snapshot.children) {
          suppliers.add(SupplierModel.fromMap(Map<String, dynamic>.from(child.value as Map)));
        }
      }
      debugPrint('DatabaseService: Fetched ${suppliers.length} suppliers.');
      return suppliers;
    } catch (e) {
      debugPrint('Error getting suppliers: $e');
      return [];
    }
  }

  Future<bool> updateSupplier(SupplierModel supplier) async {
    try {
      final snapshot = await _db.ref('suppliers').get();
      if (snapshot.exists) {
        for (var child in snapshot.children) {
          final s = SupplierModel.fromMap(Map<String, dynamic>.from(child.value as Map));
          if (s.id == supplier.id) {
            await _db.ref('suppliers/${child.key}').update(supplier.toMap());
            return true;
          }
        }
      }
      return false;
    } catch (e) {
      print('Error updating supplier: $e');
      return false;
    }
  }

  Future<bool> deleteSupplier(int id) async {
    try {
      final snapshot = await _db.ref('suppliers').get();
      if (snapshot.exists) {
        for (var child in snapshot.children) {
          final s = SupplierModel.fromMap(Map<String, dynamic>.from(child.value as Map));
          if (s.id == id) {
            await _db.ref('suppliers/${child.key}').remove();
            return true;
          }
        }
      }
      return false;
    } catch (e) {
      print('Error deleting supplier: $e');
      return false;
    }
  }

  // ==================== PRODUCT-SUPPLIER MAPPING ====================
  Future<bool> linkProductToSupplier(int productId, int supplierId, double unitCost) async {
    try {
      await _db.ref('productSuppliers/$productId/$supplierId').set({
        'unit_cost': unitCost,
        'linked_at': DateTime.now().toIso8601String(),
      });
      return true;
    } catch (e) {
      print('Error linking product to supplier: $e');
      return false;
    }
  }

  Future<List<SupplierModel>> getSuppliersForProduct(int productId) async {
    try {
      final snapshot = await _db.ref('productSuppliers/$productId').get();
      final suppliers = <SupplierModel>[];
      if (snapshot.exists) {
        for (var child in snapshot.children) {
          final supplierId = int.parse(child.key ?? '0');
          final supplier = await getSupplierById(supplierId);
          if (supplier != null) {
            suppliers.add(supplier);
          }
        }
      }
      return suppliers;
    } catch (e) {
      print('Error getting suppliers for product: $e');
      return [];
    }
  }

  Future<bool> unlinkProductFromSupplier(int productId, int supplierId) async {
    try {
      await _db.ref('productSuppliers/$productId/$supplierId').remove();
      return true;
    } catch (e) {
      print('Error unlinking product from supplier: $e');
      return false;
    }
  }

  // ==================== REAL-TIME LISTENERS ====================
  void listenToProducts(Function(List<ProductModel>) onDataChange) {
    _db.ref('products').onValue.listen((event) {
      final products = <ProductModel>[];
      if (event.snapshot.exists) {
        for (var child in event.snapshot.children) {
          products.add(ProductModel.fromMap(Map<String, dynamic>.from(child.value as Map)));
        }
      }
      onDataChange(products);
    });
  }

  void listenToTransactions(Function(List<TransactionModel>) onDataChange) {
    _db.ref('transactions').onValue.listen((event) {
      final transactions = <TransactionModel>[];
      if (event.snapshot.exists) {
        for (var child in event.snapshot.children) {
          transactions.add(TransactionModel.fromMap(Map<String, dynamic>.from(child.value as Map)));
        }
      }
      // Sort by date descending
      transactions.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      onDataChange(transactions);
    });
  }

  void listenToSuppliers(Function(List<SupplierModel>) onDataChange) {
    _db.ref('suppliers').onValue.listen((event) {
      final suppliers = <SupplierModel>[];
      if (event.snapshot.exists) {
        for (var child in event.snapshot.children) {
          suppliers.add(SupplierModel.fromMap(Map<String, dynamic>.from(child.value as Map)));
        }
      }
      onDataChange(suppliers);
    });
  }

  // ==================== CONVENIENCE ALIASES FOR PROVIDERS ====================
  Future<bool> createProduct(ProductModel product) => addProduct(product);
  Future<bool> createTransaction(TransactionModel transaction) => addTransaction(transaction);
  Future<bool> createSupplier(SupplierModel supplier) => addSupplier(supplier);
  Future<List<TransactionModel>> getTransactions() => getAllTransactions();
}

