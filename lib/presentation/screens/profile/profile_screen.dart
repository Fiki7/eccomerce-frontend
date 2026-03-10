// Lokasi: flutter_app/lib/presentation/screens/profile/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/network/api_service.dart';
import '../../../data/providers/auth_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isEditing = false;
  bool _isSaving = false;
  bool _isChangingPw = false;
  String? _saveMsg;
  String? _pwMsg;

  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _oldPwCtrl;
  late TextEditingController _newPwCtrl;
  late TextEditingController _confirmPwCtrl;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    _nameCtrl = TextEditingController(text: user?.name ?? '');
    _emailCtrl = TextEditingController(text: user?.email ?? '');
    _phoneCtrl = TextEditingController(text: user?.phone ?? '');
    _oldPwCtrl = TextEditingController();
    _newPwCtrl = TextEditingController();
    _confirmPwCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _oldPwCtrl.dispose();
    _newPwCtrl.dispose();
    _confirmPwCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    setState(() => _isSaving = true);
    try {
      final ok = await context.read<AuthProvider>().updateProfile({
        'name': _nameCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
      });
      if (ok && mounted)
        setState(() {
          _isEditing = false;
          _saveMsg = 'Profil berhasil disimpan';
        });
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) setState(() => _saveMsg = null);
      });
    } catch (_) {
      setState(() => _saveMsg = 'Gagal menyimpan profil');
    }
    setState(() => _isSaving = false);
  }

  Future<void> _changePassword() async {
    if (_newPwCtrl.text != _confirmPwCtrl.text) {
      setState(() => _pwMsg = 'Password baru tidak cocok');
      return;
    }
    if (_newPwCtrl.text.length < 8) {
      setState(() => _pwMsg = 'Password minimal 8 karakter');
      return;
    }
    setState(() {
      _isChangingPw = true;
      _pwMsg = null;
    });
    try {
      await ApiService().changePassword({
        'current_password': _oldPwCtrl.text,
        'password': _newPwCtrl.text,
        'password_confirmation': _confirmPwCtrl.text,
      });
      _oldPwCtrl.clear();
      _newPwCtrl.clear();
      _confirmPwCtrl.clear();
      setState(() {
        _pwMsg = 'Password berhasil diubah';
      });
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) setState(() => _pwMsg = null);
      });
    } catch (_) {
      setState(() => _pwMsg = 'Gagal mengubah password');
    }
    setState(() => _isChangingPw = false);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    if (user == null) return const Center(child: CircularProgressIndicator());

    final roleColor = user.isSuperAdmin
        ? const Color(0xFF7C3AED)
        : user.isAdmin
            ? AppTheme.secondaryColor
            : const Color(0xFF06B6D4);
    final roleLabel = user.isSuperAdmin
        ? 'Super Admin'
        : user.isAdmin
            ? 'Admin'
            : 'User';

    return SingleChildScrollView(
      child: Column(
        children: [
          // ── Cover + Avatar ──
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                height: 160,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF4F46E5),
                      Color(0xFF7C3AED),
                      Color(0xFF06B6D4)
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
              Positioned(
                bottom: -40,
                left: 32,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                        colors: [roleColor, roleColor.withOpacity(0.6)]),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 12,
                          offset: const Offset(0, 4))
                    ],
                  ),
                  child: Center(
                    child: Text(user.name[0].toUpperCase(),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w800)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 56),

          // ── Name Row ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.name,
                          style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textPrimary)),
                      const SizedBox(height: 4),
                      Text(user.email,
                          style: const TextStyle(
                              fontSize: 13, color: AppTheme.textSecondary)),
                      const SizedBox(height: 8),
                      Row(children: [
                        _Badge(label: roleLabel, color: roleColor),
                        const SizedBox(width: 8),
                        _Badge(
                          label: user.isActive ? 'Aktif' : 'Non-Aktif',
                          color: user.isActive
                              ? AppTheme.successColor
                              : AppTheme.errorColor,
                        ),
                      ]),
                    ],
                  ),
                ),
                if (!_isEditing)
                  ElevatedButton.icon(
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Edit Profil'),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.secondaryColor,
                        foregroundColor: Colors.white),
                    onPressed: () => setState(() => _isEditing = true),
                  )
                else
                  Row(children: [
                    OutlinedButton(
                      onPressed: () => setState(() => _isEditing = false),
                      child: const Text('Batal'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      icon: _isSaving
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white))
                          : const Icon(Icons.save_outlined, size: 16),
                      label: const Text('Simpan'),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.secondaryColor,
                          foregroundColor: Colors.white),
                      onPressed: _isSaving ? null : _saveProfile,
                    ),
                  ]),
              ],
            ),
          ),

          if (_saveMsg != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 12, 32, 0),
              child: Text(_saveMsg!,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _saveMsg!.contains('berhasil')
                          ? AppTheme.successColor
                          : AppTheme.errorColor)),
            ),

          const SizedBox(height: 24),
          const Divider(height: 1),

          // ── Content ──
          Padding(
            padding: const EdgeInsets.all(32),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Kolom Kiri — Form
                Expanded(
                  flex: 3,
                  child: Column(children: [
                    _ProfileCard(
                      title: 'Informasi Pribadi',
                      icon: Icons.person_outline,
                      child: Column(children: [
                        _FieldRow(
                            label: 'Nama Lengkap',
                            ctrl: _nameCtrl,
                            enabled: _isEditing),
                        _FieldRow(
                            label: 'Email', ctrl: _emailCtrl, enabled: false),
                        _FieldRow(
                            label: 'Nomor Telepon',
                            ctrl: _phoneCtrl,
                            enabled: _isEditing),
                        _ReadOnlyField(label: 'Role', value: roleLabel),
                        _ReadOnlyField(
                            label: 'Bergabung',
                            value: user.createdAt?.substring(0, 10) ?? '-'),
                      ]),
                    ),
                    const SizedBox(height: 20),
                    _ProfileCard(
                      title: 'Ubah Password',
                      icon: Icons.lock_outline,
                      child: Column(children: [
                        _PasswordField(
                            label: 'Password Lama', ctrl: _oldPwCtrl),
                        _PasswordField(
                            label: 'Password Baru', ctrl: _newPwCtrl),
                        _PasswordField(
                            label: 'Konfirmasi Password Baru',
                            ctrl: _confirmPwCtrl),
                        const SizedBox(height: 8),
                        if (_pwMsg != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(_pwMsg!,
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: _pwMsg!.contains('berhasil')
                                        ? AppTheme.successColor
                                        : AppTheme.errorColor)),
                          ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton.icon(
                            icon: _isChangingPw
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2, color: Colors.white))
                                : const Icon(Icons.lock_outline, size: 16),
                            label: const Text('Ubah Password'),
                            style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.secondaryColor,
                                foregroundColor: Colors.white),
                            onPressed: _isChangingPw ? null : _changePassword,
                          ),
                        ),
                      ]),
                    ),
                  ]),
                ),
                const SizedBox(width: 20),
                // Kolom Kanan — Stats + Activity
                Expanded(
                  flex: 2,
                  child: Column(children: [
                    _ProfileCard(
                      title: 'Statistik Akun',
                      icon: Icons.bar_chart,
                      child: Column(children: [
                        _StatRow(
                            icon: '🔐',
                            label: 'Login Terakhir',
                            value: 'Baru saja'),
                        _StatRow(
                            icon: '📅',
                            label: 'Bergabung',
                            value: user.createdAt?.substring(0, 10) ?? '-'),
                        _StatRow(icon: '👤', label: 'Role', value: roleLabel),
                        _StatRow(
                            icon: '✅',
                            label: 'Status',
                            value: user.isActive ? 'Aktif' : 'Non-Aktif',
                            isLast: true),
                      ]),
                    ),
                    const SizedBox(height: 20),
                    _ProfileCard(
                      title: 'Aktivitas Terbaru',
                      icon: Icons.history,
                      child: Column(children: [
                        _ActivityRow(
                            icon: Icons.login,
                            title: 'Login berhasil',
                            time: 'Baru saja'),
                        _ActivityRow(
                            icon: Icons.edit,
                            title: 'Update profil',
                            time: '2 jam lalu'),
                        _ActivityRow(
                            icon: Icons.shopping_cart,
                            title: 'Lihat pesanan',
                            time: '1 hari lalu'),
                        _ActivityRow(
                            icon: Icons.login,
                            title: 'Login berhasil',
                            time: '2 hari lalu',
                            isLast: true),
                      ]),
                    ),
                  ]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// SHARED WIDGETS — masing-masing bersih, tidak ada duplikat method
// ─────────────────────────────────────────────

class _ProfileCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  const _ProfileCard(
      {required this.title, required this.icon, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, size: 16, color: AppTheme.secondaryColor),
            const SizedBox(width: 8),
            Text(title,
                style:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          ]),
          const Divider(height: 24),
          child,
        ],
      ),
    );
  }
}

