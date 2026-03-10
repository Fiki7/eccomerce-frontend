// // lib/presentation/screens/users/user_detail_screen.dart
// import 'package:flutter/material.dart';
// import '../../../core/theme/app_theme.dart';
// import '../../../data/models/user_model.dart';
// import '../../../core/animations/app_animations.dart';
// import 'package:flutter_animate/flutter_animate.dart';

// class UserDetailScreen extends StatelessWidget {
//   final int userId;

//   const UserDetailScreen({super.key, required this.userId});

//   // Dummy data — nanti diganti dengan API call berdasarkan userId
//   UserModel get _user => UserModel(
//         id: userId,
//         name: userId == 1
//             ? 'Budi Santoso'
//             : userId == 2
//                 ? 'Siti Rahayu'
//                 : 'Pengguna #$userId',
//         email: 'user$userId@example.com',
//         phone: '+62 812-3456-789$userId',
//         roleString: userId == 1
//             ? 'super_admin'
//             : userId == 2
//                 ? 'admin'
//                 : 'user',
//         isActive: true,
//         createdAt: '2 Jan 2026',
//         lastLoginAt: '10 menit lalu',
//       );

//   @override
//   Widget build(BuildContext context) {
//     final user = _user;
//     return Animate(
//       effects: const [
//         FadeEffect(duration: Duration(milliseconds: 350)),
//         SlideEffect(
//             begin: Offset(0, 0.03),
//             end: Offset.zero,
//             duration: Duration(milliseconds: 350),
//             curve: Curves.easeOutCubic)
//       ],
//       child: Scaffold(
//         backgroundColor: AppTheme.bgLight,
//         appBar: AppBar(
//           title: Text(user.name),
//           backgroundColor: AppTheme.surfaceLight,
//           foregroundColor: AppTheme.textPrimary,
//           elevation: 0,
//           actions: [
//             IconButton(
//                 icon: const Icon(Icons.edit_outlined),
//                 onPressed: () {},
//                 tooltip: 'Edit Pengguna'),
//             IconButton(
//                 icon: const Icon(Icons.delete_outline,
//                     color: AppTheme.errorColor),
//                 onPressed: () => _showDeleteDialog(context, user),
//                 tooltip: 'Hapus Pengguna'),
//             const SizedBox(width: 8),
//           ],
//         ),
//         body: SingleChildScrollView(
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _ProfileCard(user: user),
//               const SizedBox(height: 20),
//               _InfoCard(user: user),
//               const SizedBox(height: 20),
//               _ActivityCard(user: user),
//               const SizedBox(height: 20),
//               _DangerZoneCard(user: user),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   void _showDeleteDialog(BuildContext context, UserModel user) {
//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('Hapus Pengguna'),
//         content: Text(
//             'Yakin ingin menghapus akun ${user.name}? Tindakan ini tidak dapat dibatalkan.'),
//         actions: [
//           TextButton(
//               onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
//           ElevatedButton(
//             style:
//                 ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor),
//             onPressed: () {
//               Navigator.pop(ctx);
//               Navigator.pop(context);
//             },
//             child: const Text('Hapus', style: TextStyle(color: Colors.white)),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _ProfileCard extends StatelessWidget {
//   final UserModel user;
//   const _ProfileCard({required this.user});

//   @override
//   Widget build(BuildContext context) {
//     final roleColor = user.isSuperAdmin
//         ? const Color(0xFF7C3AED)
//         : user.isAdmin
//             ? AppTheme.secondaryColor
//             : AppTheme.accentColor;
//     final roleLabel = user.isSuperAdmin
//         ? 'Super Admin'
//         : user.isAdmin
//             ? 'Admin'
//             : 'User';

