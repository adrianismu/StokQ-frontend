import 'package:flutter/foundation.dart';
import '../api/api_service.dart';
import '../models/product.dart';
import '../models/api_response.dart';

enum ProductState { initial, loading, loaded, error }

class ProductProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  ProductState _state = ProductState.initial;
  List<Product> _products = [];
  Product? _selectedProduct;
  String _errorMessage = '';
  bool _isLoading = false;

  // Getters
  ProductState get state => _state;
  List<Product> get products => List.unmodifiable(_products);
  Product? get selectedProduct => _selectedProduct;
  String get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  int get totalProducts => _products.length;

  // Get total stock value
  double get totalStockValue {
    return _products.fold(
      0.0,
      (sum, product) => sum + (product.stock * product.price),
    );
  }

  // Get low stock products (stock <= 5)
  List<Product> get lowStockProducts {
    return _products.where((product) => product.stock <= 5).toList();
  }

  // Fetch all products
  Future<void> fetchProducts() async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _apiService.getProducts();

      if (response.success && response.data != null) {
        _products = response.data!;
        _state = ProductState.loaded;
      } else {
        _setError(response.error ?? 'Failed to fetch products');
      }
    } catch (e) {
      _setError('An unexpected error occurred while fetching products');
    } finally {
      _setLoading(false);
    }
  }

  // Get single product
  Future<void> fetchProduct(int id) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _apiService.getProduct(id);

      if (response.success && response.data != null) {
        _selectedProduct = response.data!;
        notifyListeners();
      } else {
        _setError(response.error ?? 'Failed to fetch product');
      }
    } catch (e) {
      _setError('An unexpected error occurred while fetching product');
    } finally {
      _setLoading(false);
    }
  }

  // Add new product
  Future<bool> addProduct(Product product) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _apiService.createProduct(product);

      if (response.success && response.data != null) {
        _products.add(response.data!);
        _state = ProductState.loaded;
        notifyListeners();
        return true;
      } else {
        _setError(response.error ?? 'Failed to create product');
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred while creating product');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update existing product
  Future<bool> updateProduct(int id, Product product) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _apiService.updateProduct(id, product);

      if (response.success && response.data != null) {
        final index = _products.indexWhere((p) => p.id == id);
        if (index != -1) {
          _products[index] = response.data!;
          notifyListeners();
        }
        return true;
      } else {
        _setError(response.error ?? 'Failed to update product');
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred while updating product');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Delete product
  Future<bool> deleteProduct(int id) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _apiService.deleteProduct(id);

      if (response.success) {
        _products.removeWhere((product) => product.id == id);
        notifyListeners();
        return true;
      } else {
        _setError(response.error ?? 'Failed to delete product');
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred while deleting product');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Stock in - add stock
  Future<bool> stockIn(int productId, int quantity) async {
    _setLoading(true);
    _clearError();

    try {
      final request = StockTransactionRequest(
        productId: productId,
        quantity: quantity,
      );

      final response = await _apiService.stockIn(request);

      if (response.success && response.data != null) {
        final index = _products.indexWhere((p) => p.id == productId);
        if (index != -1) {
          _products[index] = response.data!;
          notifyListeners();
        }
        return true;
      } else {
        _setError(response.error ?? 'Failed to add stock');
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred while adding stock');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Stock out - reduce stock
  Future<bool> stockOut(int productId, int quantity) async {
    _setLoading(true);
    _clearError();

    try {
      final request = StockTransactionRequest(
        productId: productId,
        quantity: quantity,
      );

      final response = await _apiService.stockOut(request);

      if (response.success && response.data != null) {
        final index = _products.indexWhere((p) => p.id == productId);
        if (index != -1) {
          _products[index] = response.data!;
          notifyListeners();
        }
        return true;
      } else {
        _setError(response.error ?? 'Failed to reduce stock');
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred while reducing stock');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Search products by name or SKU
  List<Product> searchProducts(String query) {
    if (query.isEmpty) return _products;

    final lowercaseQuery = query.toLowerCase();
    return _products.where((product) {
      return product.name.toLowerCase().contains(lowercaseQuery) ||
          product.sku.toLowerCase().contains(lowercaseQuery);
    }).toList();
  }

  // Filter products by stock level
  List<Product> filterByStockLevel(int minStock, int maxStock) {
    return _products.where((product) {
      return product.stock >= minStock && product.stock <= maxStock;
    }).toList();
  }

  // Sort products
  void sortProducts(ProductSortOption sortOption) {
    switch (sortOption) {
      case ProductSortOption.nameAsc:
        _products.sort((a, b) => a.name.compareTo(b.name));
        break;
      case ProductSortOption.nameDesc:
        _products.sort((a, b) => b.name.compareTo(a.name));
        break;
      case ProductSortOption.stockAsc:
        _products.sort((a, b) => a.stock.compareTo(b.stock));
        break;
      case ProductSortOption.stockDesc:
        _products.sort((a, b) => b.stock.compareTo(a.stock));
        break;
      case ProductSortOption.priceAsc:
        _products.sort((a, b) => a.price.compareTo(b.price));
        break;
      case ProductSortOption.priceDesc:
        _products.sort((a, b) => b.price.compareTo(a.price));
        break;
    }
    notifyListeners();
  }

  // Helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    _state = ProductState.error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = '';
    if (_state == ProductState.error) {
      _state = _products.isNotEmpty
          ? ProductState.loaded
          : ProductState.initial;
    }
  }

  void clearError() {
    _clearError();
    notifyListeners();
  }

  void clearSelectedProduct() {
    _selectedProduct = null;
    notifyListeners();
  }
}

enum ProductSortOption {
  nameAsc,
  nameDesc,
  stockAsc,
  stockDesc,
  priceAsc,
  priceDesc,
}
