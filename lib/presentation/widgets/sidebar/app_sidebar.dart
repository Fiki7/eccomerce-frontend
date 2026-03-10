// lib/presentation/widgets/sidebar/app_sidebar.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/providers/auth_provider.dart';
import '../../../data/models/user_model.dart';

class SidebarMenuItem {
  final String title;
  final IconData icon;
  final String? route;
  final List<SidebarMenuItem>? children;
  final List<UserRole> allowedRoles;
  final String? badge;
  final bool isBeta;

  const SidebarMenuItem({
    required this.title,
    required this.icon,
    this.route,
    this.children,
    this.allowedRoles = const [
      UserRole.superAdmin,
      UserRole.admin,
      UserRole.user
    ],
    this.badge,
    this.isBeta = false,
  });
}

class AppSidebar extends StatefulWidget {
  final bool isCollapsed;
  final VoidCallback onToggle;

  const AppSidebar({
    super.key,
    required this.isCollapsed,
    required this.onToggle,
  });

  @override
  State<AppSidebar> createState() => _AppSidebarState();
}

class _AppSidebarState extends State<AppSidebar> {
  String? _expandedGroup;
  late List<SidebarMenuItem> _allMenus;

  @override
  void initState() {
    super.initState();
    _buildMenus();
  }

  void _buildMenus() {
    _allMenus = [
      // ── MAIN ──
      const SidebarMenuItem(
        title: 'Dashboard',
        icon: Icons.dashboard_rounded,
        route: AppConstants.routeDashboard,
      ),

      // ── MANAJEMEN PENGGUNA ──
      const SidebarMenuItem(
        title: 'Pengguna',
        icon: Icons.people_rounded,
        allowedRoles: [UserRole.superAdmin, UserRole.admin],
        children: [
          SidebarMenuItem(
            title: 'Semua Pengguna',
            icon: Icons.person_rounded,
            route: AppConstants.routeUsers,
          ),
          SidebarMenuItem(
            title: 'Administrator',
            icon: Icons.admin_panel_settings_rounded,
            route: AppConstants.routeAdmins,
            allowedRoles: [UserRole.superAdmin],
          ),
          SidebarMenuItem(
            title: 'Pelanggan',
            icon: Icons.people_alt_rounded,
            route: AppConstants.routeCustomers,
          ),
        ],
      ),

      const SidebarMenuItem(
        title: 'Role & Hak Akses',
        icon: Icons.security_rounded,
        allowedRoles: [UserRole.superAdmin],
        children: [
          SidebarMenuItem(
            title: 'Manajemen Role',
            icon: Icons.badge_rounded,
            route: AppConstants.routeRoles,
          ),
          SidebarMenuItem(
            title: 'Hak Akses',
            icon: Icons.lock_open_rounded,
            route: AppConstants.routePermissions,
          ),
        ],
      ),

      // ── PRODUK & INVENTORI ──
      const SidebarMenuItem(
        title: 'Produk',
        icon: Icons.inventory_2_rounded,
        children: [
          SidebarMenuItem(
            title: 'Daftar Produk',
            icon: Icons.list_alt_rounded,
            route: AppConstants.routeProducts,
          ),
          SidebarMenuItem(
            title: 'Kategori',
            icon: Icons.category_rounded,
            route: AppConstants.routeCategories,
            allowedRoles: [UserRole.superAdmin, UserRole.admin],
          ),
          // Inventori: Super Admin Only
          SidebarMenuItem(
            title: 'Inventori',
            icon: Icons.warehouse_rounded,
            route: AppConstants.routeInventory,
            allowedRoles: [UserRole.superAdmin],
          ),
          SidebarMenuItem(
            title: 'Supplier',
            icon: Icons.local_shipping_rounded,
            route: AppConstants.routeSuppliers,
            allowedRoles: [UserRole.superAdmin, UserRole.admin],
          ),
        ],
      ),

      // ── PENJUALAN ──
      const SidebarMenuItem(
        title: 'Pesanan',
        icon: Icons.shopping_cart_rounded,
        route: AppConstants.routeOrders,
        badge: 'New',
      ),

      const SidebarMenuItem(
        title: 'Pengiriman',
        icon: Icons.local_shipping_rounded,
        route: AppConstants.routeShipping,
        allowedRoles: [UserRole.superAdmin, UserRole.admin],
      ),

      const SidebarMenuItem(
        title: 'Diskon & Voucher',
        icon: Icons.local_offer_rounded,
        route: AppConstants.routeDiscounts,
        allowedRoles: [UserRole.superAdmin, UserRole.admin],
      ),

      const SidebarMenuItem(
        title: 'Review & Rating',
        icon: Icons.star_rounded,
        route: AppConstants.routeReviews,
        allowedRoles: [UserRole.superAdmin, UserRole.admin],
      ),

      // ── KEUANGAN ──
      const SidebarMenuItem(
        title: 'Keuangan',
        icon: Icons.account_balance_wallet_rounded,
        allowedRoles: [UserRole.superAdmin, UserRole.admin],
        children: [
          SidebarMenuItem(
            title: 'Ringkasan Keuangan',
            icon: Icons.summarize_rounded,
            route: AppConstants.routeFinance,
          ),
          SidebarMenuItem(
            title: 'Transaksi',
            icon: Icons.receipt_long_rounded,
            route: '/finance/transactions',
          ),
          SidebarMenuItem(
            title: 'Tagihan',
            icon: Icons.request_quote_rounded,
            route: '/finance/invoices',
          ),
        ],
      ),

      // ── LAPORAN & ANALITIK ──
      const SidebarMenuItem(
        title: 'Laporan',
        icon: FontAwesomeIcons.chartBar,
        allowedRoles: [UserRole.superAdmin, UserRole.admin],
        children: [
          SidebarMenuItem(
            title: 'Laporan Penjualan',
            icon: Icons.trending_up_rounded,
            route: AppConstants.routeReports,
          ),
          SidebarMenuItem(
            title: 'Laporan Keuangan',
            icon: Icons.bar_chart_rounded,
            route: '/reports/finance',
          ),
          SidebarMenuItem(
            title: 'Laporan Inventori',
            icon: Icons.inventory_rounded,
            route: '/reports/inventory',
          ),
          SidebarMenuItem(
            title: 'Laporan Pengguna',
            icon: Icons.people_outline_rounded,
            route: '/reports/users',
          ),
        ],
      ),

      const SidebarMenuItem(
        title: 'Analitik',
        icon: Icons.analytics_rounded,
        route: AppConstants.routeAnalytics,
        isBeta: true,
        allowedRoles: [UserRole.superAdmin, UserRole.admin],
      ),

      // ── NOTIFIKASI & SUPPORT ──
      const SidebarMenuItem(
        title: 'Notifikasi',
        icon: Icons.notifications_rounded,
        route: AppConstants.routeNotifications,
        badge: '4',
      ),

      const SidebarMenuItem(
        title: 'Tiket Dukungan',
        icon: Icons.support_agent_rounded,
        route: AppConstants.routeSupport,
        badge: '3',
      ),

      // ── SISTEM (Super Admin Only) ──
      const SidebarMenuItem(
        title: 'Sistem',
        icon: Icons.settings_applications_rounded,
        allowedRoles: [UserRole.superAdmin],
        children: [
          SidebarMenuItem(
            title: 'Log Audit',
            icon: Icons.history_rounded,
            route: AppConstants.routeAuditLogs,
            allowedRoles: [UserRole.superAdmin],
          ),
          SidebarMenuItem(
            title: 'Log Sistem',
            icon: Icons.terminal_rounded,
            route: AppConstants.routeSystemLogs,
            allowedRoles: [UserRole.superAdmin],
          ),
          SidebarMenuItem(
            title: 'Backup & Restore',
            icon: Icons.backup_rounded,
            route: AppConstants.routeBackup,
            allowedRoles: [UserRole.superAdmin],
          ),
          SidebarMenuItem(
            title: 'Pengaturan Sistem',
            icon: Icons.tune_rounded,
            route: AppConstants.routeSettings,
            allowedRoles: [UserRole.superAdmin],
          ),
        ],
      ),

      // ── AKUN ──
      const SidebarMenuItem(
        title: 'Profil Saya',
        icon: Icons.account_circle_rounded,
        route: AppConstants.routeProfile,
      ),
    ];
  }

