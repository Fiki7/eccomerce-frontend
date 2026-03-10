// Lokasi: flutter_app/lib/core/constants/app_constants.dart

class AppConstants {
  // ─── API ────────────────────────────────────────────────────────────────────
  // Flutter di Windows/Android TIDAK bisa pakai 'localhost' untuk akses Laravel.
  // Ganti dengan IP komputer kamu (cek lewat: ipconfig → IPv4 Address)
  // Contoh: 'http://192.168.1.5:8000/api/v1'
  static const String baseUrl = 'http://127.0.0.1:8000/api/v1';

  static const String apiVersion = 'v1';
  static const int connectionTimeout = 30000;
  static const int receiveTimeout = 30000;

  // ─── Storage Keys ───────────────────────────────────────────────────────────
  static const String tokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userKey = 'user_data';
  static const String roleKey = 'user_role';
  static const String themeKey = 'app_theme';
  static const String languageKey = 'app_language';

  // ─── Roles ──────────────────────────────────────────────────────────────────
  static const String roleSuperAdmin = 'super_admin';
  static const String roleAdmin = 'admin';
  static const String roleUser = 'user';

  // ─── Pagination ─────────────────────────────────────────────────────────────
  static const int defaultPageSize = 15;
  static const int maxPageSize = 100;

  // ─── App Info ───────────────────────────────────────────────────────────────
  static const String appName = 'AdminPanel Pro';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Manage Everything, Everywhere';

  // ─── Date Formats ───────────────────────────────────────────────────────────
  static const String dateFormat = 'dd MMM yyyy';
  static const String dateTimeFormat = 'dd MMM yyyy HH:mm';
  static const String timeFormat = 'HH:mm';

  // ─── Routes ─────────────────────────────────────────────────────────────────
  static const String routeSplash = '/';
  static const String routeLogin = '/login';
  static const String routeRegister = '/register';
  static const String routeForgotPassword = '/forgot-password';
  static const String routeDashboard = '/dashboard';
  static const String routeUsers = '/users';
  static const String routeAdmins = '/admins';
  static const String routeProducts = '/products';
  static const String routeCategories = '/categories';
  static const String routeOrders = '/orders';
  static const String routeReports = '/reports';
  static const String routeSettings = '/settings';
  static const String routeProfile = '/profile';
  static const String routeNotifications = '/notifications';
  static const String routeAuditLogs = '/audit-logs';
  static const String routePermissions = '/permissions';
  static const String routeRoles = '/roles';
  static const String routeInventory = '/inventory';
  static const String routeSuppliers = '/suppliers';
  static const String routeCustomers = '/customers';
  static const String routeFinance = '/finance';
  static const String routeAnalytics = '/analytics';
  static const String routeSupport = '/support';
  static const String routeBackup = '/backup';
  static const String routeSystemLogs = '/system-logs';
  static const String routeDiscounts = '/discounts';
  static const String routeReviews = '/reviews';
  static const String routeShipping = '/shipping';
  static const String routeCustomerDetail = '/customers/:id';
}