//     return Container(
//       padding: const EdgeInsets.all(24),
//       decoration: BoxDecoration(
//         color: AppTheme.surfaceLight,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: AppTheme.borderLight),
//         boxShadow: [
//           BoxShadow(
//               color: Colors.black.withOpacity(0.04),
//               blurRadius: 8,
//               offset: const Offset(0, 2))
//         ],
//       ),
//       child: Row(
//         children: [
//           _Avatar(name: user.name, roleColor: roleColor, size: 72),
//           const SizedBox(width: 20),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(user.name,
//                     style: const TextStyle(
//                         fontSize: 20,
//                         fontWeight: FontWeight.w800,
//                         color: AppTheme.textPrimary)),
//                 const SizedBox(height: 4),
//                 Text(user.email,
//                     style: const TextStyle(
//                         fontSize: 13, color: AppTheme.textSecondary)),
//                 if (user.phone != null) ...[
//                   const SizedBox(height: 2),
//                   Text(user.phone!,
//                       style: const TextStyle(
//                           fontSize: 13, color: AppTheme.textSecondary)),
//                 ],
//                 const SizedBox(height: 10),
//                 Row(
//                   children: [
//                     _Badge(label: roleLabel, color: roleColor),
//                     const SizedBox(width: 8),
//                     _Badge(
//                       label: user.isActive ? 'Aktif' : 'Non-Aktif',
//                       color: user.isActive
//                           ? AppTheme.successColor
//                           : AppTheme.errorColor,
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _InfoCard extends StatelessWidget {
//   final UserModel user;
//   const _InfoCard({required this.user});

//   @override
//   Widget build(BuildContext context) {
//     return _SectionCard(
//       title: 'Informasi Akun',
//       icon: Icons.info_outline,
//       child: Column(
//         children: [
//           _InfoRow(label: 'ID Pengguna', value: '#${user.id}'),
//           _InfoRow(label: 'Nama Lengkap', value: user.name),
//           _InfoRow(label: 'Email', value: user.email),
//           _InfoRow(label: 'Telepon', value: user.phone ?? '-'),
//           _InfoRow(
//               label: 'Role',
//               value: user.roleString.replaceAll('_', ' ').toUpperCase()),
//           _InfoRow(
//               label: 'Status', value: user.isActive ? 'Aktif' : 'Non-Aktif'),
//           _InfoRow(label: 'Bergabung', value: user.createdAt ?? '-'),
//           _InfoRow(
//               label: 'Login Terakhir',
//               value: user.lastLoginAt ?? '-',
//               isLast: true),
//         ],
//       ),
//     );
//   }
// }

// class _ActivityCard extends StatelessWidget {
//   final UserModel user;
//   const _ActivityCard({required this.user});

//   @override
//   Widget build(BuildContext context) {
//     return _SectionCard(
//       title: 'Aktivitas Terbaru',
//       icon: Icons.history,
//       child: ListView.separated(
//         shrinkWrap: true,
//         physics: const NeverScrollableScrollPhysics(),
//         itemCount: 3,
//         separatorBuilder: (_, __) => const Divider(height: 1),
//         itemBuilder: (_, i) {
//           final activities = [
//             ('Login berhasil', 'IP: 192.168.1.1', '10 menit lalu', Icons.login),
//             ('Update profil', 'Nomor telepon diubah', '2 jam lalu', Icons.edit),
//             ('Login berhasil', 'IP: 192.168.1.1', '1 hari lalu', Icons.login),
//           ];
//           final (title, desc, time, icon) = activities[i];
//           return ListTile(
//             dense: true,
//             leading: Icon(icon, size: 18, color: AppTheme.secondaryColor),
//             title: Text(title,
//                 style:
//                     const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
//             subtitle: Text(desc,
//                 style: const TextStyle(
//                     fontSize: 11, color: AppTheme.textSecondary)),
//             trailing: Text(time,
//                 style: const TextStyle(
//                     fontSize: 11, color: AppTheme.textSecondary)),
//           );
//         },
//       ),
//     );
//   }
// }

// class _DangerZoneCard extends StatelessWidget {
//   final UserModel user;
//   const _DangerZoneCard({required this.user});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: const Color(0xFFFFF5F5),
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: const Color(0xFFFFCDD2)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Row(
//             children: [
//               Icon(Icons.warning_amber_rounded,
//                   color: AppTheme.errorColor, size: 20),
//               SizedBox(width: 8),
//               Text('Zona Berbahaya',
//                   style: TextStyle(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w800,
//                       color: AppTheme.errorColor)),
//             ],
//           ),
//           const SizedBox(height: 16),
//           Row(
//             children: [
//               Expanded(
//                 child: OutlinedButton.icon(
//                   icon: Icon(
//                       user.isActive ? Icons.block : Icons.check_circle_outline,
//                       size: 16),
//                   label: Text(user.isActive ? 'Non-Aktifkan' : 'Aktifkan'),
//                   style: OutlinedButton.styleFrom(
//                     foregroundColor: AppTheme.warningColor,
//                     side: const BorderSide(color: AppTheme.warningColor),
//                   ),
//                   onPressed: () {},
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: OutlinedButton.icon(
//                   icon: const Icon(Icons.delete_outline, size: 16),
//                   label: const Text('Hapus Akun'),
//                   style: OutlinedButton.styleFrom(
//                     foregroundColor: AppTheme.errorColor,
//                     side: const BorderSide(color: AppTheme.errorColor),
//                   ),
//                   onPressed: () {},
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ── Shared Widgets ──────────────────────────────────────────────────────────

// class _Avatar extends StatelessWidget {
//   final String name;
//   final Color roleColor;
//   final double size;
//   const _Avatar({required this.name, required this.roleColor, this.size = 40});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: size,
//       height: size,
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//             colors: [roleColor, roleColor.withOpacity(0.6)],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight),
//         borderRadius: BorderRadius.circular(size * 0.25),
//       ),
//       child: Center(
//         child: Text(name[0].toUpperCase(),
//             style: TextStyle(
//                 color: Colors.white,
//                 fontWeight: FontWeight.w800,
//                 fontSize: size * 0.38)),
//       ),
//     );
//   }
// }

// class _Badge extends StatelessWidget {
//   final String label;
//   final Color color;
//   const _Badge({required this.label, required this.color});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//       decoration: BoxDecoration(
//           color: color.withOpacity(0.1),
//           borderRadius: BorderRadius.circular(20)),
//       child: Text(label,
//           style: TextStyle(
//               fontSize: 11, fontWeight: FontWeight.w700, color: color)),
//     );
//   }
// }

// class _SectionCard extends StatelessWidget {
//   final String title;
//   final IconData icon;
//   final Widget child;
//   const _SectionCard(
//       {required this.title, required this.icon, required this.child});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: AppTheme.surfaceLight,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: AppTheme.borderLight),
//         boxShadow: [
//           BoxShadow(
//               color: Colors.black.withOpacity(0.04),
//               blurRadius: 8,
//               offset: const Offset(0, 2))
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Padding(
//             padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
//             child: Row(
//               children: [
//                 Icon(icon, size: 18, color: AppTheme.secondaryColor),
//                 const SizedBox(width: 8),
//                 Text(title,
//                     style: const TextStyle(
//                         fontSize: 14,
//                         fontWeight: FontWeight.w700,
//                         color: AppTheme.textPrimary)),
//               ],
//             ),
//           ),
//           const SizedBox(height: 12),
//           const Divider(height: 1),
//           child,
//         ],
//       ),
//     );
//   }
// }

// class _InfoRow extends StatelessWidget {
//   final String label;
//   final String value;
//   final bool isLast;
//   const _InfoRow(
//       {required this.label, required this.value, this.isLast = false});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//       decoration: BoxDecoration(
//           border: isLast
//               ? null
//               : Border(bottom: BorderSide(color: AppTheme.borderLight))),
//       child: Row(
//         children: [
//           SizedBox(
//               width: 140,
//               child: Text(label,
//                   style: const TextStyle(
//                       fontSize: 12, color: AppTheme.textSecondary))),
//           Expanded(
//               child: Text(value,
//                   style: const TextStyle(
//                       fontSize: 13,
//                       fontWeight: FontWeight.w600,
//                       color: AppTheme.textPrimary))),
//         ],
//       ),
//     );
//   }
// }
// Lokasi: flutter_app/lib/presentation/screens/users/user_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/providers/user_provider.dart';
import '../../../data/models/user_model.dart';
import '../../../core/animations/app_animations.dart';
import 'package:flutter_animate/flutter_animate.dart';

class UserDetailScreen extends StatefulWidget {
  final int userId;
  const UserDetailScreen({super.key, required this.userId});
  @override
  State<UserDetailScreen> createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProvider>().fetchUserDetail(widget.userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (ctx, prov, _) {
        if (prov.state == UserLoadState.loading && prov.selected == null) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        if (prov.state == UserLoadState.error && prov.selected == null) {
          return Scaffold(
            appBar: AppBar(
                title: const Text('Detail Pengguna'),
                backgroundColor: AppTheme.surfaceLight,
                foregroundColor: AppTheme.textPrimary,
                elevation: 0),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline,
                      size: 48, color: AppTheme.errorColor),
                  const SizedBox(height: 12),
                  Text(prov.error ?? 'Gagal memuat data',
                      style: const TextStyle(color: AppTheme.textMuted)),
                  const SizedBox(height: 12),
                  ElevatedButton(
                      onPressed: () => prov.fetchUserDetail(widget.userId),
                      child: const Text('Coba Lagi')),
                ],
              ),
            ),
          );
        }

        final user = prov.selected!;
        return Animate(
          effects: const [
            FadeEffect(duration: Duration(milliseconds: 350)),
            SlideEffect(
                begin: Offset(0, 0.03),
                end: Offset.zero,
                duration: Duration(milliseconds: 350))
          ],
          child: Scaffold(
            backgroundColor: AppTheme.bgLight,
            appBar: AppBar(
              title: Text(user.name),
              backgroundColor: AppTheme.surfaceLight,
              foregroundColor: AppTheme.textPrimary,
              elevation: 0,
              actions: [
                IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => _showEditDialog(context, prov, user),
                    tooltip: 'Edit'),
                IconButton(
                    icon: const Icon(Icons.delete_outline,
                        color: AppTheme.errorColor),
                    onPressed: () => _showDeleteDialog(context, prov, user),
                    tooltip: 'Hapus'),
                const SizedBox(width: 8),
              ],
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ProfileCard(user: user),
                  const SizedBox(height: 20),
                  _InfoCard(user: user),
                  const SizedBox(height: 20),
                  _RoleCard(user: user, prov: prov),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showEditDialog(
      BuildContext context, UserProvider prov, UserModel user) {
    final nameCtrl = TextEditingController(text: user.name);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Pengguna',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Nama')),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await prov.updateUser(user.id, {'name': nameCtrl.text});
              if (context.mounted)
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Pengguna diperbarui')));
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.secondaryColor,
                foregroundColor: Colors.white),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(
      BuildContext context, UserProvider prov, UserModel user) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Pengguna',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: Text('Yakin hapus pengguna "${user.name}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await prov.deleteUser(user.id);
              if (context.mounted) Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.errorColor,
                foregroundColor: Colors.white),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}

// ── Profile Card ──────────────────────────────────────────────────────────────
class _ProfileCard extends StatelessWidget {
  final UserModel user;
  const _ProfileCard({required this.user});

  @override
  Widget build(BuildContext context) {
    final roleColor = user.isSuperAdmin
        ? const Color(0xFF7C3AED)
        : user.isAdmin
            ? AppTheme.secondaryColor
            : const Color(0xFF059669);
    final roleBg = user.isSuperAdmin
        ? const Color(0xFFF5F3FF)
        : user.isAdmin
            ? const Color(0xFFEEF2FF)
            : const Color(0xFFECFDF5);
    final roleLabel = user.isSuperAdmin
        ? 'Super Admin'
        : user.isAdmin
            ? 'Admin'
            : 'User';

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: AppTheme.secondaryColor.withOpacity(0.15),
            child: Text(user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.secondaryColor)),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.name,
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary)),
                const SizedBox(height: 4),
                Text(user.email,
                    style: const TextStyle(
                        fontSize: 13, color: AppTheme.textSecondary)),
                const SizedBox(height: 10),
                Row(children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                        color: roleBg, borderRadius: BorderRadius.circular(20)),
                    child: Text(roleLabel,
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: roleColor)),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: user.isActive
                          ? const Color(0xFFE8FFF0)
                          : const Color(0xFFFFF0F0),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(user.isActive ? 'Aktif' : 'Nonaktif',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: user.isActive
                                ? const Color(0xFF00C853)
                                : AppTheme.errorColor)),
                  ),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Info Card ─────────────────────────────────────────────────────────────────