  List<SidebarMenuItem> _getFilteredMenus(UserRole role) {
    return _allMenus.where((m) => m.allowedRoles.contains(role)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final role = auth.currentUser?.role ?? UserRole.user;
    final filteredMenus = _getFilteredMenus(role);
    final currentRoute = GoRouterState.of(context).matchedLocation;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: widget.isCollapsed ? 72 : 260,
      color: AppTheme.sidebarBg,
      child: Column(
        children: [
          _buildLogo(),
          if (!widget.isCollapsed) _buildUserCard(auth),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              children: [
                if (!widget.isCollapsed) _buildSectionLabel('MENU UTAMA'),
                ...filteredMenus
                    .map((menu) => _buildMenuItem(menu, currentRoute, role)),
              ],
            ),
          ),
          _buildLogoutButton(auth),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      height: 64,
      padding: EdgeInsets.symmetric(
        horizontal: widget.isCollapsed ? 0 : 20,
      ),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFF2D3348), width: 1)),
      ),
      child: widget.isCollapsed
          // ── Collapsed: tombol buka di tengah ──
          ? Center(
              child: IconButton(
                onPressed: widget.onToggle,
                tooltip: 'Buka Sidebar',
                icon: const Icon(
                  Icons.menu_rounded,
                  color: AppTheme.sidebarText,
                  size: 22,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.06),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            )
          // ── Expanded: logo + nama + tombol tutup ──
          : Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.bolt_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'AdminPanel',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Text(
                        'Pro',
                        style: TextStyle(
                          color: AppTheme.secondaryColor.withOpacity(0.8),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                // Tombol tutup sidebar
                IconButton(
                  onPressed: widget.onToggle,
                  tooltip: 'Tutup Sidebar',
                  icon: const Icon(
                    Icons.menu_open_rounded,
                    color: AppTheme.sidebarText,
                    size: 20,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
    );
  }

  Widget _buildUserCard(AuthProvider auth) {
    final user = auth.currentUser;
    if (user == null) return const SizedBox();

    Color roleColor;
    String roleLabel;
    switch (user.role) {
      case UserRole.superAdmin:
        roleColor = AppTheme.superAdminColor;
        roleLabel = 'Super Admin';
        break;
      case UserRole.admin:
        roleColor = AppTheme.adminColor;
        roleLabel = 'Admin';
        break;
      default:
        roleColor = AppTheme.userColor;
        roleLabel = 'User';
    }

    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: roleColor.withOpacity(0.2),
            child: Text(
              user.name.substring(0, 1).toUpperCase(),
              style: TextStyle(
                  color: roleColor, fontWeight: FontWeight.w700, fontSize: 16),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: roleColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: roleColor.withOpacity(0.3)),
                  ),
                  child: Text(
                    roleLabel,
                    style: TextStyle(
                        color: roleColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 6, top: 8),
      child: Text(
        label,
        style: const TextStyle(
          color: AppTheme.textMuted,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildMenuItem(
      SidebarMenuItem menu, String currentRoute, UserRole role) {
    final hasChildren = menu.children != null && menu.children!.isNotEmpty;
    final filteredChildren =
        menu.children?.where((c) => c.allowedRoles.contains(role)).toList();
    final isActive = menu.route != null && currentRoute.startsWith(menu.route!);
    final isExpanded = _expandedGroup == menu.title;

    if (widget.isCollapsed) {
      return Tooltip(
        message: menu.title,
        preferBelow: false,
        child: _buildCollapsedTile(menu, isActive),
      );
    }

    if (hasChildren && filteredChildren!.isNotEmpty) {
      return _buildExpandableItem(
          menu, filteredChildren, currentRoute, isExpanded);
    }

    return _buildRegularTile(menu, isActive);
  }

  Widget _buildCollapsedTile(SidebarMenuItem menu, bool isActive) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      child: IconButton(
        onPressed: () {
          if (menu.route != null) context.go(menu.route!);
        },
        icon: Icon(
          menu.icon,
          color: isActive ? AppTheme.secondaryColor : AppTheme.sidebarText,
          size: 22,
        ),
        style: IconButton.styleFrom(
          backgroundColor: isActive
              ? AppTheme.secondaryColor.withOpacity(0.15)
              : Colors.transparent,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  Widget _buildRegularTile(SidebarMenuItem menu, bool isActive) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        leading: Icon(
          menu.icon,
          color: isActive ? AppTheme.secondaryColor : AppTheme.sidebarText,
          size: 20,
        ),
        title: Text(
          menu.title,
          style: TextStyle(
            color: isActive ? Colors.white : AppTheme.sidebarText,
            fontSize: 13.5,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (menu.isBeta)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.warningColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'BETA',
                  style: TextStyle(
                    color: AppTheme.warningColor,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            if (menu.badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.errorColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  menu.badge!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        tileColor: isActive
            ? AppTheme.secondaryColor.withOpacity(0.15)
            : Colors.transparent,
        selectedTileColor: AppTheme.secondaryColor.withOpacity(0.15),
        selected: isActive,
        onTap: () {
          if (menu.route != null) context.go(menu.route!);
        },
      ),
    );
  }

  Widget _buildExpandableItem(
    SidebarMenuItem menu,
    List<SidebarMenuItem> children,
    String currentRoute,
    bool isExpanded,
  ) {
    final isAnyChildActive = children.any(
      (c) => c.route != null && currentRoute.startsWith(c.route!),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(vertical: 2),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            leading: Icon(
              menu.icon,
              color: isAnyChildActive
                  ? AppTheme.secondaryColor
                  : AppTheme.sidebarText,
              size: 20,
            ),
            title: Text(
              menu.title,
              style: TextStyle(
                color: isAnyChildActive ? Colors.white : AppTheme.sidebarText,
                fontSize: 13.5,
                fontWeight:
                    isAnyChildActive ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
            trailing: Icon(
              isExpanded
                  ? Icons.keyboard_arrow_up_rounded
                  : Icons.keyboard_arrow_down_rounded,
              color: AppTheme.sidebarText,
              size: 18,
            ),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            tileColor: isAnyChildActive
                ? AppTheme.secondaryColor.withOpacity(0.1)
                : Colors.transparent,
            onTap: () {
              setState(() {
                _expandedGroup = isExpanded ? null : menu.title;
              });
            },
          ),
        ),
        if (isExpanded)
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Column(
              children: children.map((child) {
                final isChildActive = child.route != null &&
                    currentRoute.startsWith(child.route!);
                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 1),
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                    leading: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: isChildActive
                            ? AppTheme.secondaryColor
                            : AppTheme.sidebarText,
                        shape: BoxShape.circle,
                      ),
                    ),
                    title: Text(
                      child.title,
                      style: TextStyle(
                        color:
                            isChildActive ? Colors.white : AppTheme.sidebarText,
                        fontSize: 13,
                        fontWeight:
                            isChildActive ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    tileColor: isChildActive
                        ? AppTheme.secondaryColor.withOpacity(0.12)
                        : Colors.transparent,
                    dense: true,
                    onTap: () {
                      if (child.route != null) context.go(child.route!);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  Widget _buildLogoutButton(AuthProvider auth) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: widget.isCollapsed
          ? IconButton(
              onPressed: () => _confirmLogout(auth),
              icon: const Icon(Icons.logout_rounded,
                  color: AppTheme.errorColor, size: 20),
              tooltip: 'Keluar',
            )
          : ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              leading: const Icon(Icons.logout_rounded,
                  color: AppTheme.errorColor, size: 20),
              title: const Text(
                'Keluar',
                style: TextStyle(
                    color: AppTheme.errorColor,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500),
              ),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              onTap: () => _confirmLogout(auth),
            ),
    );
  }

  void _confirmLogout(AuthProvider auth) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Keluar'),
        content: const Text('Apakah Anda yakin ingin keluar dari aplikasi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              auth.logout();
            },
            style:
                ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}

// // lib/presentation/widgets/sidebar/app_sidebar.dart
// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:provider/provider.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// import '../../../core/constants/app_constants.dart';
// import '../../../core/theme/app_theme.dart';
// import '../../../data/providers/auth_provider.dart';
// import '../../../data/models/user_model.dart';

// class SidebarMenuItem {
//   final String title;
//   final IconData icon;
//   final String? route;
//   final List<SidebarMenuItem>? children;
//   final List<UserRole> allowedRoles;
//   final String? badge;
//   final bool isBeta;

//   const SidebarMenuItem({
//     required this.title,
//     required this.icon,
//     this.route,
//     this.children,
//     this.allowedRoles = const [
//       UserRole.superAdmin,
//       UserRole.admin,
//       UserRole.user
//     ],
//     this.badge,
//     this.isBeta = false,
//   });
// }

// class AppSidebar extends StatefulWidget {
//   final bool isCollapsed;
//   final VoidCallback onToggle;

//   const AppSidebar({
//     super.key,
//     required this.isCollapsed,
//     required this.onToggle,
//   });

//   @override
//   State<AppSidebar> createState() => _AppSidebarState();
// }

// class _AppSidebarState extends State<AppSidebar> {
//   String? _expandedGroup;
//   late List<SidebarMenuItem> _allMenus;

//   @override
//   void initState() {
//     super.initState();
//     _buildMenus();
//   }

//   void _buildMenus() {
//     _allMenus = [
//       // ── MAIN ──
//       const SidebarMenuItem(
//         title: 'Dashboard',
//         icon: Icons.dashboard_rounded,
//         route: AppConstants.routeDashboard,
//       ),

//       // ── MANAJEMEN PENGGUNA ──
//       const SidebarMenuItem(
//         title: 'Pengguna',
//         icon: Icons.people_rounded,
//         allowedRoles: [UserRole.superAdmin, UserRole.admin],
//         children: [
//           SidebarMenuItem(
//             title: 'Semua Pengguna',
//             icon: Icons.person_rounded,
//             route: AppConstants.routeUsers,
//           ),
//           SidebarMenuItem(
//             title: 'Administrator',
//             icon: Icons.admin_panel_settings_rounded,
//             route: AppConstants.routeAdmins,
//             allowedRoles: [UserRole.superAdmin],
//           ),
//           SidebarMenuItem(
//             title: 'Pelanggan',
//             icon: Icons.people_alt_rounded,
//             route: AppConstants.routeCustomers,
//           ),
//         ],
//       ),

//       const SidebarMenuItem(
//         title: 'Role & Hak Akses',
//         icon: Icons.security_rounded,
//         allowedRoles: [UserRole.superAdmin],
//         children: [
//           SidebarMenuItem(
//             title: 'Manajemen Role',
//             icon: Icons.badge_rounded,
//             route: AppConstants.routeRoles,
//           ),
//           SidebarMenuItem(
//             title: 'Hak Akses',
//             icon: Icons.lock_open_rounded,
//             route: AppConstants.routePermissions,
//           ),
//         ],
//       ),

//       // ── PRODUK & INVENTORI ──
//       const SidebarMenuItem(
//         title: 'Produk',
//         icon: Icons.inventory_2_rounded,
//         children: [
//           SidebarMenuItem(
//             title: 'Daftar Produk',
//             icon: Icons.list_alt_rounded,
//             route: AppConstants.routeProducts,
//           ),
//           SidebarMenuItem(
//             title: 'Kategori',
//             icon: Icons.category_rounded,
//             route: AppConstants.routeCategories,
//             allowedRoles: [UserRole.superAdmin, UserRole.admin],
//           ),
//           SidebarMenuItem(
//             title: 'Inventori',
//             icon: Icons.warehouse_rounded,
//             route: AppConstants.routeInventory,
//             allowedRoles: [UserRole.superAdmin, UserRole.admin],
//           ),
//           SidebarMenuItem(
//             title: 'Supplier',
//             icon: Icons.local_shipping_rounded,
//             route: AppConstants.routeSuppliers,
//             allowedRoles: [UserRole.superAdmin, UserRole.admin],
//           ),
//         ],
//       ),

//       // ── TRANSAKSI ──
//       const SidebarMenuItem(
//         title: 'Pesanan',
//         icon: Icons.shopping_cart_rounded,
//         route: AppConstants.routeOrders,
//         badge: 'New',
//       ),

//       const SidebarMenuItem(
//         title: 'Keuangan',
//         icon: Icons.account_balance_wallet_rounded,
//         allowedRoles: [UserRole.superAdmin, UserRole.admin],
//         children: [
//           SidebarMenuItem(
//             title: 'Ringkasan Keuangan',
//             icon: Icons.summarize_rounded,
//             route: AppConstants.routeFinance,
//           ),
//           SidebarMenuItem(
//             title: 'Transaksi',
//             icon: Icons.receipt_long_rounded,
//             route: '/finance/transactions',
//           ),
//           SidebarMenuItem(
//             title: 'Tagihan',
//             icon: Icons.request_quote_rounded,
//             route: '/finance/invoices',
//           ),
//         ],
//       ),

//       // ── ANALITIK ──
//       const SidebarMenuItem(
//         title: 'Laporan',
//         icon: FontAwesomeIcons.chartBar,
//         allowedRoles: [UserRole.superAdmin, UserRole.admin],
//         children: [
//           SidebarMenuItem(
//             title: 'Laporan Penjualan',
//             icon: Icons.trending_up_rounded,
//             route: AppConstants.routeReports,
//           ),
//           SidebarMenuItem(
//             title: 'Laporan Keuangan',
//             icon: Icons.bar_chart_rounded,
//             route: '/reports/finance',
//           ),
//           SidebarMenuItem(
//             title: 'Laporan Inventori',
//             icon: Icons.inventory_rounded,
//             route: '/reports/inventory',
//           ),
//           SidebarMenuItem(
//             title: 'Laporan Pengguna',
//             icon: Icons.people_outline_rounded,
//             route: '/reports/users',
//           ),
//         ],
//       ),

//       const SidebarMenuItem(
//         title: 'Analitik',
//         icon: Icons.analytics_rounded,
//         route: AppConstants.routeAnalytics,
//         isBeta: true,
//         allowedRoles: [UserRole.superAdmin, UserRole.admin],
//       ),

//       // ── DUKUNGAN ──
//       const SidebarMenuItem(
//         title: 'Tiket Dukungan',
//         icon: Icons.support_agent_rounded,
//         route: AppConstants.routeSupport,
//         badge: '3',
//       ),

//       // ── SISTEM (Super Admin Only) ──
//       const SidebarMenuItem(
//         title: 'Sistem',
//         icon: Icons.settings_applications_rounded,
//         allowedRoles: [UserRole.superAdmin],
//         children: [
//           SidebarMenuItem(
//             title: 'Log Audit',
//             icon: Icons.history_rounded,
//             route: AppConstants.routeAuditLogs,
//             allowedRoles: [UserRole.superAdmin],
//           ),
//           SidebarMenuItem(
//             title: 'Log Sistem',
//             icon: Icons.terminal_rounded,
//             route: AppConstants.routeSystemLogs,
//             allowedRoles: [UserRole.superAdmin],
//           ),
//           SidebarMenuItem(
//             title: 'Backup & Restore',
//             icon: Icons.backup_rounded,
//             route: AppConstants.routeBackup,
//             allowedRoles: [UserRole.superAdmin],
//           ),
//           SidebarMenuItem(
//             title: 'Notifikasi Sistem',
//             icon: Icons.notifications_active_rounded,
//             route: AppConstants.routeNotifications,
//           ),
//           SidebarMenuItem(
//             title: 'Pengaturan Sistem',
//             icon: Icons.tune_rounded,
//             route: AppConstants.routeSettings,
//             allowedRoles: [UserRole.superAdmin],
//           ),
//         ],
//       ),

//       // ── AKUN ──
//       const SidebarMenuItem(
//         title: 'Profil Saya',
//         icon: Icons.account_circle_rounded,
//         route: AppConstants.routeProfile,
//       ),
//     ];
//   }

//   List<SidebarMenuItem> _getFilteredMenus(UserRole role) {
//     return _allMenus.where((m) => m.allowedRoles.contains(role)).toList();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final auth = context.watch<AuthProvider>();
//     final role = auth.currentUser?.role ?? UserRole.user;
//     final filteredMenus = _getFilteredMenus(role);
//     final currentRoute = GoRouterState.of(context).matchedLocation;

//     return AnimatedContainer(
//       duration: const Duration(milliseconds: 250),
//       width: widget.isCollapsed ? 72 : 260,
//       color: AppTheme.sidebarBg,
//       child: Column(
//         children: [
//           _buildLogo(),
//           if (!widget.isCollapsed) _buildUserCard(auth),
//           const SizedBox(height: 8),
//           Expanded(
//             child: ListView(
//               padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
//               children: [
//                 if (!widget.isCollapsed) _buildSectionLabel('MENU UTAMA'),
//                 ...filteredMenus
//                     .map((menu) => _buildMenuItem(menu, currentRoute, role)),
//               ],
//             ),
//           ),
//           _buildLogoutButton(auth),
//           const SizedBox(height: 8),
//         ],
//       ),
//     );
//   }

//   Widget _buildLogo() {
//     return Container(
//       height: 64,
//       padding: EdgeInsets.symmetric(
//         horizontal: widget.isCollapsed ? 0 : 20,
//       ),
//       decoration: const BoxDecoration(
//         border: Border(bottom: BorderSide(color: Color(0xFF2D3348), width: 1)),
//       ),
//       child: widget.isCollapsed
//           // ── Collapsed: tombol buka di tengah ──
//           ? Center(
//               child: IconButton(
//                 onPressed: widget.onToggle,
//                 tooltip: 'Buka Sidebar',
//                 icon: const Icon(
//                   Icons.menu_rounded,
//                   color: AppTheme.sidebarText,
//                   size: 22,
//                 ),
//                 style: IconButton.styleFrom(
//                   backgroundColor: Colors.white.withOpacity(0.06),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                 ),
//               ),
//             )
//           // ── Expanded: logo + nama + tombol tutup ──
//           : Row(
//               children: [
//                 Container(
//                   width: 36,
//                   height: 36,
//                   decoration: BoxDecoration(
//                     gradient: AppTheme.primaryGradient,
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   child: const Icon(
//                     Icons.bolt_rounded,
//                     color: Colors.white,
//                     size: 20,
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text(
//                         'AdminPanel',
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 15,
//                           fontWeight: FontWeight.w700,
//                           letterSpacing: 0.5,
//                         ),
//                       ),
//                       Text(
//                         'Pro',
//                         style: TextStyle(
//                           color: AppTheme.secondaryColor.withOpacity(0.8),
//                           fontSize: 11,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 // Tombol tutup sidebar
//                 IconButton(
//                   onPressed: widget.onToggle,
//                   tooltip: 'Tutup Sidebar',
//                   icon: const Icon(
//                     Icons.menu_open_rounded,
//                     color: AppTheme.sidebarText,
//                     size: 20,
//                   ),
//                   padding: EdgeInsets.zero,
//                   constraints: const BoxConstraints(),
//                 ),
//               ],
//             ),
//     );
//   }

//   Widget _buildUserCard(AuthProvider auth) {
//     final user = auth.currentUser;
//     if (user == null) return const SizedBox();

//     Color roleColor;
//     String roleLabel;
//     switch (user.role) {
//       case UserRole.superAdmin:
//         roleColor = AppTheme.superAdminColor;
//         roleLabel = 'Super Admin';
//         break;
//       case UserRole.admin:
//         roleColor = AppTheme.adminColor;
//         roleLabel = 'Admin';
//         break;
//       default:
//         roleColor = AppTheme.userColor;
//         roleLabel = 'User';
//     }

//     return Container(
//       margin: const EdgeInsets.all(12),
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.05),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.white.withOpacity(0.08)),
//       ),
//       child: Row(
//         children: [
//           CircleAvatar(
//             radius: 20,
//             backgroundColor: roleColor.withOpacity(0.2),
//             child: Text(
//               user.name.substring(0, 1).toUpperCase(),
//               style: TextStyle(
//                   color: roleColor, fontWeight: FontWeight.w700, fontSize: 16),
//             ),
//           ),
//           const SizedBox(width: 10),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   user.name,
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontSize: 13,
//                     fontWeight: FontWeight.w600,
//                   ),
//                   overflow: TextOverflow.ellipsis,
//                 ),
//                 const SizedBox(height: 2),
//                 Container(
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
//                   decoration: BoxDecoration(
//                     color: roleColor.withOpacity(0.15),
//                     borderRadius: BorderRadius.circular(4),
//                     border: Border.all(color: roleColor.withOpacity(0.3)),
//                   ),
//                   child: Text(
//                     roleLabel,
//                     style: TextStyle(
//                         color: roleColor,
//                         fontSize: 10,
//                         fontWeight: FontWeight.w600),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSectionLabel(String label) {
//     return Padding(
//       padding: const EdgeInsets.only(left: 8, bottom: 6, top: 8),
//       child: Text(
//         label,
//         style: const TextStyle(
//           color: AppTheme.textMuted,
//           fontSize: 10,
//           fontWeight: FontWeight.w700,
//           letterSpacing: 1.2,
//         ),
//       ),
//     );
//   }

//   Widget _buildMenuItem(
//       SidebarMenuItem menu, String currentRoute, UserRole role) {
//     final hasChildren = menu.children != null && menu.children!.isNotEmpty;
//     final filteredChildren =
//         menu.children?.where((c) => c.allowedRoles.contains(role)).toList();
//     final isActive = menu.route != null && currentRoute.startsWith(menu.route!);
//     final isExpanded = _expandedGroup == menu.title;

//     if (widget.isCollapsed) {
//       return Tooltip(
//         message: menu.title,
//         preferBelow: false,
//         child: _buildCollapsedTile(menu, isActive),
//       );
//     }

//     if (hasChildren && filteredChildren!.isNotEmpty) {
//       return _buildExpandableItem(
//           menu, filteredChildren, currentRoute, isExpanded);
//     }

//     return _buildRegularTile(menu, isActive);
//   }

//   Widget _buildCollapsedTile(SidebarMenuItem menu, bool isActive) {
//     return Container(
//       margin: const EdgeInsets.symmetric(vertical: 2),
//       child: IconButton(
//         onPressed: () {
//           if (menu.route != null) context.go(menu.route!);
//         },
//         icon: Icon(
//           menu.icon,
//           color: isActive ? AppTheme.secondaryColor : AppTheme.sidebarText,
//           size: 22,
//         ),
//         style: IconButton.styleFrom(
//           backgroundColor: isActive
//               ? AppTheme.secondaryColor.withOpacity(0.15)
//               : Colors.transparent,
//           shape:
//               RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//         ),
//       ),
//     );
//   }

//   Widget _buildRegularTile(SidebarMenuItem menu, bool isActive) {
//     return Container(
//       margin: const EdgeInsets.symmetric(vertical: 2),
//       child: ListTile(
//         contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
//         leading: Icon(
//           menu.icon,
//           color: isActive ? AppTheme.secondaryColor : AppTheme.sidebarText,
//           size: 20,
//         ),
//         title: Text(
//           menu.title,
//           style: TextStyle(
//             color: isActive ? Colors.white : AppTheme.sidebarText,
//             fontSize: 13.5,
//             fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
//           ),
//         ),
//         trailing: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             if (menu.isBeta)
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
//                 decoration: BoxDecoration(
//                   color: AppTheme.warningColor.withOpacity(0.15),
//                   borderRadius: BorderRadius.circular(4),
//                 ),
//                 child: Text(
//                   'BETA',
//                   style: TextStyle(
//                     color: AppTheme.warningColor,
//                     fontSize: 9,
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//               ),
//             if (menu.badge != null)
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
//                 decoration: BoxDecoration(
//                   color: AppTheme.errorColor,
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: Text(
//                   menu.badge!,
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontSize: 10,
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//               ),
//           ],
//         ),
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//         tileColor: isActive
//             ? AppTheme.secondaryColor.withOpacity(0.15)
//             : Colors.transparent,
//         selectedTileColor: AppTheme.secondaryColor.withOpacity(0.15),
//         selected: isActive,
//         onTap: () {
//           if (menu.route != null) context.go(menu.route!);
//         },
//       ),
//     );
//   }

//   Widget _buildExpandableItem(
//     SidebarMenuItem menu,
//     List<SidebarMenuItem> children,
//     String currentRoute,
//     bool isExpanded,
//   ) {
//     final isAnyChildActive = children.any(
//       (c) => c.route != null && currentRoute.startsWith(c.route!),
//     );

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Container(
//           margin: const EdgeInsets.symmetric(vertical: 2),
//           child: ListTile(
//             contentPadding:
//                 const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
//             leading: Icon(
//               menu.icon,
//               color: isAnyChildActive
//                   ? AppTheme.secondaryColor
//                   : AppTheme.sidebarText,
//               size: 20,
//             ),
//             title: Text(
//               menu.title,
//               style: TextStyle(
//                 color: isAnyChildActive ? Colors.white : AppTheme.sidebarText,
//                 fontSize: 13.5,
//                 fontWeight:
//                     isAnyChildActive ? FontWeight.w600 : FontWeight.w400,
//               ),
//             ),
//             trailing: Icon(
//               isExpanded
//                   ? Icons.keyboard_arrow_up_rounded
//                   : Icons.keyboard_arrow_down_rounded,
//               color: AppTheme.sidebarText,
//               size: 18,
//             ),
//             shape:
//                 RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//             tileColor: isAnyChildActive
//                 ? AppTheme.secondaryColor.withOpacity(0.1)
//                 : Colors.transparent,
//             onTap: () {
//               setState(() {
//                 _expandedGroup = isExpanded ? null : menu.title;
//               });
//             },
//           ),
//         ),
//         if (isExpanded)
//           Padding(
//             padding: const EdgeInsets.only(left: 16),
//             child: Column(
//               children: children.map((child) {
//                 final isChildActive = child.route != null &&
//                     currentRoute.startsWith(child.route!);
//                 return Container(
//                   margin: const EdgeInsets.symmetric(vertical: 1),
//                   child: ListTile(
//                     contentPadding:
//                         const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
//                     leading: Container(
//                       width: 6,
//                       height: 6,
//                       decoration: BoxDecoration(
//                         color: isChildActive
//                             ? AppTheme.secondaryColor
//                             : AppTheme.sidebarText,
//                         shape: BoxShape.circle,
//                       ),
//                     ),
//                     title: Text(
//                       child.title,
//                       style: TextStyle(
//                         color:
//                             isChildActive ? Colors.white : AppTheme.sidebarText,
//                         fontSize: 13,
//                         fontWeight:
//                             isChildActive ? FontWeight.w600 : FontWeight.w400,
//                       ),
//                     ),
//                     shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(8)),
//                     tileColor: isChildActive
//                         ? AppTheme.secondaryColor.withOpacity(0.12)
//                         : Colors.transparent,
//                     dense: true,
//                     onTap: () {
//                       if (child.route != null) context.go(child.route!);
//                     },
//                   ),
//                 );
//               }).toList(),
//             ),
//           ),
//       ],
//     );
//   }

//   Widget _buildLogoutButton(AuthProvider auth) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       child: widget.isCollapsed
//           ? IconButton(
//               onPressed: () => _confirmLogout(auth),
//               icon: const Icon(Icons.logout_rounded,
//                   color: AppTheme.errorColor, size: 20),
//               tooltip: 'Keluar',
//             )
//           : ListTile(
//               contentPadding: const EdgeInsets.symmetric(horizontal: 12),
//               leading: const Icon(Icons.logout_rounded,
//                   color: AppTheme.errorColor, size: 20),
//               title: const Text(
//                 'Keluar',
//                 style: TextStyle(
//                     color: AppTheme.errorColor,
//                     fontSize: 13.5,
//                     fontWeight: FontWeight.w500),
//               ),
//               shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(10)),
//               onTap: () => _confirmLogout(auth),
//             ),
//     );
//   }

//   void _confirmLogout(AuthProvider auth) {
//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('Konfirmasi Keluar'),
//         content: const Text('Apakah Anda yakin ingin keluar dari aplikasi?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx),
//             child: const Text('Batal'),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               Navigator.pop(ctx);
//               auth.logout();
//             },
//             style:
//                 ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor),
//             child: const Text('Keluar'),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // lib/presentation/widgets/sidebar/app_sidebar.dart
// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:provider/provider.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// import '../../../core/constants/app_constants.dart';
// import '../../../core/theme/app_theme.dart';
// import '../../../data/providers/auth_provider.dart';
// import '../../../data/models/user_model.dart';

// class SidebarMenuItem {
//   final String title;
//   final IconData icon;
//   final String? route;
//   final List<SidebarMenuItem>? children;
//   final List<UserRole> allowedRoles;
//   final String? badge;
//   final bool isBeta;

//   const SidebarMenuItem({
//     required this.title,
//     required this.icon,
//     this.route,
//     this.children,
//     this.allowedRoles = const [
//       UserRole.superAdmin,
//       UserRole.admin,
//       UserRole.user
//     ],
//     this.badge,
//     this.isBeta = false,
//   });
// }

// class AppSidebar extends StatefulWidget {
//   final bool isCollapsed;
//   final VoidCallback onToggle;

//   const AppSidebar({
//     super.key,
//     required this.isCollapsed,
//     required this.onToggle,
//   });

//   @override
//   State<AppSidebar> createState() => _AppSidebarState();
// }

// class _AppSidebarState extends State<AppSidebar> {
//   String? _expandedGroup;
//   late List<SidebarMenuItem> _allMenus;

//   @override
//   void initState() {
//     super.initState();
//     _buildMenus();
//   }

//   void _buildMenus() {
//     _allMenus = [
//       // ── MAIN ──
//       const SidebarMenuItem(
//         title: 'Dashboard',
//         icon: Icons.dashboard_rounded,
//         route: AppConstants.routeDashboard,
//       ),

//       // ── MANAJEMEN PENGGUNA ──
//       const SidebarMenuItem(
//         title: 'Pengguna',
//         icon: Icons.people_rounded,
//         allowedRoles: [UserRole.superAdmin, UserRole.admin],
//         children: [
//           SidebarMenuItem(
//             title: 'Semua Pengguna',
//             icon: Icons.person_rounded,
//             route: AppConstants.routeUsers,
//           ),
//           SidebarMenuItem(
//             title: 'Administrator',
//             icon: Icons.admin_panel_settings_rounded,
//             route: AppConstants.routeAdmins,
//             allowedRoles: [UserRole.superAdmin],
//           ),
//           SidebarMenuItem(
//             title: 'Pelanggan',
//             icon: Icons.people_alt_rounded,
//             route: AppConstants.routeCustomers,
//           ),
//         ],
//       ),

//       const SidebarMenuItem(
//         title: 'Role & Hak Akses',
//         icon: Icons.security_rounded,
//         allowedRoles: [UserRole.superAdmin],
//         children: [
//           SidebarMenuItem(
//             title: 'Manajemen Role',
//             icon: Icons.badge_rounded,
//             route: AppConstants.routeRoles,
//           ),
//           SidebarMenuItem(
//             title: 'Hak Akses',
//             icon: Icons.lock_open_rounded,
//             route: AppConstants.routePermissions,
//           ),
//         ],
//       ),

//       // ── PRODUK & INVENTORI ──
//       const SidebarMenuItem(
//         title: 'Produk',
//         icon: Icons.inventory_2_rounded,
//         children: [
//           SidebarMenuItem(
//             title: 'Daftar Produk',
//             icon: Icons.list_alt_rounded,
//             route: AppConstants.routeProducts,
//           ),
//           SidebarMenuItem(
//             title: 'Kategori',
//             icon: Icons.category_rounded,
//             route: AppConstants.routeCategories,
//             allowedRoles: [UserRole.superAdmin, UserRole.admin],
//           ),
//           SidebarMenuItem(
//             title: 'Inventori',
//             icon: Icons.warehouse_rounded,
//             route: AppConstants.routeInventory,
//             allowedRoles: [UserRole.superAdmin, UserRole.admin],
//           ),
//           SidebarMenuItem(
//             title: 'Supplier',
//             icon: Icons.local_shipping_rounded,
//             route: AppConstants.routeSuppliers,
//             allowedRoles: [UserRole.superAdmin, UserRole.admin],
//           ),
//         ],
//       ),

//       // ── TRANSAKSI ──
//       const SidebarMenuItem(
//         title: 'Pesanan',
//         icon: Icons.shopping_cart_rounded,
//         route: AppConstants.routeOrders,
//         badge: 'New',
//       ),

//       const SidebarMenuItem(
//         title: 'Keuangan',
//         icon: Icons.account_balance_wallet_rounded,
//         allowedRoles: [UserRole.superAdmin, UserRole.admin],
//         children: [
//           SidebarMenuItem(
//             title: 'Ringkasan Keuangan',
//             icon: Icons.summarize_rounded,
//             route: AppConstants.routeFinance,
//           ),
//           SidebarMenuItem(
//             title: 'Transaksi',
//             icon: Icons.receipt_long_rounded,
//             route: '/finance/transactions',
//           ),
//           SidebarMenuItem(
//             title: 'Tagihan',
//             icon: Icons.request_quote_rounded,
//             route: '/finance/invoices',
//           ),
//         ],
//       ),

//       // ── ANALITIK ──
//       const SidebarMenuItem(
//         title: 'Laporan',
//         icon: FontAwesomeIcons.chartBar,
//         allowedRoles: [UserRole.superAdmin, UserRole.admin],
//         children: [
//           SidebarMenuItem(
//             title: 'Laporan Penjualan',
//             icon: Icons.trending_up_rounded,
//             route: AppConstants.routeReports,
//           ),
//           SidebarMenuItem(
//             title: 'Laporan Keuangan',
//             icon: Icons.bar_chart_rounded,
//             route: '/reports/finance',
//           ),
//           SidebarMenuItem(
//             title: 'Laporan Inventori',
//             icon: Icons.inventory_rounded,
//             route: '/reports/inventory',
//           ),
//           SidebarMenuItem(
//             title: 'Laporan Pengguna',
//             icon: Icons.people_outline_rounded,
//             route: '/reports/users',
//           ),
//         ],
//       ),

//       const SidebarMenuItem(
//         title: 'Analitik',
//         icon: Icons.analytics_rounded,
//         route: AppConstants.routeAnalytics,
//         isBeta: true,
//         allowedRoles: [UserRole.superAdmin, UserRole.admin],
//       ),

//       // ── DUKUNGAN ──
//       const SidebarMenuItem(
//         title: 'Tiket Dukungan',
//         icon: Icons.support_agent_rounded,
//         route: AppConstants.routeSupport,
//         badge: '3',
//       ),

//       // ── SISTEM (Super Admin Only) ──
//       const SidebarMenuItem(
//         title: 'Sistem',
//         icon: Icons.settings_applications_rounded,
//         allowedRoles: [UserRole.superAdmin],
//         children: [
//           SidebarMenuItem(
//             title: 'Log Audit',
//             icon: Icons.history_rounded,
//             route: AppConstants.routeAuditLogs,
//             allowedRoles: [UserRole.superAdmin],
//           ),
//           SidebarMenuItem(
//             title: 'Log Sistem',
//             icon: Icons.terminal_rounded,
//             route: AppConstants.routeSystemLogs,
//             allowedRoles: [UserRole.superAdmin],
//           ),
//           SidebarMenuItem(
//             title: 'Backup & Restore',
//             icon: Icons.backup_rounded,
//             route: AppConstants.routeBackup,
//             allowedRoles: [UserRole.superAdmin],
//           ),
//           SidebarMenuItem(
//             title: 'Notifikasi Sistem',
//             icon: Icons.notifications_active_rounded,
//             route: AppConstants.routeNotifications,
//           ),
//           SidebarMenuItem(
//             title: 'Pengaturan Sistem',
//             icon: Icons.tune_rounded,
//             route: AppConstants.routeSettings,
//             allowedRoles: [UserRole.superAdmin],
//           ),
//         ],
//       ),

//       // ── AKUN ──
//       const SidebarMenuItem(
//         title: 'Profil Saya',
//         icon: Icons.account_circle_rounded,
//         route: AppConstants.routeProfile,
//       ),
//     ];
//   }

//   List<SidebarMenuItem> _getFilteredMenus(UserRole role) {
//     return _allMenus.where((m) => m.allowedRoles.contains(role)).toList();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final auth = context.watch<AuthProvider>();
//     final role = auth.currentUser?.role ?? UserRole.user;
//     final filteredMenus = _getFilteredMenus(role);
//     final currentRoute = GoRouterState.of(context).matchedLocation;

//     return AnimatedContainer(
//       duration: const Duration(milliseconds: 250),
//       width: widget.isCollapsed ? 72 : 260,
//       color: AppTheme.sidebarBg,
//       child: Column(
//         children: [
//           _buildLogo(),
//           if (!widget.isCollapsed) _buildUserCard(auth),
//           const SizedBox(height: 8),
//           Expanded(
//             child: ListView(
//               padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
//               children: [
//                 if (!widget.isCollapsed) _buildSectionLabel('MENU UTAMA'),
//                 ...filteredMenus
//                     .map((menu) => _buildMenuItem(menu, currentRoute, role)),
//               ],
//             ),
//           ),
//           _buildLogoutButton(auth),
//           const SizedBox(height: 8),
//         ],
//       ),
//     );
//   }

//   Widget _buildLogo() {
//     return Container(
//       height: 64,
//       padding: EdgeInsets.symmetric(
//         horizontal: widget.isCollapsed ? 16 : 20,
//       ),
//       decoration: const BoxDecoration(
//         border: Border(bottom: BorderSide(color: Color(0xFF2D3348), width: 1)),
//       ),
//       child: Row(
//         children: [
//           Container(
//             width: 36,
//             height: 36,
//             decoration: BoxDecoration(
//               gradient: AppTheme.primaryGradient,
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child:
//                 const Icon(Icons.bolt_rounded, color: Colors.white, size: 20),
//           ),
//           if (!widget.isCollapsed) ...[
//             const SizedBox(width: 12),
//             Expanded(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text(
//                     'AdminPanel',
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontSize: 15,
//                       fontWeight: FontWeight.w700,
//                       letterSpacing: 0.5,
//                     ),
//                   ),
//                   Text(
//                     'Pro',
//                     style: TextStyle(
//                       color: AppTheme.secondaryColor.withOpacity(0.8),
//                       fontSize: 11,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             IconButton(
//               onPressed: widget.onToggle,
//               icon: const Icon(Icons.menu_open_rounded,
//                   color: AppTheme.sidebarText, size: 20),
//               padding: EdgeInsets.zero,
//               constraints: const BoxConstraints(),
//             ),
//           ],
//         ],
//       ),
//     );
//   }

//   Widget _buildUserCard(AuthProvider auth) {
//     final user = auth.currentUser;
//     if (user == null) return const SizedBox();

//     Color roleColor;
//     String roleLabel;
//     switch (user.role) {
//       case UserRole.superAdmin:
//         roleColor = AppTheme.superAdminColor;
//         roleLabel = 'Super Admin';
//         break;
//       case UserRole.admin:
//         roleColor = AppTheme.adminColor;
//         roleLabel = 'Admin';
//         break;
//       default:
//         roleColor = AppTheme.userColor;
//         roleLabel = 'User';
//     }

//     return Container(
//       margin: const EdgeInsets.all(12),
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.05),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.white.withOpacity(0.08)),
//       ),
//       child: Row(
//         children: [
//           CircleAvatar(
//             radius: 20,
//             backgroundColor: roleColor.withOpacity(0.2),
//             child: Text(
//               user.name.substring(0, 1).toUpperCase(),
//               style: TextStyle(
//                   color: roleColor, fontWeight: FontWeight.w700, fontSize: 16),
//             ),
//           ),
//           const SizedBox(width: 10),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   user.name,
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontSize: 13,
//                     fontWeight: FontWeight.w600,
//                   ),
//                   overflow: TextOverflow.ellipsis,
//                 ),
//                 const SizedBox(height: 2),
//                 Container(
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
//                   decoration: BoxDecoration(
//                     color: roleColor.withOpacity(0.15),
//                     borderRadius: BorderRadius.circular(4),
//                     border: Border.all(color: roleColor.withOpacity(0.3)),
//                   ),
//                   child: Text(
//                     roleLabel,
//                     style: TextStyle(
//                         color: roleColor,
//                         fontSize: 10,
//                         fontWeight: FontWeight.w600),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSectionLabel(String label) {
//     return Padding(
//       padding: const EdgeInsets.only(left: 8, bottom: 6, top: 8),
//       child: Text(
//         label,
//         style: const TextStyle(
//           color: AppTheme.textMuted,
//           fontSize: 10,
//           fontWeight: FontWeight.w700,
//           letterSpacing: 1.2,
//         ),
//       ),
//     );
//   }

//   Widget _buildMenuItem(
//       SidebarMenuItem menu, String currentRoute, UserRole role) {
//     final hasChildren = menu.children != null && menu.children!.isNotEmpty;
//     final filteredChildren =
//         menu.children?.where((c) => c.allowedRoles.contains(role)).toList();
//     final isActive = menu.route != null && currentRoute.startsWith(menu.route!);
//     final isExpanded = _expandedGroup == menu.title;

//     if (widget.isCollapsed) {
//       return Tooltip(
//         message: menu.title,
//         preferBelow: false,
//         child: _buildCollapsedTile(menu, isActive),
//       );
//     }

//     if (hasChildren && filteredChildren!.isNotEmpty) {
//       return _buildExpandableItem(
//           menu, filteredChildren, currentRoute, isExpanded);
//     }

//     return _buildRegularTile(menu, isActive);
//   }

//   Widget _buildCollapsedTile(SidebarMenuItem menu, bool isActive) {
//     return Container(
//       margin: const EdgeInsets.symmetric(vertical: 2),
//       child: IconButton(
//         onPressed: () {
//           if (menu.route != null) context.go(menu.route!);
//         },
//         icon: Icon(
//           menu.icon,
//           color: isActive ? AppTheme.secondaryColor : AppTheme.sidebarText,
//           size: 22,
//         ),
//         style: IconButton.styleFrom(
//           backgroundColor: isActive
//               ? AppTheme.secondaryColor.withOpacity(0.15)
//               : Colors.transparent,
//           shape:
//               RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//         ),
//       ),
//     );
//   }

//   Widget _buildRegularTile(SidebarMenuItem menu, bool isActive) {
//     return Container(
//       margin: const EdgeInsets.symmetric(vertical: 2),
//       child: ListTile(
//         contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
//         leading: Icon(
//           menu.icon,
//           color: isActive ? AppTheme.secondaryColor : AppTheme.sidebarText,
//           size: 20,
//         ),
//         title: Text(
//           menu.title,
//           style: TextStyle(
//             color: isActive ? Colors.white : AppTheme.sidebarText,
//             fontSize: 13.5,
//             fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
//           ),
//         ),
//         trailing: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             if (menu.isBeta)
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
//                 decoration: BoxDecoration(
//                   color: AppTheme.warningColor.withOpacity(0.15),
//                   borderRadius: BorderRadius.circular(4),
//                 ),
//                 child: const Text(
//                   'BETA',
//                   style: TextStyle(
//                     color: AppTheme.warningColor,
//                     fontSize: 9,
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//               ),
//             if (menu.badge != null)
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
//                 decoration: BoxDecoration(
//                   color: AppTheme.errorColor,
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: Text(
//                   menu.badge!,
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontSize: 10,
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//               ),
//           ],
//         ),
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//         tileColor: isActive
//             ? AppTheme.secondaryColor.withOpacity(0.15)
//             : Colors.transparent,
//         selectedTileColor: AppTheme.secondaryColor.withOpacity(0.15),
//         selected: isActive,
//         onTap: () {
//           if (menu.route != null) context.go(menu.route!);
//         },
//       ),
//     );
//   }

//   Widget _buildExpandableItem(
//     SidebarMenuItem menu,
//     List<SidebarMenuItem> children,
//     String currentRoute,
//     bool isExpanded,
//   ) {
//     final isAnyChildActive = children.any(
//       (c) => c.route != null && currentRoute.startsWith(c.route!),
//     );

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Container(
//           margin: const EdgeInsets.symmetric(vertical: 2),
//           child: ListTile(
//             contentPadding:
//                 const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
//             leading: Icon(
//               menu.icon,
//               color: isAnyChildActive
//                   ? AppTheme.secondaryColor
//                   : AppTheme.sidebarText,
//               size: 20,
//             ),
//             title: Text(
//               menu.title,
//               style: TextStyle(
//                 color: isAnyChildActive ? Colors.white : AppTheme.sidebarText,
//                 fontSize: 13.5,
//                 fontWeight:
//                     isAnyChildActive ? FontWeight.w600 : FontWeight.w400,
//               ),
//             ),
//             trailing: Icon(
//               isExpanded
//                   ? Icons.keyboard_arrow_up_rounded
//                   : Icons.keyboard_arrow_down_rounded,
//               color: AppTheme.sidebarText,
//               size: 18,
//             ),
//             shape:
//                 RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//             tileColor: isAnyChildActive
//                 ? AppTheme.secondaryColor.withOpacity(0.1)
//                 : Colors.transparent,
//             onTap: () {
//               setState(() {
//                 _expandedGroup = isExpanded ? null : menu.title;
//               });
//             },
//           ),
//         ),
//         if (isExpanded)
//           Padding(
//             padding: const EdgeInsets.only(left: 16),
//             child: Column(
//               children: children.map((child) {
//                 final isChildActive = child.route != null &&
//                     currentRoute.startsWith(child.route!);
//                 return Container(
//                   margin: const EdgeInsets.symmetric(vertical: 1),
//                   child: ListTile(
//                     contentPadding:
//                         const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
//                     leading: Container(
//                       width: 6,
//                       height: 6,
//                       decoration: BoxDecoration(
//                         color: isChildActive
//                             ? AppTheme.secondaryColor
//                             : AppTheme.sidebarText,
//                         shape: BoxShape.circle,
//                       ),
//                     ),
//                     title: Text(
//                       child.title,
//                       style: TextStyle(
//                         color:
//                             isChildActive ? Colors.white : AppTheme.sidebarText,
//                         fontSize: 13,
//                         fontWeight:
//                             isChildActive ? FontWeight.w600 : FontWeight.w400,
//                       ),
//                     ),
//                     shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(8)),
//                     tileColor: isChildActive
//                         ? AppTheme.secondaryColor.withOpacity(0.12)
//                         : Colors.transparent,
//                     dense: true,
//                     onTap: () {
//                       if (child.route != null) context.go(child.route!);
//                     },
//                   ),
//                 );
//               }).toList(),
//             ),
//           ),
//       ],
//     );
//   }

//   Widget _buildLogoutButton(AuthProvider auth) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       child: widget.isCollapsed
//           ? IconButton(
//               onPressed: () => _confirmLogout(auth),
//               icon: const Icon(Icons.logout_rounded,
//                   color: AppTheme.errorColor, size: 20),
//               tooltip: 'Keluar',
//             )
//           : ListTile(
//               contentPadding: const EdgeInsets.symmetric(horizontal: 12),
//               leading: const Icon(Icons.logout_rounded,
//                   color: AppTheme.errorColor, size: 20),
//               title: const Text(
//                 'Keluar',
//                 style: TextStyle(
//                     color: AppTheme.errorColor,
//                     fontSize: 13.5,
//                     fontWeight: FontWeight.w500),
//               ),
//               shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(10)),
//               onTap: () => _confirmLogout(auth),
//             ),
//     );
//   }

//   void _confirmLogout(AuthProvider auth) {
//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('Konfirmasi Keluar'),
//         content: const Text('Apakah Anda yakin ingin keluar dari aplikasi?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx),
//             child: const Text('Batal'),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               Navigator.pop(ctx);
//               auth.logout();
//             },
//             style:
//                 ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor),
//             child: const Text('Keluar'),
//           ),
//         ],
//       ),
//     );
//   }
// }
