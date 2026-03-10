// lib/core/utils/app_router.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../data/providers/auth_provider.dart';
import '../../data/models/user_model.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/register_screen.dart';
import '../../presentation/screens/auth/forgot_password_screen.dart';
import '../../presentation/screens/dashboard/dashboard_screen.dart';
import '../../presentation/screens/users/users_screen.dart';
import '../../presentation/screens/users/user_detail_screen.dart';
import '../../presentation/screens/products/products_screen.dart';
import '../../presentation/screens/products/product_detail_screen.dart';
import '../../presentation/screens/orders/orders_screen.dart';
import '../../presentation/screens/orders/order_detail_screen.dart';
import '../../presentation/screens/reports/reports_screen.dart';
import '../../presentation/screens/settings/settings_screen.dart';
import '../../presentation/screens/profile/profile_screen.dart';
import '../../presentation/screens/finance/finance_screen.dart';
import '../../presentation/screens/finance/transactions_screen.dart';
import '../../presentation/screens/finance/payment_screen.dart';
import '../../presentation/screens/inventory/inventory_screen.dart';
import '../../presentation/screens/discounts/discount_screen.dart';
import '../../presentation/screens/reviews/review_screen.dart'
    hide DiscountScreen;
import '../../presentation/screens/shipping/shipping_screen.dart';
import '../../presentation/screens/notifications/notification_screen.dart';
import '../../presentation/screens/customers/customer_detail_screen.dart';
import '../../presentation/screens/customers/customers_screen.dart';
import '../../presentation/screens/main_shell.dart';
import '../constants/app_constants.dart';

// ════════════════════════════════════════════════════════════════════════════
// PAGE TRANSITION BUILDERS
// ════════════════════════════════════════════════════════════════════════════

/// Fade — main tab navigation
CustomTransitionPage<T> _fadePage<T>(
        BuildContext ctx, GoRouterState s, Widget child) =>
    CustomTransitionPage<T>(
      key: s.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 280),
      reverseTransitionDuration: const Duration(milliseconds: 180),
      transitionsBuilder: (_, animation, __, child) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
        child: child,
      ),
    );

/// Slide dari kanan + fade — detail pages
CustomTransitionPage<T> _slideRightPage<T>(
        BuildContext ctx, GoRouterState s, Widget child) =>
    CustomTransitionPage<T>(
      key: s.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 250),
      transitionsBuilder: (_, animation, __, child) {
        final tween = Tween(begin: const Offset(1.0, 0.0), end: Offset.zero)
            .chain(CurveTween(curve: Curves.easeOutCubic));
        return SlideTransition(
          position: animation.drive(tween),
          child: FadeTransition(
              opacity:
                  CurvedAnimation(parent: animation, curve: Curves.easeOut),
              child: child),
        );
      },
    );

/// Scale + fade — auth screens
CustomTransitionPage<T> _scaleUpPage<T>(
        BuildContext ctx, GoRouterState s, Widget child) =>
    CustomTransitionPage<T>(
      key: s.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 380),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      transitionsBuilder: (_, animation, __, child) => ScaleTransition(
        scale: Tween(begin: 0.93, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOutCubic))
            .animate(animation),
        child: FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
            child: child),
      ),
    );

/// Slide dari bawah — settings, profile, payment, notifications
CustomTransitionPage<T> _slideUpPage<T>(
        BuildContext ctx, GoRouterState s, Widget child) =>
    CustomTransitionPage<T>(
      key: s.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 350),
      reverseTransitionDuration: const Duration(milliseconds: 280),
      transitionsBuilder: (_, animation, __, child) {
        final tween = Tween(begin: const Offset(0.0, 0.06), end: Offset.zero)
            .chain(CurveTween(curve: Curves.easeOutCubic));
        return SlideTransition(
          position: animation.drive(tween),
          child: FadeTransition(
              opacity:
                  CurvedAnimation(parent: animation, curve: Curves.easeOut),
              child: child),
        );
      },
    );

