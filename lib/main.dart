// // Lokasi: flutter_app/lib/main.dart
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:provider/provider.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'core/theme/app_theme.dart';
// import 'core/utils/app_router.dart';
// import 'core/services/firebase_service.dart';
// import 'data/providers/auth_provider.dart';
// import 'data/providers/theme_provider.dart';
// import 'data/providers/order_provider.dart';
// import 'data/providers/product_provider.dart';
// import 'data/providers/customer_provider.dart';
// import 'data/providers/discount_provider.dart';
// import 'data/providers/notification_provider.dart';
// import 'firebase_options.dart';

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();

//   SystemChrome.setSystemUIOverlayStyle(
//     const SystemUiOverlayStyle(
//       statusBarColor: Colors.transparent,
//       statusBarIconBrightness: Brightness.dark,
//     ),
//   );

//   // Firebase Init
//   await Firebase.initializeApp(
//     options: DefaultFirebaseOptions.currentPlatform,
//   );
//   await FirebaseService.instance.initialize();

//   runApp(const AdminPanelApp());
// }

// class AdminPanelApp extends StatelessWidget {
//   const AdminPanelApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MultiProvider(
//       providers: [
//         ChangeNotifierProvider(
//             create: (_) => AuthProvider()..checkAuthStatus()),
//         ChangeNotifierProvider(create: (_) => ThemeProvider()),
//         ChangeNotifierProvider(create: (_) => OrderProvider()),
//         ChangeNotifierProvider(create: (_) => ProductProvider()),
//         ChangeNotifierProvider(create: (_) => CustomerProvider()),
//         ChangeNotifierProvider(create: (_) => DiscountProvider()),
//         ChangeNotifierProvider(create: (_) => NotificationProvider()),
//       ],
//       child: _AppInit(
//         child: Consumer2<AuthProvider, ThemeProvider>(
//           builder: (context, auth, themeProvider, _) {
//             final router = AppRouter.router(auth);
//             return MaterialApp.router(
//               title: 'AdminPanel Pro',
//               debugShowCheckedModeBanner: false,
//               theme: AppTheme.lightTheme,
//               darkTheme: AppTheme.darkTheme,
//               themeMode: themeProvider.themeMode,
//               routerConfig: router,
//             );
//           },
//         ),
//       ),
//     );
//   }
// }

// // Setup Firebase callbacks setelah provider siap
// class _AppInit extends StatefulWidget {
//   final Widget child;
//   const _AppInit({required this.child});
//   @override
//   State<_AppInit> createState() => _AppInitState();
// }

// class _AppInitState extends State<_AppInit> {
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) => _setup());
//   }

//   void _setup() {
//     final notifProvider = context.read<NotificationProvider>();
//     final authProvider = context.read<AuthProvider>();

//     // Subscribe topics saat login, unsubscribe saat logout
//     authProvider.addListener(() {
//       if (authProvider.isAuthenticated) {
//         // roleString: 'super_admin' | 'admin' | 'user' — sesuai Firebase topics
//         final u = authProvider.currentUser;
//         final role = u == null
//             ? 'user'
//             : u.isSuperAdmin
//                 ? 'super_admin'
//                 : u.isAdmin
//                     ? 'admin'
//                     : 'user';
//         FirebaseService.instance.subscribeAdminTopics(role);
//       } else {
//         FirebaseService.instance.unsubscribeAllTopics();
//         FirebaseService.instance.deleteToken();
//       }
//     });

//     // Notif di-tap → navigasi
//     FirebaseService.instance.onNotificationTap = (data) {
//       debugPrint('📲 Notif tap: $data');
//     };

//     // Load notifikasi awal
//     notifProvider.fetchNotifications();
//   }

//   @override
//   Widget build(BuildContext context) => widget.child;
// }
// Lokasi: flutter_app/lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/app_router.dart';
import 'core/services/firebase_service.dart';
import 'data/providers/auth_provider.dart';
import 'data/providers/theme_provider.dart';
import 'data/providers/order_provider.dart';
import 'data/providers/product_provider.dart';
import 'data/providers/customer_provider.dart';
import 'data/providers/discount_provider.dart';
import 'data/providers/notification_provider.dart';
import 'data/providers/user_provider.dart';
import 'data/providers/shipping_provider.dart';
import 'data/providers/payment_provider.dart';
import 'data/providers/finance_provider.dart';
import 'data/providers/inventory_provider.dart';
import 'data/providers/review_provider.dart';
import 'data/providers/report_provider.dart';
import 'data/providers/settings_provider.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // Firebase Init
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await FirebaseService.instance.initialize();

  runApp(const AdminPanelApp());
}

class AdminPanelApp extends StatelessWidget {
  const AdminPanelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
            create: (_) => AuthProvider()..checkAuthStatus()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => CustomerProvider()),
        ChangeNotifierProvider(create: (_) => DiscountProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => ShippingProvider()),
        ChangeNotifierProvider(create: (_) => PaymentProvider()),
        ChangeNotifierProvider(create: (_) => FinanceProvider()),
        ChangeNotifierProvider(create: (_) => InventoryProvider()),
        ChangeNotifierProvider(create: (_) => ReviewProvider()),
        ChangeNotifierProvider(create: (_) => ReportProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: _AppInit(
        child: Consumer2<AuthProvider, ThemeProvider>(
          builder: (context, auth, themeProvider, _) {
            final router = AppRouter.router(auth);
            return MaterialApp.router(
              title: 'AdminPanel Pro',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: themeProvider.themeMode,
              routerConfig: router,
            );
          },
        ),
      ),
    );
  }
}

// Setup Firebase callbacks setelah provider siap
class _AppInit extends StatefulWidget {
  final Widget child;
  const _AppInit({required this.child});
  @override
  State<_AppInit> createState() => _AppInitState();
}

class _AppInitState extends State<_AppInit> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _setup());
  }

  void _setup() {
    final notifProvider = context.read<NotificationProvider>();
    final authProvider = context.read<AuthProvider>();

    // Subscribe topics saat login, unsubscribe saat logout
    authProvider.addListener(() {
      if (authProvider.isAuthenticated) {
        // roleString: 'super_admin' | 'admin' | 'user' — sesuai Firebase topics
        final u = authProvider.currentUser;
        final role = u == null
            ? 'user'
            : u.isSuperAdmin
                ? 'super_admin'
                : u.isAdmin
                    ? 'admin'
                    : 'user';
        FirebaseService.instance.subscribeAdminTopics(role);
      } else {
        FirebaseService.instance.unsubscribeAllTopics();
        FirebaseService.instance.deleteToken();
      }
    });

    // Notif di-tap → navigasi
    FirebaseService.instance.onNotificationTap = (data) {
      debugPrint('📲 Notif tap: $data');
    };

    // Load notifikasi awal
    notifProvider.fetchNotifications();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
