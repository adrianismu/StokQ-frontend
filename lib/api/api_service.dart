import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/product.dart';
import '../models/api_response.dart';
import '../utils/constants.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  late Dio _dio;

  void initialize() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    // Add interceptor for automatic token attachment
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onResponse: (response, handler) {
          handler.next(response);
        },
        onError: (error, handler) {
          // Handle token expiration
          if (error.response?.statusCode == 401) {
            _clearToken();
          }
          handler.next(error);
        },
      ),
    );
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.tokenKey);
  }

  Future<void> _clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.tokenKey);
    await prefs.remove(AppConstants.userKey);
    await prefs.setBool(AppConstants.isLoggedInKey, false);
  }

  // Authentication endpoints
  Future<ApiResponse<AuthResponse>> register(RegisterRequest request) async {
    try {
      final response = await _dio.post(
        '/auth/register',
        data: request.toJson(),
      );

      if (response.statusCode == 201) {
        final authResponse = AuthResponse.fromJson(response.data);
        await _saveToken(authResponse.token);
        await _saveUser(authResponse.user);
        return ApiResponse.success(
          authResponse,
          message: 'Registration successful',
        );
      } else {
        return ApiResponse.error('Registration failed');
      }
    } on DioException catch (e) {
      return ApiResponse.error(_handleDioError(e));
    } catch (e) {
      return ApiResponse.error('An unexpected error occurred: $e');
    }
  }

  Future<ApiResponse<AuthResponse>> login(LoginRequest request) async {
    try {
      final response = await _dio.post('/auth/login', data: request.toJson());

      if (response.statusCode == 200) {
        final authResponse = AuthResponse.fromJson(response.data);
        await _saveToken(authResponse.token);
        await _saveUser(authResponse.user);
        return ApiResponse.success(authResponse, message: 'Login successful');
      } else {
        return ApiResponse.error('Login failed');
      }
    } on DioException catch (e) {
      return ApiResponse.error(_handleDioError(e));
    } catch (e) {
      return ApiResponse.error('An unexpected error occurred: $e');
    }
  }

  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.tokenKey, token);
    await prefs.setBool(AppConstants.isLoggedInKey, true);
  }

  Future<void> _saveUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.userKey, user.toJson().toString());
  }

  // Product endpoints
  Future<ApiResponse<List<Product>>> getProducts() async {
    try {
      final response = await _dio.get('/products');

      if (response.statusCode == 200) {
        final data = response.data['data'] as List;
        final products = data.map((json) => Product.fromJson(json)).toList();
        return ApiResponse.success(
          products,
          message: 'Products fetched successfully',
        );
      } else {
        return ApiResponse.error('Failed to fetch products');
      }
    } on DioException catch (e) {
      return ApiResponse.error(_handleDioError(e));
    } catch (e) {
      return ApiResponse.error('An unexpected error occurred: $e');
    }
  }

  Future<ApiResponse<Product>> getProduct(int id) async {
    try {
      final response = await _dio.get('/products/$id');

      if (response.statusCode == 200) {
        final product = Product.fromJson(response.data['data']);
        return ApiResponse.success(
          product,
          message: 'Product fetched successfully',
        );
      } else {
        return ApiResponse.error('Failed to fetch product');
      }
    } on DioException catch (e) {
      return ApiResponse.error(_handleDioError(e));
    } catch (e) {
      return ApiResponse.error('An unexpected error occurred: $e');
    }
  }

  Future<ApiResponse<Product>> createProduct(Product product) async {
    try {
      final response = await _dio.post(
        '/products',
        data: product.toCreateJson(),
      );

      if (response.statusCode == 201) {
        final createdProduct = Product.fromJson(response.data['data']);
        return ApiResponse.success(
          createdProduct,
          message: 'Product created successfully',
        );
      } else {
        return ApiResponse.error('Failed to create product');
      }
    } on DioException catch (e) {
      return ApiResponse.error(_handleDioError(e));
    } catch (e) {
      return ApiResponse.error('An unexpected error occurred: $e');
    }
  }

  Future<ApiResponse<Product>> updateProduct(int id, Product product) async {
    try {
      final response = await _dio.put(
        '/products/$id',
        data: product.toUpdateJson(),
      );

      if (response.statusCode == 200) {
        final updatedProduct = Product.fromJson(response.data['data']);
        return ApiResponse.success(
          updatedProduct,
          message: 'Product updated successfully',
        );
      } else {
        return ApiResponse.error('Failed to update product');
      }
    } on DioException catch (e) {
      return ApiResponse.error(_handleDioError(e));
    } catch (e) {
      return ApiResponse.error('An unexpected error occurred: $e');
    }
  }

  Future<ApiResponse<void>> deleteProduct(int id) async {
    try {
      final response = await _dio.delete('/products/$id');

      if (response.statusCode == 200) {
        return ApiResponse.success(
          null,
          message: 'Product deleted successfully',
        );
      } else {
        return ApiResponse.error('Failed to delete product');
      }
    } on DioException catch (e) {
      return ApiResponse.error(_handleDioError(e));
    } catch (e) {
      return ApiResponse.error('An unexpected error occurred: $e');
    }
  }

  // Stock endpoints
  Future<ApiResponse<Product>> stockIn(StockTransactionRequest request) async {
    try {
      final response = await _dio.post('/stock/in', data: request.toJson());

      if (response.statusCode == 200) {
        final product = Product.fromJson(response.data['product']);
        return ApiResponse.success(
          product,
          message: 'Stock added successfully',
        );
      } else {
        return ApiResponse.error('Failed to add stock');
      }
    } on DioException catch (e) {
      return ApiResponse.error(_handleDioError(e));
    } catch (e) {
      return ApiResponse.error('An unexpected error occurred: $e');
    }
  }

  Future<ApiResponse<Product>> stockOut(StockTransactionRequest request) async {
    try {
      final response = await _dio.post('/stock/out', data: request.toJson());

      if (response.statusCode == 200) {
        final product = Product.fromJson(response.data['product']);
        return ApiResponse.success(
          product,
          message: 'Stock reduced successfully',
        );
      } else {
        return ApiResponse.error('Failed to reduce stock');
      }
    } on DioException catch (e) {
      return ApiResponse.error(_handleDioError(e));
    } catch (e) {
      return ApiResponse.error('An unexpected error occurred: $e');
    }
  }

  // Error handling
  String _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timeout. Please check your internet connection.';
      case DioExceptionType.sendTimeout:
        return 'Send timeout. Please try again.';
      case DioExceptionType.receiveTimeout:
        return 'Receive timeout. Please try again.';
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final message =
            e.response?.data?['error'] ?? e.response?.data?['message'];

        switch (statusCode) {
          case 400:
            return message ?? 'Bad request. Please check your input.';
          case 401:
            return 'Unauthorized. Please login again.';
          case 403:
            return 'Forbidden. You don\'t have permission.';
          case 404:
            return 'Not found. The requested resource was not found.';
          case 409:
            return message ?? 'Conflict. Resource already exists.';
          case 500:
            return 'Internal server error. Please try again later.';
          default:
            return message ?? 'Server error occurred.';
        }
      case DioExceptionType.cancel:
        return 'Request was cancelled.';
      case DioExceptionType.unknown:
        return 'Network error. Please check your internet connection.';
      default:
        return 'An unexpected error occurred.';
    }
  }
}
