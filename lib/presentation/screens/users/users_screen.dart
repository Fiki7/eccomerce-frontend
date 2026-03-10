// lib/presentation/screens/users/users_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/network/api_service.dart';
import '../../../data/providers/auth_provider.dart';
import '../../../data/models/user_model.dart';
import '../../widgets/common/stat_card.dart';
import '../../../core/animations/app_animations.dart';
import 'package:flutter_animate/flutter_animate.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  final _searchCtrl = TextEditingController();
  String _selectedRole = 'all';
  String _selectedStatus = 'all';
  int _currentPage = 1;
  bool _isLoading = false;
  List<Map<String, dynamic>> _users = [];

  // Mock data for demo
  final List<Map<String, dynamic>> _mockUsers = [
    {
      'id': 1,
      'name': 'Budi Santoso',
      'email': 'budi@example.com',
      'role': 'super_admin',
      'status': true,
      'created': '01 Jan 2024',
      'last_login': '2 jam lalu'
    },
    {
      'id': 2,
      'name': 'Siti Rahayu',
      'email': 'siti@example.com',
      'role': 'admin',
      'status': true,
      'created': '05 Jan 2024',
      'last_login': '1 hari lalu'
    },
    {
      'id': 3,
      'name': 'Ahmad Fauzi',
      'email': 'ahmad@example.com',
      'role': 'admin',
      'status': true,
      'created': '10 Jan 2024',
      'last_login': '3 jam lalu'
    },
    {
      'id': 4,
      'name': 'Dewi Kusuma',
      'email': 'dewi@example.com',
      'role': 'user',
      'status': false,
      'created': '15 Jan 2024',
      'last_login': '1 minggu lalu'
    },
    {
      'id': 5,
      'name': 'Rizki Pratama',
      'email': 'rizki@example.com',
      'role': 'user',
      'status': true,
      'created': '20 Jan 2024',
      'last_login': '5 menit lalu'
    },
    {
      'id': 6,
      'name': 'Nurul Hidayah',
      'email': 'nurul@example.com',
      'role': 'user',
      'status': true,
      'created': '22 Jan 2024',
      'last_login': '1 jam lalu'
    },
    {
      'id': 7,
      'name': 'Dian Permata',
      'email': 'dian@example.com',
      'role': 'admin',
      'status': false,
      'created': '25 Jan 2024',
      'last_login': '2 minggu lalu'
    },
    {
      'id': 8,
      'name': 'Agus Setiawan',
      'email': 'agus@example.com',
      'role': 'user',
      'status': true,
      'created': '28 Jan 2024',
      'last_login': '30 menit lalu'
    },
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadUsers());
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    try {
      final resp = await ApiService.instance.getUsers(
        page: _currentPage,
        search: _searchCtrl.text.isEmpty ? null : _searchCtrl.text,
        role: _selectedRole == 'all' ? null : _selectedRole,
        status: _selectedStatus == 'all' ? null : _selectedStatus,
      );
      final data = resp.data['data'];
      setState(() {
        _users = List<Map<String, dynamic>>.from(
            (data['data'] ?? data) is List ? (data['data'] ?? data) : []);
      });
    } catch (_) {
      // fallback to mock on error
      setState(() => _users = _mockUsers);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  List<Map<String, dynamic>> get _displayUsers =>
      _users.isNotEmpty ? _users : _getFilteredUsers();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final canManage = auth.isAdmin;
    final filteredUsers =
        _isLoading ? [] : (_users.isNotEmpty ? _users : _getFilteredUsers());

    return Animate(
      effects: const [
        FadeEffect(duration: Duration(milliseconds: 350)),
        SlideEffect(
            begin: Offset(0, 0.03),
            end: Offset.zero,
            duration: Duration(milliseconds: 350),
            curve: Curves.easeOutCubic)
      ],
      child: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Manajemen Pengguna',
                            style: TextStyle(
                                fontSize: 22, fontWeight: FontWeight.w700)),
                        Text('${_mockUsers.length} pengguna terdaftar',
                            style: const TextStyle(
                                color: AppTheme.textSecondary, fontSize: 14)),
                      ],
                    ),
                  ),
                  if (canManage) ...[
                    OutlinedButton.icon(
                      onPressed: _exportUsers,
                      icon: const Icon(Icons.download_rounded, size: 16),
                      label: const Text('Export'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () => _showUserDialog(context),
                      icon: const Icon(Icons.person_add_rounded, size: 16),
                      label: const Text('Tambah Pengguna'),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 20),

              // Stats
              Row(
                children: [
                  _buildMiniStat('Total', '${_mockUsers.length}', Colors.blue,
                      Icons.people_rounded),
                  const SizedBox(width: 12),
                  _buildMiniStat(
                      'Aktif',
                      '${_mockUsers.where((u) => u['status'] == true).length}',
                      AppTheme.successColor,
                      Icons.check_circle_rounded),
                  const SizedBox(width: 12),
                  _buildMiniStat(
                      'Admin',
                      '${_mockUsers.where((u) => u['role'] == 'admin').length}',
                      AppTheme.adminColor,
                      Icons.admin_panel_settings_rounded),
                  const SizedBox(width: 12),
                  _buildMiniStat(
                      'Non-Aktif',
                      '${_mockUsers.where((u) => u['status'] == false).length}',
                      AppTheme.errorColor,
                      Icons.block_rounded),
                ],
              ),
              const SizedBox(height: 20),

              // Filters & Search
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: _searchCtrl,
                          decoration: const InputDecoration(
                            hintText: 'Cari nama atau email...',
                            prefixIcon: Icon(Icons.search_rounded, size: 18),
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedRole,
                          decoration: const InputDecoration(
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                          ),
                          items: const [
                            DropdownMenuItem(
                                value: 'all', child: Text('Semua Role')),
                            DropdownMenuItem(
                                value: 'super_admin',
                                child: Text('Super Admin')),
                            DropdownMenuItem(
                                value: 'admin', child: Text('Admin')),
                            DropdownMenuItem(
                                value: 'user', child: Text('User')),
                          ],
                          onChanged: (v) => setState(() => _selectedRole = v!),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedStatus,
                          decoration: const InputDecoration(
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                          ),
                          items: const [
                            DropdownMenuItem(
                                value: 'all', child: Text('Semua Status')),
                            DropdownMenuItem(
                                value: 'active', child: Text('Aktif')),
                            DropdownMenuItem(
                                value: 'inactive', child: Text('Non-Aktif')),
                          ],
                          onChanged: (v) =>
                              setState(() => _selectedStatus = v!),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Table
              Card(
                child: Column(
                  children: [
                    // Table Header
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: const BoxDecoration(
                        color: AppTheme.bgLight,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16),
                        ),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                              width: 40,
                              child: Checkbox(value: false, onChanged: (_) {})),
                          const Expanded(
                              flex: 3,
                              child: Text('PENGGUNA',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textMuted,
                                      letterSpacing: 0.5))),
                          const Expanded(
                              flex: 2,
                              child: Text('ROLE',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textMuted,
                                      letterSpacing: 0.5))),
                          const Expanded(
                              flex: 2,
                              child: Text('STATUS',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textMuted,
                                      letterSpacing: 0.5))),
                          const Expanded(
                              flex: 2,
                              child: Text('BERGABUNG',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textMuted,
                                      letterSpacing: 0.5))),
                          const Expanded(
                              flex: 2,
                              child: Text('LOGIN TERAKHIR',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textMuted,
                                      letterSpacing: 0.5))),
                          if (canManage)
                            const SizedBox(
                                width: 80,
                                child: Text('AKSI',
                                    style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.textMuted,
                                        letterSpacing: 0.5),
                                    textAlign: TextAlign.center)),
                        ],
                      ),
                    ),
                    // Table Rows
                    ...filteredUsers.asMap().entries.map((e) =>
                        _buildUserRow(e.value, canManage, context)
                            .animate(delay: Duration(milliseconds: 60 * e.key))
                            .fadeIn(duration: const Duration(milliseconds: 300))
                            .slideY(
                                begin: 0.04,
                                end: 0,
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeOutCubic)),
                    // Pagination
                    _buildPagination(filteredUsers.length),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniStat(
      String label, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.15)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: color)),
                Text(label,
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.textSecondary)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserRow(
      Map<String, dynamic> user, bool canManage, BuildContext context) {
    Color roleColor;
    String roleLabel;
    switch (user['role']) {
      case 'super_admin':
        roleColor = AppTheme.superAdminColor;
        roleLabel = 'Super Admin';
        break;
      case 'admin':
        roleColor = AppTheme.adminColor;
        roleLabel = 'Admin';
        break;
      default:
        roleColor = AppTheme.userColor;
        roleLabel = 'User';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppTheme.borderLight)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 40,
            child: Checkbox(value: false, onChanged: (_) {}),
          ),
          Expanded(
            flex: 3,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: roleColor.withOpacity(0.15),
                  child: Text(
                    (user['name'] as String).substring(0, 1),
                    style: TextStyle(
                        color: roleColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 14),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user['name'],
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600)),
                      Text(user['email'],
                          style: const TextStyle(
                              fontSize: 12, color: AppTheme.textMuted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: roleColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: roleColor.withOpacity(0.3)),
              ),
              child: Text(
                roleLabel,
                style: TextStyle(
                    color: roleColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: StatusBadge(
              label: user['status'] ? 'Aktif' : 'Non-Aktif',
              color:
                  user['status'] ? AppTheme.successColor : AppTheme.errorColor,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(user['created'],
                style: const TextStyle(
                    fontSize: 12, color: AppTheme.textSecondary)),
          ),
          Expanded(
            flex: 2,
            child: Text(user['last_login'],
                style: const TextStyle(
                    fontSize: 12, color: AppTheme.textSecondary)),
          ),
          if (canManage)
            SizedBox(
              width: 80,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () => _showUserDialog(context, user: user),
                    icon: const Icon(Icons.edit_rounded, size: 16),
                    color: AppTheme.secondaryColor,
                    tooltip: 'Edit',
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.all(4),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    onPressed: () => _deleteUser(user),
                    icon: const Icon(Icons.delete_rounded, size: 16),
                    color: AppTheme.errorColor,
                    tooltip: 'Hapus',
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.all(4),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPagination(int total) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppTheme.borderLight)),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Row(
        children: [
          Text(
            'Menampilkan $total dari ${_mockUsers.length} data',
            style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
          ),
          const Spacer(),
          IconButton(
            onPressed:
                _currentPage > 1 ? () => setState(() => _currentPage--) : null,
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.secondaryColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$_currentPage',
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w700),
            ),
          ),
          Text(' / ${((total) / 15).ceil()}'),
          IconButton(
            onPressed: () => setState(() => _currentPage++),
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getFilteredUsers() {
    return _mockUsers.where((user) {
      final search = _searchCtrl.text.toLowerCase();
      final matchSearch = search.isEmpty ||
          (user['name'] as String).toLowerCase().contains(search) ||
          (user['email'] as String).toLowerCase().contains(search);
      final matchRole = _selectedRole == 'all' || user['role'] == _selectedRole;
      final matchStatus = _selectedStatus == 'all' ||
          (_selectedStatus == 'active' && user['status'] == true) ||
          (_selectedStatus == 'inactive' && user['status'] == false);
      return matchSearch && matchRole && matchStatus;
    }).toList();
  }

  void _showUserDialog(BuildContext context, {Map<String, dynamic>? user}) {
    final isEdit = user != null;
    final nameCtrl = TextEditingController(text: user?['name']);
    final emailCtrl = TextEditingController(text: user?['email']);
    String selectedRole = user?['role'] ?? 'user';

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: 480,
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    isEdit ? 'Edit Pengguna' : 'Tambah Pengguna Baru',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close_rounded),
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text('Nama Lengkap',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextField(
                controller: nameCtrl,
                decoration:
                    const InputDecoration(hintText: 'Masukkan nama lengkap'),
              ),
              const SizedBox(height: 16),
              const Text('Email',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(hintText: 'nama@email.com'),
              ),
              const SizedBox(height: 16),
              const Text('Role',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              StatefulBuilder(
                builder: (ctx, setDialogState) =>
                    DropdownButtonFormField<String>(
                  value: selectedRole,
                  items: const [
                    DropdownMenuItem(value: 'user', child: Text('User')),
                    DropdownMenuItem(value: 'admin', child: Text('Admin')),
                    DropdownMenuItem(
                        value: 'super_admin', child: Text('Super Admin')),
                  ],
                  onChanged: (v) => setDialogState(() => selectedRole = v!),
                ),
              ),
              if (!isEdit) ...[
                const SizedBox(height: 16),
                const Text('Password',
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                const TextField(
                  obscureText: true,
                  decoration: InputDecoration(hintText: 'Minimal 8 karakter'),
                ),
              ],
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Batal'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(isEdit
                              ? 'Pengguna berhasil diperbarui'
                              : 'Pengguna berhasil ditambahkan'),
                          backgroundColor: AppTheme.successColor,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                      );
                    },
                    child:
                        Text(isEdit ? 'Simpan Perubahan' : 'Tambah Pengguna'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _deleteUser(Map<String, dynamic> user) async {
    final confirm = await showConfirmDialog(
      context,
      title: 'Hapus Pengguna',
      message:
          'Apakah Anda yakin ingin menghapus "${user['name']}"? Tindakan ini tidak dapat dibatalkan.',
    );
    if (confirm == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Pengguna berhasil dihapus'),
          backgroundColor: AppTheme.successColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  void _exportUsers() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Data berhasil diekspor'),
        backgroundColor: AppTheme.infoColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