class _InfoCard extends StatelessWidget {
  final UserModel user;
  const _InfoCard({required this.user});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderLight),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Informasi Akun',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary)),
            const Divider(height: 20),
            _InfoRow(
                icon: Icons.email_outlined, label: 'Email', value: user.email),
            _InfoRow(
                icon: Icons.phone_outlined,
                label: 'Telepon',
                value: user.phone ?? '-'),
            _InfoRow(
                icon: Icons.calendar_today_outlined,
                label: 'Bergabung',
                value: user.createdAt ?? '-'),
            _InfoRow(
                icon: Icons.access_time_outlined,
                label: 'Login Terakhir',
                value: user.lastLoginAt ?? 'Belum pernah'),
          ],
        ),
      );
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _InfoRow(
      {required this.icon, required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(icon, size: 16, color: AppTheme.textMuted),
            const SizedBox(width: 10),
            SizedBox(
                width: 100,
                child: Text(label,
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.textMuted))),
            Expanded(
                child: Text(value,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textPrimary))),
          ],
        ),
      );
}

// ── Role Card ─────────────────────────────────────────────────────────────────
class _RoleCard extends StatelessWidget {
  final UserModel user;
  final UserProvider prov;
  const _RoleCard({required this.user, required this.prov});
  @override
  Widget build(BuildContext context) {
    final perms = user.permissions ?? [];
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Permissions',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary)),
          const Divider(height: 20),
          if (perms.isEmpty)
            const Text('Tidak ada permission khusus',
                style: TextStyle(fontSize: 12, color: AppTheme.textMuted))
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: perms
                  .map((p) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                            color: const Color(0xFFEEF2FF),
                            borderRadius: BorderRadius.circular(6)),
                        child: Text(p,
                            style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.secondaryColor,
                                fontWeight: FontWeight.w600)),
                      ))
                  .toList(),
            ),
        ],
      ),
    );
  }
}