class _FieldRow extends StatelessWidget {
  final String label;
  final TextEditingController ctrl;
  final bool enabled;
  const _FieldRow(
      {required this.label, required this.ctrl, required this.enabled});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary)),
          const SizedBox(height: 4),
          TextFormField(
            controller: ctrl,
            enabled: enabled,
            decoration: InputDecoration(
              filled: !enabled,
              fillColor: AppTheme.bgLight,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppTheme.borderLight)),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadOnlyField extends StatelessWidget {
  final String label, value;
  const _ReadOnlyField({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary)),
          const SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: AppTheme.bgLight,
              border: Border.all(color: AppTheme.borderLight),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(value, style: const TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }
}

class _PasswordField extends StatefulWidget {
  final String label;
  final TextEditingController ctrl;
  const _PasswordField({required this.label, required this.ctrl});

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.label,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary)),
          const SizedBox(height: 4),
          TextFormField(
            controller: widget.ctrl,
            obscureText: _obscure,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppTheme.borderLight)),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              suffixIcon: IconButton(
                icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 18),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String icon, label, value;
  final bool isLast;
  const _StatRow(
      {required this.icon,
      required this.label,
      required this.value,
      this.isLast = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
          border: isLast
              ? null
              : const Border(bottom: BorderSide(color: AppTheme.borderLight))),
      child: Row(children: [
        Text(icon, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 10),
        Expanded(
            child: Text(label,
                style: const TextStyle(
                    fontSize: 13, color: AppTheme.textSecondary))),
        Text(value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  final IconData icon;
  final String title, time;
  final bool isLast;
  const _ActivityRow(
      {required this.icon,
      required this.title,
      required this.time,
      this.isLast = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
          border: isLast
              ? null
              : const Border(bottom: BorderSide(color: AppTheme.borderLight))),
      child: Row(children: [
        Icon(icon, size: 16, color: AppTheme.secondaryColor),
        const SizedBox(width: 10),
        Expanded(
            child: Text(title,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w500))),
        Text(time,
            style:
                const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
      ]),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20)),
      child: Text(label,
          style: TextStyle(
              fontSize: 11, fontWeight: FontWeight.w700, color: color)),
    );
  }
}
