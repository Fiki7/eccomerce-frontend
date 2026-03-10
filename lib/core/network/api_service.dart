// lib/core/network/api_service.dart
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';

class ApiService {
  late Dio _dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static final ApiService _instance = ApiService._internal();
  static ApiService get instance => _instance; // <-- tambahkan ini

  factory ApiService() => _instance;

  ApiService._internal() {
    _initializeDio();
  }

  void _initializeDio() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout:
          const Duration(milliseconds: AppConstants.connectionTimeout),
      receiveTimeout: const Duration(milliseconds: AppConstants.receiveTimeout),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: AppConstants.tokenKey);
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (DioException error, handler) async {
        if (error.response?.statusCode == 401) {
          await _storage.deleteAll();
          // Navigate to login
        }
        return handler.next(error);
      },
    ));

    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      logPrint: (obj) => print(obj),
    ));
  }

  // AUTH
  Future<Response> login(String email, String password) =>
      _dio.post('/auth/login', data: {'email': email, 'password': password});

  Future<Response> register(Map<String, dynamic> data) =>
      _dio.post('/auth/register', data: data);

  Future<Response> logout() => _dio.post('/auth/logout');

  Future<Response> getProfile() => _dio.get('/auth/profile');

  Future<Response> updateProfile(Map<String, dynamic> data) =>
      _dio.put('/auth/profile', data: data);

  Future<Response> changePassword(Map<String, dynamic> data) =>
      _dio.post('/auth/change-password', data: data);

  Future<Response> forgotPassword(String email) =>
      _dio.post('/auth/forgot-password', data: {'email': email});

  Future<Response> resetPassword(Map<String, dynamic> data) =>
      _dio.post('/auth/reset-password', data: data);

  // DASHBOARD
  Future<Response> getDashboardStats() => _dio.get('/dashboard/stats');
  Future<Response> getDashboardCharts() => _dio.get('/dashboard/charts');
  Future<Response> getRecentActivities() => _dio.get('/dashboard/activities');

  // USERS
  Future<Response> getUsers(
          {int page = 1,
          int perPage = 15,
          String? search,
          String? role,
          String? status}) =>
      _dio.get('/users', queryParameters: {
        'page': page,
        'per_page': perPage,
        if (search != null) 'search': search,
        if (role != null) 'role': role,
        if (status != null) 'status': status,
      });

  Future<Response> getUserById(int id) => _dio.get('/users/$id');
  Future<Response> createUser(Map<String, dynamic> data) =>
      _dio.post('/users', data: data);
  Future<Response> updateUser(int id, Map<String, dynamic> data) =>
      _dio.put('/users/$id', data: data);
  Future<Response> deleteUser(int id) => _dio.delete('/users/$id');
  Future<Response> toggleUserStatus(int id) =>
      _dio.patch('/users/$id/toggle-status');
  Future<Response> bulkDeleteUsers(List<int> ids) =>
      _dio.delete('/users/bulk', data: {'ids': ids});

  // ROLES & PERMISSIONS
  Future<Response> getRoles() => _dio.get('/roles');
  Future<Response> createRole(Map<String, dynamic> data) =>
      _dio.post('/roles', data: data);
  Future<Response> updateRole(int id, Map<String, dynamic> data) =>
      _dio.put('/roles/$id', data: data);
  Future<Response> deleteRole(int id) => _dio.delete('/roles/$id');
  Future<Response> getPermissions() => _dio.get('/permissions');
  Future<Response> assignPermissions(int roleId, List<String> permissions) =>
      _dio.post('/roles/$roleId/permissions',
          data: {'permissions': permissions});

  // PRODUCTS
  Future<Response> getProducts(
          {int page = 1, String? search, int? categoryId, String? status}) =>
      _dio.get('/products', queryParameters: {
        'page': page,
        if (search != null) 'search': search,
        if (categoryId != null) 'category_id': categoryId,
        if (status != null) 'status': status,
      });
  Future<Response> getProductById(int id) => _dio.get('/products/$id');
  Future<Response> createProduct(FormData data) =>
      _dio.post('/products', data: data);
  Future<Response> updateProduct(int id, FormData data) =>
      _dio.put('/products/$id', data: data);
  Future<Response> deleteProduct(int id) => _dio.delete('/products/$id');

  // CATEGORIES
  Future<Response> getCategories() => _dio.get('/categories');
  Future<Response> createCategory(Map<String, dynamic> data) =>
      _dio.post('/categories', data: data);
  Future<Response> updateCategory(int id, Map<String, dynamic> data) =>
      _dio.put('/categories/$id', data: data);
  Future<Response> deleteCategory(int id) => _dio.delete('/categories/$id');

  // ORDERS
  Future<Response> getOrders(
          {int page = 1, String? status, String? startDate, String? endDate}) =>
      _dio.get('/orders', queryParameters: {
        'page': page,
        if (status != null) 'status': status,
        if (startDate != null) 'start_date': startDate,
        if (endDate != null) 'end_date': endDate,
      });
  Future<Response> getOrderById(int id) => _dio.get('/orders/$id');
  Future<Response> updateOrderStatus(int id, String status) =>
      _dio.patch('/orders/$id/status', data: {'status': status});

  // CUSTOMERS
  Future<Response> getCustomers({int page = 1, String? search}) => _dio.get(
      '/customers',
      queryParameters: {'page': page, if (search != null) 'search': search});
  Future<Response> getCustomerById(int id) => _dio.get('/customers/$id');

  // SUPPLIERS
  Future<Response> getSuppliers({int page = 1, String? search}) => _dio.get(
      '/suppliers',
      queryParameters: {'page': page, if (search != null) 'search': search});
  Future<Response> createSupplier(Map<String, dynamic> data) =>
      _dio.post('/suppliers', data: data);
  Future<Response> updateSupplier(int id, Map<String, dynamic> data) =>
      _dio.put('/suppliers/$id', data: data);
  Future<Response> deleteSupplier(int id) => _dio.delete('/suppliers/$id');

  // INVENTORY
  Future<Response> getInventory({int page = 1, String? search}) => _dio.get(
      '/inventory',
      queryParameters: {'page': page, if (search != null) 'search': search});
  Future<Response> updateStock(int id, Map<String, dynamic> data) =>
      _dio.patch('/inventory/$id/stock', data: data);
  Future<Response> getStockAlerts() => _dio.get('/inventory/alerts');

  // REPORTS
  Future<Response> getSalesReport(Map<String, dynamic> params) =>
      _dio.get('/reports/sales', queryParameters: params);
  Future<Response> getInventoryReport() => _dio.get('/reports/inventory');
  Future<Response> getUserReport() => _dio.get('/reports/users');
  Future<Response> getFinanceReport(Map<String, dynamic> params) =>
      _dio.get('/reports/finance', queryParameters: params);
  Future<Response> exportReport(String type, Map<String, dynamic> params) =>
      _dio.get('/reports/export/$type', queryParameters: params);

  // FINANCE
  Future<Response> getTransactions({int page = 1, String? type}) =>
      _dio.get('/finance/transactions',
          queryParameters: {'page': page, if (type != null) 'type': type});
  Future<Response> getFinanceSummary() => _dio.get('/finance/summary');
  Future<Response> createTransaction(Map<String, dynamic> data) =>
      _dio.post('/finance/transactions', data: data);

  // NOTIFICATIONS
  Future<Response> getNotifications({int page = 1}) =>
      _dio.get('/notifications', queryParameters: {'page': page});
  Future<Response> markNotificationRead(int id) =>
      _dio.patch('/notifications/$id/read');
  Future<Response> markAllNotificationsRead() =>
      _dio.patch('/notifications/read-all');
  Future<Response> deleteNotification(int id) =>
      _dio.delete('/notifications/$id');

  // AUDIT LOGS
  Future<Response> getAuditLogs({int page = 1, String? action, int? userId}) =>
      _dio.get('/audit-logs', queryParameters: {
        'page': page,
        if (action != null) 'action': action,
        if (userId != null) 'user_id': userId,
      });

  // SYSTEM SETTINGS
  Future<Response> getSettings() => _dio.get('/settings');
  Future<Response> updateSettings(Map<String, dynamic> data) =>
      _dio.put('/settings', data: data);
  Future<Response> getSystemInfo() => _dio.get('/settings/system-info');

  // BACKUP
  Future<Response> createBackup() => _dio.post('/backup/create');
  Future<Response> getBackups() => _dio.get('/backup/list');
  Future<Response> restoreBackup(String filename) =>
      _dio.post('/backup/restore', data: {'filename': filename});

  // SUPPORT TICKETS
  Future<Response> getTickets({int page = 1, String? status}) => _dio.get(
      '/support/tickets',
      queryParameters: {'page': page, if (status != null) 'status': status});
  Future<Response> getTicketById(int id) => _dio.get('/support/tickets/$id');
  Future<Response> createTicket(Map<String, dynamic> data) =>
      _dio.post('/support/tickets', data: data);
  Future<Response> replyTicket(int id, Map<String, dynamic> data) =>
      _dio.post('/support/tickets/$id/reply', data: data);
  Future<Response> closeTicket(int id) =>
      _dio.patch('/support/tickets/$id/close');

  // ── ORDERS (Extended) ─────────────────────────────────────────────────────
  Future<Response> createOrder(Map<String, dynamic> data) =>
      _dio.post('/orders', data: data);

  Future<Response> cancelOrder(int id, {String? notes}) =>
      _dio.patch('/orders/$id/status',
          data: {'status': 'cancelled', if (notes != null) 'notes': notes});

  // ── CUSTOMERS (Extended) ──────────────────────────────────────────────────
  Future<Response> createCustomer(Map<String, dynamic> data) =>
      _dio.post('/customers', data: data);

  Future<Response> updateCustomer(int id, Map<String, dynamic> data) =>
      _dio.put('/customers/$id', data: data);

  Future<Response> deleteCustomer(int id) => _dio.delete('/customers/$id');

  // ── DISCOUNTS ─────────────────────────────────────────────────────────────
  Future<Response> getDiscounts(
          {int page = 1, String? status, String? search, bool? isFlashSale}) =>
      _dio.get('/discounts', queryParameters: {
        'page': page,
        if (status != null) 'status': status,
        if (search != null) 'search': search,
        if (isFlashSale != null) 'is_flash_sale': isFlashSale ? 1 : 0,
      });

  Future<Response> getDiscountById(int id) => _dio.get('/discounts/$id');

  Future<Response> createDiscount(Map<String, dynamic> data) =>
      _dio.post('/discounts', data: data);

  Future<Response> updateDiscount(int id, Map<String, dynamic> data) =>
      _dio.put('/discounts/$id', data: data);

  Future<Response> deleteDiscount(int id) => _dio.delete('/discounts/$id');

  Future<Response> validateVoucher(
          {required String code,
          required double orderAmount,
          int? customerId}) =>
      _dio.post('/discounts/validate', data: {
        'code': code,
        'order_amount': orderAmount,
        if (customerId != null) 'customer_id': customerId,
      });

  // ── REVIEWS ───────────────────────────────────────────────────────────────
  Future<Response> getReviews(
          {int page = 1, String? status, int? productId, int? rating}) =>
      _dio.get('/reviews', queryParameters: {
        'page': page,
        if (status != null) 'status': status,
        if (productId != null) 'product_id': productId,
        if (rating != null) 'rating': rating,
      });

  Future<Response> getProductReviews(int productId,
          {int page = 1, int? rating}) =>
      _dio.get('/products/$productId/reviews', queryParameters: {
        'page': page,
        if (rating != null) 'rating': rating,
      });

  Future<Response> updateReviewStatus(int id, String status) =>
      _dio.patch('/reviews/$id/status', data: {'status': status});

  Future<Response> replyReview(int id, String reply) =>
      _dio.post('/reviews/$id/reply', data: {'reply': reply});

  Future<Response> deleteReview(int id) => _dio.delete('/reviews/$id');

  // ── SHIPMENTS ─────────────────────────────────────────────────────────────
  Future<Response> getShipments(
          {int page = 1, String? status, String? courier}) =>
      _dio.get('/shipments', queryParameters: {
        'page': page,
        if (status != null) 'status': status,
        if (courier != null) 'courier': courier,
      });

  Future<Response> getShipmentById(int id) => _dio.get('/shipments/$id');

  Future<Response> createShipment(Map<String, dynamic> data) =>
      _dio.post('/shipments', data: data);

  Future<Response> updateShipmentStatus(int id, Map<String, dynamic> data) =>
      _dio.patch('/shipments/$id/status', data: data);

  Future<Response> trackShipment(int id) => _dio.get('/shipments/$id/track');

  Future<Response> checkShippingRates(
          {required String origin,
          required String destination,
          required double weight}) =>
      _dio.post('/shipments/rates', data: {
        'origin': origin,
        'destination': destination,
        'weight': weight
      });

  // ── CATEGORIES (Extended) ─────────────────────────────────────────────────
  Future<Response> getCategoryById(int id) => _dio.get('/categories/$id');
  Future<Response> getCategoriesTree() => _dio.get('/categories?tree=1');

  // ── PAYMENTS ─────────────────────────────────────────────────────────────
  Future<Response> getPaymentMethods() => _dio.get('/payments/methods');
  Future<Response> createPayment(Map<String, dynamic> data) =>
      _dio.post('/payments/', data: data);
  Future<Response> getPaymentStatus(int id) => _dio.get('/payments/$id/status');
  Future<Response> confirmPayment(int id) => _dio.post('/payments/$id/confirm');
  Future<Response> cancelPayment(int id) => _dio.post('/payments/$id/cancel');
  Future<Response> getOrderPayments(int orderId) =>
      _dio.get('/payments/order/$orderId');

  // contoh method post agar .post(...) valid
  Future<Response> post(
    String path, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _dio.post(path,
        data: data, queryParameters: queryParameters, options: options);
  }

  Future<Response> patch(
    String path, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) =>
      _dio.patch(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );

  get(String s, {required Map<String, int> queryParameters}) {}

  delete(String s) {}

  updateShipment(int id, Map<String, dynamic> data) {}

  getPayments({required int page, String? status}) {}

  getProductReport() {}

  getCustomerReport() {}

  updateReview(int id, Map<String, dynamic> data) {}
}
