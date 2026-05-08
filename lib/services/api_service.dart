import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user.dart';
import '../models/order.dart';
import '../models/quotation.dart';
import '../models/invoice.dart';
import '../models/receipt.dart';

class ApiService {
  // YOUR COMPUTER'S IP ADDRESS - UPDATE THIS
  static const String baseUrl = 'http://192.168.190.1:44317/api';

  final Dio _dio = Dio();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  ApiService() {
    _dio.options.baseUrl = baseUrl;
    _dio.options.headers['Content-Type'] = 'application/json';
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 30);

    // Add logging interceptor for debugging
    _dio.interceptors.add(LogInterceptor(
      request: true,
      requestHeader: true,
      requestBody: true,
      responseHeader: true,
      responseBody: true,
      logPrint: (obj) => print(obj.toString()),
    ));
  }

  // ========== AUTH METHODS (REAL API) ==========

  Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    try {
      final response = await _dio.post('/auth/register', data: userData);

      if (response.data['success']) {
        await _storage.write(key: 'auth_token', value: response.data['token']);
        return {
          'success': true,
          'data': response.data['data'],
          'token': response.data['token']
        };
      }
      return {'success': false, 'error': response.data['message']};
    } on DioError catch (e) {
      return {'success': false, 'error': _handleError(e)};
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _dio.post('/auth/login', data: {
        'Email': email,
        'Password': password,
      });

      if (response.data['success']) {
        await _storage.write(key: 'auth_token', value: response.data['token']);
        return {
          'success': true,
          'data': response.data['data'],
          'token': response.data['token']
        };
      }
      return {'success': false, 'error': response.data['message']};
    } on DioError catch (e) {
      return {'success': false, 'error': _handleError(e)};
    }
  }

  Future<void> logout() async {
    await _storage.delete(key: 'auth_token');
  }

  Future<bool> isLoggedIn() async {
    String? token = await _storage.read(key: 'auth_token');
    return token != null;
  }

  Future<String?> getToken() async {
    return await _storage.read(key: 'auth_token');
  }

  Future<String?> getUserEmail() async {
    // You can get this from your stored user data
    return 'user@clearance.com'; // Placeholder - implement based on your storage
  }

  Future<String?> getUserRole() async {
    final email = await getUserEmail();
    if (email == 'admin@clearance.com') {
      return 'Admin';
    }
    return 'User';
  }

  // ========== DASHBOARD METHODS ==========

  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final token = await _storage.read(key: 'auth_token');
      final response = await _dio.get(
        '/dashboard/stats',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.data['success']) {
        return response.data['data'];
      }
      return _getDefaultStats();
    } catch (e) {
      print('Error getting stats: $e');
      return _getDefaultStats();
    }
  }

  Map<String, dynamic> _getDefaultStats() {
    return {
      'totalOrders': 0,
      'pendingOrders': 0,
      'totalQuotations': 0,
      'totalInvoices': 0,
      'totalRevenue': 0,
      'overdueInvoices': 0,
      'pendingUsers': 0,
    };
  }

  Future<Map<String, dynamic>> getUserStats() async {
    try {
      final token = await _storage.read(key: 'auth_token');
      final response = await _dio.get(
        '/user/stats',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.data['success']) {
        return response.data['data'];
      }
      return {
        'userOrders': 0,
        'userQuotations': 0,
        'userInvoices': 0,
        'userPending': 0,
      };
    } catch (e) {
      return {
        'userOrders': 0,
        'userQuotations': 0,
        'userInvoices': 0,
        'userPending': 0,
      };
    }
  }

  // ========== ORDERS METHODS (REAL API) ==========

  Future<List<Order>> getOrders() async {
    try {
      final token = await _storage.read(key: 'auth_token');
      final response = await _dio.get(
        '/orders',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.data['success']) {
        final List data = response.data['data'];
        return data.map((json) => Order.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error getting orders: $e');
      return [];
    }
  }

  Future<Order?> getOrder(int id) async {
    try {
      final token = await _storage.read(key: 'auth_token');
      final response = await _dio.get(
        '/orders/$id',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.data['success']) {
        return Order.fromJson(response.data['data']);
      }
      return null;
    } catch (e) {
      print('Error getting order: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>> createOrder(
      Map<String, dynamic> orderData) async {
    try {
      final token = await _storage.read(key: 'auth_token');
      final response = await _dio.post(
        '/orders',
        data: orderData,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return {
        'success': response.data['success'],
        'data': response.data['data']
      };
    } on DioError catch (e) {
      return {'success': false, 'error': _handleError(e)};
    }
  }

  Future<Map<String, dynamic>> updateOrderStatus(
      int orderId, String status) async {
    try {
      final token = await _storage.read(key: 'auth_token');
      final response = await _dio.patch(
        '/orders/$orderId/status',
        data: {'Status': status},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return {'success': response.data['success']};
    } on DioError catch (e) {
      return {'success': false, 'error': _handleError(e)};
    }
  }

  // ========== QUOTATIONS METHODS (REAL API) ==========

  Future<List<Quotation>> getQuotations() async {
    try {
      final token = await _storage.read(key: 'auth_token');
      final response = await _dio.get(
        '/quotations',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.data['success']) {
        final List data = response.data['data'];
        return data.map((json) => Quotation.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error getting quotations: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> createQuotation(
      Map<String, dynamic> data) async {
    try {
      final token = await _storage.read(key: 'auth_token');
      final response = await _dio.post(
        '/quotations',
        data: data,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return {
        'success': response.data['success'],
        'data': response.data['data']
      };
    } on DioError catch (e) {
      return {'success': false, 'error': _handleError(e)};
    }
  }

  // ========== INVOICES METHODS (REAL API) ==========

  Future<List<Invoice>> getInvoices() async {
    try {
      final token = await _storage.read(key: 'auth_token');
      final response = await _dio.get(
        '/invoices',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.data['success']) {
        final List data = response.data['data'];
        return data.map((json) => Invoice.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error getting invoices: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> createInvoice(Map<String, dynamic> data) async {
    try {
      final token = await _storage.read(key: 'auth_token');
      final response = await _dio.post(
        '/invoices',
        data: data,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return {
        'success': response.data['success'],
        'data': response.data['data']
      };
    } on DioError catch (e) {
      return {'success': false, 'error': _handleError(e)};
    }
  }

  // ========== RECEIPTS METHODS (REAL API) ==========

  Future<List<Receipt>> getReceipts([int? invoiceId]) async {
    try {
      final token = await _storage.read(key: 'auth_token');
      String url =
          invoiceId != null ? '/receipts/invoice/$invoiceId' : '/receipts';
      final response = await _dio.get(
        url,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.data['success']) {
        final List data = response.data['data'];
        return data.map((json) => Receipt.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error getting receipts: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> createReceipt(Map<String, dynamic> data) async {
    try {
      final token = await _storage.read(key: 'auth_token');
      final response = await _dio.post(
        '/receipts',
        data: data,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return {
        'success': response.data['success'],
        'data': response.data['data']
      };
    } on DioError catch (e) {
      return {'success': false, 'error': _handleError(e)};
    }
  }

  // ========== USER MANAGEMENT (REAL API) ==========

  Future<List<User>> getPendingUsers() async {
    try {
      final token = await _storage.read(key: 'auth_token');
      final response = await _dio.get(
        '/admin/users/pending',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.data['success']) {
        final List data = response.data['data'];
        return data.map((json) => User.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error getting pending users: $e');
      return [];
    }
  }

  Future<List<User>> getAllUsers() async {
    try {
      final token = await _storage.read(key: 'auth_token');
      final response = await _dio.get(
        '/admin/users',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.data['success']) {
        final List data = response.data['data'];
        return data.map((json) => User.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error getting users: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> approveUser(int userId) async {
    try {
      final token = await _storage.read(key: 'auth_token');
      final response = await _dio.post(
        '/admin/users/$userId/approve',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return {
        'success': response.data['success'],
        'message': response.data['message']
      };
    } on DioError catch (e) {
      return {'success': false, 'message': _handleError(e)};
    }
  }

  Future<Map<String, dynamic>> rejectUser(int userId, String reason) async {
    try {
      final token = await _storage.read(key: 'auth_token');
      final response = await _dio.post(
        '/admin/users/$userId/reject',
        data: {'Reason': reason},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return {
        'success': response.data['success'],
        'message': response.data['message']
      };
    } on DioError catch (e) {
      return {'success': false, 'message': _handleError(e)};
    }
  }

  // ========== EXPENSES METHODS ==========

  Future<List<Map<String, dynamic>>> getExpenses() async {
    try {
      final token = await _storage.read(key: 'auth_token');
      final response = await _dio.get(
        '/expenses',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.data['success']) {
        return List<Map<String, dynamic>>.from(response.data['data']);
      }
      return [];
    } catch (e) {
      print('Error getting expenses: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> addExpense(Map<String, dynamic> data) async {
    try {
      final token = await _storage.read(key: 'auth_token');
      final response = await _dio.post(
        '/expenses',
        data: data,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return {
        'success': response.data['success'],
        'data': response.data['data']
      };
    } on DioError catch (e) {
      return {'success': false, 'error': _handleError(e)};
    }
  }

  // ========== HELPER METHODS ==========

  String _handleError(DioError error) {
    if (error.type == DioErrorType.connectionTimeout) {
      return 'Connection timeout. Make sure your backend is running.';
    } else if (error.type == DioErrorType.connectionError) {
      return 'Cannot connect to server. Check if backend is running at $baseUrl';
    } else if (error.response?.statusCode == 401) {
      return 'Session expired. Please login again.';
    } else if (error.response?.statusCode == 404) {
      return 'API endpoint not found. Check your backend routes.';
    } else {
      return error.response?.data['message'] ??
          error.message ??
          'Something went wrong';
    }
  }
}
