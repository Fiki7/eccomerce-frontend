// lib/presentation/widgets/common/top_bar.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/providers/auth_provider.dart';

class TopBar extends StatelessWidget {
  final VoidCallback onMenuTap;

  const TopBar({super.key, required this.onMenuTap});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isDesktop = MediaQuery.of(context).size.width >= 1024;

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          if (!isDesktop)
            IconButton(
              onPressed: onMenuTap,
              icon: const Icon(Icons.menu_rounded),
              tooltip: 'Menu',
            ),
          if (!isDesktop) const SizedBox(width: 8),
          // Breadcrumb / Page title
          Expanded(
            child: _BreadcrumbWidget(),
          ),
          // Search
          const _SearchWidget(),
          const SizedBox(width: 8),
          // Notifications
          _NotificationButton(),
          const SizedBox(width: 4),
          // Theme toggle
          _ThemeToggle(),
          const SizedBox(width: 8),
          // User avatar
          _UserAvatar(auth: auth),
        ],
      ),
    );
  }
}

class _BreadcrumbWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final route = GoRouterState.of(context).matchedLocation;
    final parts = route.split('/').where((p) => p.isNotEmpty).toList();

    return Row(
      children: [
        const Icon(Icons.home_rounded, size: 16, color: AppTheme.textMuted),
        ...parts.map((part) {
          final label = _routeLabel(part);
          final isLast = parts.last == part;
          return Row(
            children: [
              const Icon(Icons.chevron_right_rounded,
                  size: 16, color: AppTheme.textMuted),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  color: isLast ? AppTheme.textPrimary : AppTheme.textMuted,
                  fontWeight: isLast ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          );
        }),
      ],
    );
  }

  String _routeLabel(String route) {
    final labels = {
      'dashboard': 'Dashboard',
      'users': 'Pengguna',
      'admins': 'Administrator',
      'products': 'Produk',
      'categories': 'Kategori',
      'orders': 'Pesanan',
      'reports': 'Laporan',
      'settings': 'Pengaturan',
      'profile': 'Profil',
      'finance': 'Keuangan',
      'analytics': 'Analitik',
      'support': 'Dukungan',
      'inventory': 'Inventori',
      'suppliers': 'Supplier',
      'customers': 'Pelanggan',
      'roles': 'Role',
      'permissions': 'Hak Akses',
      'notifications': 'Notifikasi',
      'audit-logs': 'Log Audit',
      'system-logs': 'Log Sistem',
      'backup': 'Backup',
    };
    return labels[route] ?? route;
  }
}

class _SearchWidget extends StatelessWidget {
  const _SearchWidget();

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 1024;
    if (!isDesktop) return const SizedBox();

    return SizedBox(
      width: 240,
      height: 38,
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Cari...',
          prefixIcon: const Icon(Icons.search_rounded, size: 18),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Theme.of(context).dividerColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Theme.of(context).dividerColor),
          ),
          fillColor: Theme.of(context).scaffoldBackgroundColor,
          filled: true,
        ),
        style: const TextStyle(fontSize: 13),
      ),
    );
  }
}

class _NotificationButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        IconButton(
          onPressed: () => context.go(AppConstants.routeNotifications),
          icon: const Icon(Icons.notifications_outlined),
          tooltip: 'Notifikasi',
        ),
        Positioned(
          top: 8,
          right: 8,
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppTheme.errorColor,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }
}

class _ThemeToggle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return IconButton(
      onPressed: () {
        // Toggle theme - connect to theme provider
      },
      icon: Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
      tooltip: isDark ? 'Mode Terang' : 'Mode Gelap',
    );
  }
}

class _UserAvatar extends StatelessWidget {
  final AuthProvider auth;
  const _UserAvatar({required this.auth});

  @override
  Widget build(BuildContext context) {
    final user = auth.currentUser;
    return PopupMenuButton<String>(
      offset: const Offset(0, 48),
      onSelected: (value) {
        switch (value) {
          case 'profile':
            context.go(AppConstants.routeProfile);
          case 'settings':
            context.go(AppConstants.routeSettings);
          case 'logout':
            auth.logout();
        }
      },
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppTheme.secondaryColor.withOpacity(0.15),
            child: Text(
              user?.name.substring(0, 1).toUpperCase() ?? 'U',
              style: const TextStyle(
                color: AppTheme.secondaryColor,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (MediaQuery.of(context).size.width >= 1024) ...[
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.name ?? 'User',
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600),
                ),
                Text(
                  user?.email ?? '',
                  style:
                      const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                ),
              ],
            ),
            const Icon(Icons.arrow_drop_down_rounded, size: 18),
          ],
        ],
      ),
      itemBuilder: (ctx) => <PopupMenuEntry<String>>[
        const PopupMenuItem<String>(
          value: 'profile',
          child: Row(
            children: [
              Icon(Icons.account_circle_outlined, size: 18),
              SizedBox(width: 8),
              Text('Profil Saya'),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'settings',
          child: Row(
            children: [
              Icon(Icons.settings_outlined, size: 18),
              SizedBox(width: 8),
              Text('Pengaturan'),
            ],
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'logout',
          child: Row(
            children: [
              Icon(Icons.logout_rounded, size: 18, color: AppTheme.errorColor),
              SizedBox(width: 8),
              Text('Keluar', style: TextStyle(color: AppTheme.errorColor)),
            ],
          ),
        ),
      ],
    );
  }
}