// ════════════════════════════════════════════════════════════════════════════
// ROUTER
// ════════════════════════════════════════════════════════════════════════════
class AppRouter {
  static GoRouter router(AuthProvider authProvider) {
    return GoRouter(
      initialLocation: AppConstants.routeDashboard,
      refreshListenable: authProvider,
      redirect: (context, state) {
        final isAuth = authProvider.isAuthenticated;
        final isAuthRoute = state.matchedLocation == AppConstants.routeLogin ||
            state.matchedLocation == AppConstants.routeRegister ||
            state.matchedLocation == AppConstants.routeForgotPassword;
        if (!isAuth && !isAuthRoute) return AppConstants.routeLogin;
        if (isAuth && isAuthRoute) return AppConstants.routeDashboard;
        return null;
      },
      routes: [
        // ── Auth (scale-up) ──────────────────────────────────────────────
        GoRoute(
            path: AppConstants.routeLogin,
            pageBuilder: (c, s) => _scaleUpPage(c, s, const LoginScreen())),
        GoRoute(
            path: AppConstants.routeRegister,
            pageBuilder: (c, s) => _scaleUpPage(c, s, const RegisterScreen())),
        GoRoute(
            path: AppConstants.routeForgotPassword,
            pageBuilder: (c, s) =>
                _slideUpPage(c, s, const ForgotPasswordScreen())),

        // ── Shell ────────────────────────────────────────────────────────
        ShellRoute(
          builder: (context, state, child) => MainShell(child: child),
          routes: [
            GoRoute(
                path: AppConstants.routeDashboard,
                pageBuilder: (c, s) =>
                    _fadePage(c, s, const DashboardScreen())),
            GoRoute(
                path: AppConstants.routeUsers,
                pageBuilder: (c, s) => _fadePage(c, s, const UsersScreen()),
                routes: [
                  GoRoute(
                      path: ':id',
                      pageBuilder: (c, s) => _slideRightPage(
                          c,
                          s,
                          UserDetailScreen(
                              userId: int.parse(s.pathParameters['id']!))))
                ]),
            GoRoute(
                path: AppConstants.routeProducts,
                pageBuilder: (c, s) => _fadePage(c, s, const ProductsScreen()),
                routes: [
                  GoRoute(
                      path: ':id',
                      pageBuilder: (c, s) => _slideRightPage(
                          c,
                          s,
                          ProductDetailScreen(
                              productId: int.parse(s.pathParameters['id']!))))
                ]),
            GoRoute(
                path: AppConstants.routeOrders,
                pageBuilder: (c, s) => _fadePage(c, s, const OrdersScreen()),
                routes: [
                  GoRoute(
                      path: ':id',
                      pageBuilder: (c, s) => _slideRightPage(
                          c,
                          s,
                          OrderDetailScreen(
                              orderId: int.parse(s.pathParameters['id']!))))
                ]),
            GoRoute(
                path: AppConstants.routeReports,
                pageBuilder: (c, s) => _fadePage(c, s, const ReportsScreen())),
            GoRoute(
                path: AppConstants.routeSettings,
                pageBuilder: (c, s) =>
                    _slideUpPage(c, s, const SettingsScreen())),
            GoRoute(
                path: AppConstants.routeProfile,
                pageBuilder: (c, s) =>
                    _slideUpPage(c, s, const ProfileScreen())),
            GoRoute(
                path: AppConstants.routeFinance,
                pageBuilder: (c, s) => _fadePage(c, s, const FinanceScreen())),
            GoRoute(
                path: '/finance/transactions',
                pageBuilder: (c, s) =>
                    _slideRightPage(c, s, const TransactionsScreen())),
            GoRoute(
                path: '/finance/payment',
                pageBuilder: (c, s) {
                  final extra = s.extra as Map<String, dynamic>? ?? {};
                  return _slideUpPage(
                      c,
                      s,
                      PaymentScreen(
                        orderId: extra['orderId'] as String? ?? '',
                        amount: (extra['amount'] as num?)?.toDouble() ?? 0,
                        customerName: extra['customerName'] as String? ?? '',
                      ));
                }),
            GoRoute(
                path: AppConstants.routeInventory,
                redirect: (context, state) {
                  if (!context.read<AuthProvider>().isSuperAdmin)
                    return AppConstants.routeDashboard;
                  return null;
                },
                pageBuilder: (c, s) =>
                    _fadePage(c, s, const InventoryScreen())),
            GoRoute(
                path: AppConstants.routeDiscounts,
                pageBuilder: (c, s) => _fadePage(c, s, const DiscountScreen())),
            GoRoute(
                path: AppConstants.routeReviews,
                pageBuilder: (c, s) => _fadePage(c, s, const ReviewScreen())),
            GoRoute(
                path: AppConstants.routeShipping,
                pageBuilder: (c, s) => _fadePage(c, s, const ShippingScreen())),
            GoRoute(
                path: AppConstants.routeNotifications,
                pageBuilder: (c, s) =>
                    _slideUpPage(c, s, const NotificationScreen())),
            GoRoute(
                path: '/customers',
                pageBuilder: (c, s) =>
                    _fadePage(c, s, const CustomersScreen())),
            GoRoute(
                path: '/customers/:id',
                pageBuilder: (c, s) => _slideRightPage(
                    c,
                    s,
                    CustomerDetailScreen(
                        customerId:
                            int.tryParse(s.pathParameters['id'] ?? '0') ?? 0))),
          ],
        ),
      ],

      // ── 404 Error Page ───────────────────────────────────────────────────
      errorPageBuilder: (context, state) => _fadePage(
        context,
        state,
        Scaffold(
          backgroundColor: const Color(0xFFF7F9FC),
          body: Center(
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                      color: Colors.red.shade50, shape: BoxShape.circle),
                  child: Icon(Icons.error_outline_rounded,
                      size: 56, color: Colors.red.shade400),
                ),
                const SizedBox(height: 20),
                const Text('Halaman tidak ditemukan',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1F36))),
                const SizedBox(height: 8),
                Text('${state.uri}',
                    style: const TextStyle(
                        fontSize: 13, color: Color(0xFF697386))),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => context.go(AppConstants.routeDashboard),
                  icon: const Icon(Icons.home_rounded),
                  label: const Text('Kembali ke Dashboard'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3D5AFE),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ])),
        ),
      ),
    );
  }
}
