// // lib/presentation/screens/settings/settings_screen.dart
// import 'package:flutter/material.dart';
// import '../../../core/theme/app_theme.dart';

// class SettingsScreen extends StatefulWidget {
//   const SettingsScreen({super.key});

//   @override
//   State<SettingsScreen> createState() => _SettingsScreenState();
// }

// class _SettingsScreenState extends State<SettingsScreen> {
//   int _selectedNav = 0;
//   bool _darkMode = false;
//   bool _pushNotif = true;
//   bool _autoBackup = true;
//   bool _activityLog = true;
//   bool _emailNotif = true;
//   bool _orderNotif = true;
//   bool _stockAlert = true;

//   final _navItems = [
//     (Icons.settings_outlined, 'Umum'),
//     (Icons.security_outlined, 'Keamanan'),
//     (Icons.notifications_outlined, 'Notifikasi'),
//     (Icons.palette_outlined, 'Tampilan'),
//     (Icons.language_outlined, 'Bahasa & Wilayah'),
//     (Icons.email_outlined, 'Email & SMTP'),
//     (Icons.backup_outlined, 'Backup'),
//     (Icons.integration_instructions_outlined, 'Integrasi API'),
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.all(24),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text('Pengaturan Sistem',
//               style: TextStyle(
//                   fontSize: 22,
//                   fontWeight: FontWeight.w800,
//                   color: AppTheme.textPrimary)),
//           const Text('Kelola konfigurasi aplikasi',
//               style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
//           const SizedBox(height: 24),
//           Expanded(
//             child: Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // ── Nav Sidebar ──
//                 SizedBox(
//                   width: 200,
//                   child: Container(
//                     decoration: BoxDecoration(
//                       color: AppTheme.surfaceLight,
//                       borderRadius: BorderRadius.circular(14),
//                       border: Border.all(color: AppTheme.borderLight),
//                     ),
//                     child: Column(
//                       children: _navItems
//                           .asMap()
//                           .entries
//                           .map((e) => _NavItem(
//                                 icon: e.value.$1,
//                                 label: e.value.$2,
//                                 active: _selectedNav == e.key,
//                                 onTap: () =>
//                                     setState(() => _selectedNav = e.key),
//                               ))
//                           .toList(),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 20),
//                 // ── Content ──
//                 Expanded(child: _buildContent()),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildContent() {
//     return switch (_selectedNav) {
//       0 => _GeneralSettings(
//           darkMode: _darkMode,
//           pushNotif: _pushNotif,
//           autoBackup: _autoBackup,
//           activityLog: _activityLog,
//           onDarkMode: (v) => setState(() => _darkMode = v),
//           onPushNotif: (v) => setState(() => _pushNotif = v),
//           onAutoBackup: (v) => setState(() => _autoBackup = v),
//           onActivityLog: (v) => setState(() => _activityLog = v)),
//       1 => const _SecuritySettings(),
//       2 => _NotificationSettings(
//           email: _emailNotif,
//           order: _orderNotif,
//           stock: _stockAlert,
//           onEmail: (v) => setState(() => _emailNotif = v),
//           onOrder: (v) => setState(() => _orderNotif = v),
//           onStock: (v) => setState(() => _stockAlert = v)),
//       3 => const _AppearanceSettings(),
//       4 => const _RegionalSettings(),
//       5 => const _EmailSettings(),
//       6 => const _BackupSettingsWidget(),
//       7 => const _ApiIntegrationSettings(),
//       _ => _PlaceholderSettings(title: _navItems[_selectedNav].$2),
//     };
//   }
// }

// class _GeneralSettings extends StatelessWidget {
//   final bool darkMode, pushNotif, autoBackup, activityLog;
//   final ValueChanged<bool> onDarkMode, onPushNotif, onAutoBackup, onActivityLog;
//   const _GeneralSettings(
//       {required this.darkMode,
//       required this.pushNotif,
//       required this.autoBackup,
//       required this.activityLog,
//       required this.onDarkMode,
//       required this.onPushNotif,
//       required this.onAutoBackup,
//       required this.onActivityLog});

//   @override
//   Widget build(BuildContext context) {
//     return SingleChildScrollView(
//       child: Column(
//         children: [
//           _SettingsCard(
//             title: 'Informasi Aplikasi',
//             children: [
//               _TextField(label: 'Nama Aplikasi', initial: 'AdminPanel Pro'),
//               _TextField(
//                   label: 'Deskripsi',
//                   initial: 'Platform manajemen bisnis terpadu'),
//               _TextField(
//                   label: 'URL Website', initial: 'https://adminpanel.com'),
//               _TextField(
//                   label: 'Email Kontak', initial: 'admin@adminpanel.com'),
//             ],
//           ),
//           const SizedBox(height: 16),
//           _SettingsCard(
//             title: 'Preferensi Umum',
//             children: [
//               _ToggleRow(
//                   label: 'Mode Gelap',
//                   desc: 'Aktifkan tema gelap',
//                   value: darkMode,
//                   onChanged: onDarkMode),
//               _ToggleRow(
//                   label: 'Notifikasi Push',
//                   desc: 'Terima notifikasi real-time di browser',
//                   value: pushNotif,
//                   onChanged: onPushNotif),
//               _ToggleRow(
//                   label: 'Backup Otomatis',
//                   desc: 'Backup database otomatis setiap hari pukul 02.00',
//                   value: autoBackup,
//                   onChanged: onAutoBackup),
//               _ToggleRow(
//                   label: 'Log Aktivitas',
//                   desc: 'Catat semua aktivitas pengguna ke audit log',
//                   value: activityLog,
//                   onChanged: onActivityLog),
//             ],
//           ),
//           const SizedBox(height: 16),
//           Align(
//             alignment: Alignment.centerRight,
//             child: ElevatedButton.icon(
//               icon: const Icon(Icons.save_outlined, size: 16),
//               label: const Text('Simpan Perubahan'),
//               style: ElevatedButton.styleFrom(
//                   backgroundColor: AppTheme.secondaryColor,
//                   foregroundColor: Colors.white),
//               onPressed: () {},
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _SecuritySettings extends StatelessWidget {
//   const _SecuritySettings();

//   @override
//   Widget build(BuildContext context) {
//     return SingleChildScrollView(
//       child: Column(
//         children: [
//           _SettingsCard(
//             title: 'Keamanan Akun',
//             children: [
//               _TextField(
//                   label: 'Password Lama',
//                   initial: '',
//                   isPassword: true,
//                   hint: 'Masukkan password lama'),
//               _TextField(
//                   label: 'Password Baru',
//                   initial: '',
//                   isPassword: true,
//                   hint: 'Min. 8 karakter'),
//               _TextField(
//                   label: 'Konfirmasi Password',
//                   initial: '',
//                   isPassword: true,
//                   hint: 'Ulangi password baru'),
//             ],
//           ),
//           const SizedBox(height: 16),
//           _SettingsCard(
//             title: 'Autentikasi Dua Faktor',
//             children: [
//               const _InfoRow(label: 'Status 2FA', value: 'Nonaktif'),
//               const SizedBox(height: 12),
//               ElevatedButton.icon(
//                 icon: const Icon(Icons.security, size: 16),
//                 label: const Text('Aktifkan 2FA'),
//                 style: ElevatedButton.styleFrom(
//                     backgroundColor: AppTheme.successColor,
//                     foregroundColor: Colors.white),
//                 onPressed: () {},
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//           _SettingsCard(
//             title: 'Sesi Aktif',
//             children: [
//               _SessionRow(
//                   device: '💻 Chrome di Windows',
//                   location: 'Jakarta, ID',
//                   time: 'Sekarang',
//                   isCurrent: true),
//               _SessionRow(
//                   device: '📱 Safari di iPhone',
//                   location: 'Jakarta, ID',
//                   time: '2 jam lalu',
//                   isCurrent: false),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _NotificationSettings extends StatelessWidget {
//   final bool email, order, stock;
//   final ValueChanged<bool> onEmail, onOrder, onStock;
//   const _NotificationSettings(
//       {required this.email,
//       required this.order,
//       required this.stock,
//       required this.onEmail,
//       required this.onOrder,
//       required this.onStock});

//   @override
//   Widget build(BuildContext context) {
//     return SingleChildScrollView(
//       child: Column(
//         children: [
//           _SettingsCard(
//             title: 'Notifikasi Email',
//             children: [
//               _ToggleRow(
//                   label: 'Email Notifikasi',
//                   desc: 'Kirim notifikasi via email',
//                   value: email,
//                   onChanged: onEmail),
//               _ToggleRow(
//                   label: 'Pesanan Baru',
//                   desc: 'Notifikasi saat ada pesanan masuk',
//                   value: order,
//                   onChanged: onOrder),
//               _ToggleRow(
//                   label: 'Peringatan Stok',
//                   desc: 'Notifikasi saat stok hampir habis',
//                   value: stock,
//                   onChanged: onStock),
//             ],
//           ),
//           const SizedBox(height: 16),
//           Align(
//             alignment: Alignment.centerRight,
//             child: ElevatedButton(
//               style: ElevatedButton.styleFrom(
//                   backgroundColor: AppTheme.secondaryColor,
//                   foregroundColor: Colors.white),
//               onPressed: () {},
//               child: const Text('Simpan'),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _PlaceholderSettings extends StatelessWidget {
//   final String title;
//   const _PlaceholderSettings({required this.title});

//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           const Icon(Icons.construction_outlined,
//               size: 48, color: AppTheme.textSecondary),
//           const SizedBox(height: 12),
//           Text('Pengaturan $title',
//               style: const TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.w600,
//                   color: AppTheme.textSecondary)),
//           const Text('Segera hadir',
//               style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
//         ],
//       ),
//     );
//   }
// }

// // ── Shared Components ────────────────────────────────────────────────────────

// class _NavItem extends StatelessWidget {
//   final IconData icon;
//   final String label;
//   final bool active;
//   final VoidCallback onTap;
//   const _NavItem(
//       {required this.icon,
//       required this.label,
//       required this.active,
//       required this.onTap});

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//         decoration: BoxDecoration(
//           color: active
//               ? AppTheme.secondaryColor.withOpacity(0.08)
//               : Colors.transparent,
//           border: Border(
//               left: BorderSide(
//                   color: active ? AppTheme.secondaryColor : Colors.transparent,
//                   width: 3)),
//         ),
//         child: Row(
//           children: [
//             Icon(icon,
//                 size: 18,
//                 color:
//                     active ? AppTheme.secondaryColor : AppTheme.textSecondary),
//             const SizedBox(width: 10),
//             Text(label,
//                 style: TextStyle(
//                     fontSize: 13,
//                     fontWeight: active ? FontWeight.w700 : FontWeight.w400,
//                     color: active
//                         ? AppTheme.secondaryColor
//                         : AppTheme.textSecondary)),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _SettingsCard extends StatelessWidget {
//   final String title;
//   final List<Widget> children;
//   const _SettingsCard({required this.title, required this.children});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: AppTheme.surfaceLight,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: AppTheme.borderLight),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(title,
//               style:
//                   const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
//           const Divider(height: 24),
//           ...children,
//         ],
//       ),
//     );
//   }
// }

// class _ToggleRow extends StatelessWidget {
//   final String label, desc;
//   final bool value;
//   final ValueChanged<bool> onChanged;
//   const _ToggleRow(
//       {required this.label,
//       required this.desc,
//       required this.value,
//       required this.onChanged});

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 16),
//       child: Row(
//         children: [
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(label,
//                     style: const TextStyle(
//                         fontSize: 13, fontWeight: FontWeight.w600)),
//                 Text(desc,
//                     style: const TextStyle(
//                         fontSize: 11, color: AppTheme.textSecondary)),
//               ],
//             ),
//           ),
//           Switch(
//               value: value,
//               onChanged: onChanged,
//               activeColor: AppTheme.secondaryColor),
//         ],
//       ),
//     );
//   }
// }

// class _TextField extends StatelessWidget {
//   final String label, initial;
//   final bool isPassword;
//   final String? hint;
//   const _TextField(
//       {required this.label,
//       required this.initial,
//       this.isPassword = false,
//       this.hint});

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 14),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(label,
//               style:
//                   const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
//           const SizedBox(height: 4),
//           TextFormField(
//             initialValue: initial,
//             obscureText: isPassword,
//             decoration: InputDecoration(
//               hintText: hint,
//               border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(8),
//                   borderSide: const BorderSide(color: AppTheme.borderLight)),
//               contentPadding:
//                   const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _InfoRow extends StatelessWidget {
//   final String label, value;
//   const _InfoRow({required this.label, required this.value});

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       children: [
//         SizedBox(
//             width: 130,
//             child: Text(label,
//                 style: const TextStyle(
//                     fontSize: 12, color: AppTheme.textSecondary))),
//         Text(value,
//             style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
//       ],
//     );
//   }
// }

// class _SessionRow extends StatelessWidget {
//   final String device, location, time;
//   final bool isCurrent;
//   const _SessionRow(
//       {required this.device,
//       required this.location,
//       required this.time,
//       required this.isCurrent});

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: Row(
//         children: [
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(device,
//                     style: const TextStyle(
//                         fontSize: 13, fontWeight: FontWeight.w600)),
//                 Text('$location • $time',
//                     style: const TextStyle(
//                         fontSize: 11, color: AppTheme.textSecondary)),
//               ],
//             ),
//           ),
//           if (isCurrent)
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
//               decoration: BoxDecoration(
//                   color: AppTheme.successColor.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(20)),
//               child: const Text('Sesi Ini',
//                   style: TextStyle(
//                       fontSize: 10,
//                       fontWeight: FontWeight.w700,
//                       color: AppTheme.successColor)),
//             )
//           else
//             TextButton(
//                 onPressed: () {},
//                 child: const Text('Akhiri',
//                     style:
//                         TextStyle(color: AppTheme.errorColor, fontSize: 12))),
//         ],
//       ),
//     );
//   }
// }

// // ── Tampilan Settings ─────────────────────────────────────────────────────────
// class _AppearanceSettings extends StatefulWidget {
//   const _AppearanceSettings();
//   @override
//   State<_AppearanceSettings> createState() => _AppearanceSettingsState();
// }

// class _AppearanceSettingsState extends State<_AppearanceSettings> {
//   String _theme = 'Terang';
//   String _layout = 'Sidebar Kiri';
//   String _density = 'Normal';
//   double _fontSize = 14;

//   @override
//   Widget build(BuildContext context) {
//     return SingleChildScrollView(
//         child: Column(children: [
//       _SettingsCard(title: 'Tema & Warna', children: [
//         _DropdownRow(
//             label: 'Tema Aplikasi',
//             value: _theme,
//             items: ['Terang', 'Gelap', 'Mengikuti Sistem'],
//             onChanged: (v) => setState(() => _theme = v!)),
//         const SizedBox(height: 8),
//         const Text('Warna Aksen',
//             style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
//         const SizedBox(height: 8),
//         Row(children: [
//           for (final c in [
//             0xFF3D5AFE,
//             0xFF10B981,
//             0xFFEF4444,
//             0xFFF59E0B,
//             0xFF8B5CF6,
//             0xFFEC4899
//           ])
//             Padding(
//                 padding: const EdgeInsets.only(right: 10),
//                 child: Container(
//                     width: 28,
//                     height: 28,
//                     decoration: BoxDecoration(
//                         color: Color(c),
//                         shape: BoxShape.circle,
//                         border: c == 0xFF3D5AFE
//                             ? Border.all(color: Colors.black26, width: 3)
//                             : null))),
//         ]),
//       ]),
//       const SizedBox(height: 16),
//       _SettingsCard(title: 'Layout & Tipografi', children: [
//         _DropdownRow(
//             label: 'Layout Sidebar',
//             value: _layout,
//             items: ['Sidebar Kiri', 'Sidebar Kanan', 'Top Navigation'],
//             onChanged: (v) => setState(() => _layout = v!)),
//         _DropdownRow(
//             label: 'Kepadatan Tampilan',
//             value: _density,
//             items: ['Kompak', 'Normal', 'Lebar'],
//             onChanged: (v) => setState(() => _density = v!)),
//         const SizedBox(height: 12),
//         Row(children: [
//           const Expanded(
//               child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                 Text('Ukuran Font',
//                     style:
//                         TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
//                 Text('Ukuran teks di seluruh aplikasi',
//                     style:
//                         TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
//               ])),
//           Text('${_fontSize.toInt()}px',
//               style: const TextStyle(
//                   fontSize: 13,
//                   fontWeight: FontWeight.w700,
//                   color: AppTheme.secondaryColor)),
//         ]),
//         Slider(
//             value: _fontSize,
//             min: 12,
//             max: 18,
//             divisions: 6,
//             activeColor: AppTheme.secondaryColor,
//             onChanged: (v) => setState(() => _fontSize = v)),
//       ]),
//       const SizedBox(height: 16),
//       Align(
//           alignment: Alignment.centerRight,
//           child: ElevatedButton.icon(
//             icon: const Icon(Icons.save_outlined, size: 16),
//             label: const Text('Simpan Perubahan'),
//             style: ElevatedButton.styleFrom(
//                 backgroundColor: AppTheme.secondaryColor,
//                 foregroundColor: Colors.white),
//             onPressed: () {},
//           )),
//     ]));
//   }
// }

// // ── Bahasa & Wilayah ──────────────────────────────────────────────────────────
// class _RegionalSettings extends StatefulWidget {
//   const _RegionalSettings();
//   @override
//   State<_RegionalSettings> createState() => _RegionalSettingsState();
// }

// class _RegionalSettingsState extends State<_RegionalSettings> {
//   String _lang = 'Bahasa Indonesia';
//   String _timezone = 'Asia/Jakarta (WIB)';
//   String _currency = 'IDR (Rp)';
//   String _dateFormat = 'DD/MM/YYYY';

//   @override
//   Widget build(BuildContext context) {
//     return SingleChildScrollView(
//         child: Column(children: [
//       _SettingsCard(title: 'Bahasa & Lokalisasi', children: [
//         _DropdownRow(
//             label: 'Bahasa',
//             value: _lang,
//             items: ['Bahasa Indonesia', 'English', 'Mandarin'],
//             onChanged: (v) => setState(() => _lang = v!)),
//         _DropdownRow(
//             label: 'Zona Waktu',
//             value: _timezone,
//             items: [
//               'Asia/Jakarta (WIB)',
//               'Asia/Makassar (WITA)',
//               'Asia/Jayapura (WIT)'
//             ],
//             onChanged: (v) => setState(() => _timezone = v!)),
//       ]),
//       const SizedBox(height: 16),
//       _SettingsCard(title: 'Format Regional', children: [
//         _DropdownRow(
//             label: 'Mata Uang',
//             value: _currency,
//             items: ['IDR (Rp)', 'USD (\$)', 'SGD (S\$)'],
//             onChanged: (v) => setState(() => _currency = v!)),
//         _DropdownRow(
//             label: 'Format Tanggal',
//             value: _dateFormat,
//             items: ['DD/MM/YYYY', 'MM/DD/YYYY', 'YYYY-MM-DD'],
//             onChanged: (v) => setState(() => _dateFormat = v!)),
//         const _InfoRow(label: 'Contoh', value: '07/03/2026 — 14:30 WIB'),
//       ]),
//       const SizedBox(height: 16),
//       Align(
//           alignment: Alignment.centerRight,
//           child: ElevatedButton.icon(
//             icon: const Icon(Icons.save_outlined, size: 16),
//             label: const Text('Simpan Perubahan'),
//             style: ElevatedButton.styleFrom(
//                 backgroundColor: AppTheme.secondaryColor,
//                 foregroundColor: Colors.white),
//             onPressed: () {},
//           )),
//     ]));
//   }
// }

// // ── Email & SMTP ──────────────────────────────────────────────────────────────
// class _EmailSettings extends StatefulWidget {
//   const _EmailSettings();
//   @override
//   State<_EmailSettings> createState() => _EmailSettingsState();
// }

// class _EmailSettingsState extends State<_EmailSettings> {
//   String _driver = 'SMTP';
//   bool _testing = false;

//   @override
//   Widget build(BuildContext context) {
//     return SingleChildScrollView(
//         child: Column(children: [
//       _SettingsCard(title: 'Konfigurasi SMTP', children: [
//         _DropdownRow(
//             label: 'Driver Email',
//             value: _driver,
//             items: ['SMTP', 'Mailgun', 'SendGrid', 'Amazon SES'],
//             onChanged: (v) => setState(() => _driver = v!)),
//         const _TextField(label: 'SMTP Host', initial: 'smtp.gmail.com'),
//         const _TextField(label: 'SMTP Port', initial: '587'),
//         const _TextField(label: 'Username', initial: 'admin@adminpanel.com'),
//         const _TextField(
//             label: 'Password',
//             initial: '',
//             isPassword: true,
//             hint: 'SMTP Password'),
//         const _TextField(
//             label: 'Email Pengirim', initial: 'noreply@adminpanel.com'),
//         const _TextField(label: 'Nama Pengirim', initial: 'AdminPanel Pro'),
//       ]),
//       const SizedBox(height: 16),
//       Row(mainAxisAlignment: MainAxisAlignment.end, children: [
//         OutlinedButton.icon(
//           icon: _testing
//               ? const SizedBox(
//                   width: 14,
//                   height: 14,
//                   child: CircularProgressIndicator(strokeWidth: 2))
//               : const Icon(Icons.send_outlined, size: 16),
//           label: const Text('Test Kirim Email'),
//           onPressed: () async {
//             setState(() => _testing = true);
//             await Future.delayed(const Duration(seconds: 2));
//             setState(() => _testing = false);
//           },
//         ),
//         const SizedBox(width: 12),
//         ElevatedButton.icon(
//           icon: const Icon(Icons.save_outlined, size: 16),
//           label: const Text('Simpan'),
//           style: ElevatedButton.styleFrom(
//               backgroundColor: AppTheme.secondaryColor,
//               foregroundColor: Colors.white),
//           onPressed: () {},
//         ),
//       ]),
//     ]));
//   }
// }

// // ── Backup Settings ───────────────────────────────────────────────────────────
// class _BackupSettingsWidget extends StatefulWidget {
//   const _BackupSettingsWidget();
//   @override
//   State<_BackupSettingsWidget> createState() => _BackupSettingsWidgetState();
// }

// class _BackupSettingsWidgetState extends State<_BackupSettingsWidget> {
//   bool _creating = false;

//   final _backups = [
//     ('backup_2026_03_07_02_00.zip', '07 Mar 2026, 02:00', '142 MB', 'Otomatis'),
//     ('backup_2026_03_06_02_00.zip', '06 Mar 2026, 02:00', '138 MB', 'Otomatis'),
//     ('backup_2026_03_05_02_00.zip', '05 Mar 2026, 02:00', '135 MB', 'Otomatis'),
//     ('backup_manual_2026_03_04.zip', '04 Mar 2026, 15:22', '133 MB', 'Manual'),
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return SingleChildScrollView(
//         child: Column(children: [
//       _SettingsCard(title: 'Backup Sekarang', children: [
//         Container(
//           padding: const EdgeInsets.all(16),
//           decoration: BoxDecoration(
//               color: AppTheme.bgLight, borderRadius: BorderRadius.circular(10)),
//           child: Row(children: [
//             const Icon(Icons.backup_outlined,
//                 color: AppTheme.secondaryColor, size: 36),
//             const SizedBox(width: 16),
//             const Expanded(
//                 child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                   Text('Buat Backup Manual',
//                       style:
//                           TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
//                   Text('Backup seluruh database dan file aplikasi',
//                       style: TextStyle(
//                           fontSize: 11, color: AppTheme.textSecondary)),
//                 ])),
//             ElevatedButton.icon(
//               icon: _creating
//                   ? const SizedBox(
//                       width: 14,
//                       height: 14,
//                       child: CircularProgressIndicator(
//                           strokeWidth: 2, color: Colors.white))
//                   : const Icon(Icons.cloud_upload_outlined, size: 16),
//               label: const Text('Buat Backup'),
//               style: ElevatedButton.styleFrom(
//                   backgroundColor: AppTheme.secondaryColor,
//                   foregroundColor: Colors.white),
//               onPressed: () async {
//                 setState(() => _creating = true);
//                 await Future.delayed(const Duration(seconds: 3));
//                 setState(() => _creating = false);
//               },
//             ),
//           ]),
//         ),
//       ]),
//       const SizedBox(height: 16),
//       _SettingsCard(title: 'Riwayat Backup', children: [
//         ..._backups.map((b) => Padding(
//             padding: const EdgeInsets.only(bottom: 10),
//             child: Row(children: [
//               Container(
//                   width: 36,
//                   height: 36,
//                   decoration: BoxDecoration(
//                       color: (b.$4 == 'Manual'
//                               ? AppTheme.secondaryColor
//                               : AppTheme.successColor)
//                           .withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(8)),
//                   child: Icon(Icons.folder_zip_outlined,
//                       size: 18,
//                       color: b.$4 == 'Manual'
//                           ? AppTheme.secondaryColor
//                           : AppTheme.successColor)),
//               const SizedBox(width: 12),
//               Expanded(
//                   child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                     Text(b.$1,
//                         style: const TextStyle(
//                             fontSize: 12, fontWeight: FontWeight.w600)),
//                     Text('${b.$2} • ${b.$3}',
//                         style: const TextStyle(
//                             fontSize: 10, color: AppTheme.textSecondary)),
//                   ])),
//               Container(
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
//                   decoration: BoxDecoration(
//                       color: (b.$4 == 'Manual'
//                               ? AppTheme.secondaryColor
//                               : AppTheme.successColor)
//                           .withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(20)),
//                   child: Text(b.$4,
//                       style: TextStyle(
//                           fontSize: 10,
//                           fontWeight: FontWeight.w700,
//                           color: b.$4 == 'Manual'
//                               ? AppTheme.secondaryColor
//                               : AppTheme.successColor))),
//               const SizedBox(width: 8),
//               IconButton(
//                   icon: const Icon(Icons.download_outlined,
//                       size: 18, color: AppTheme.textSecondary),
//                   onPressed: () {}),
//               IconButton(
//                   icon: const Icon(Icons.delete_outline,
//                       size: 18, color: AppTheme.errorColor),
//                   onPressed: () {}),
//             ]))),
//       ]),
//     ]));
//   }
// }

// // ── Integrasi API ─────────────────────────────────────────────────────────────
// class _ApiIntegrationSettings extends StatelessWidget {
//   const _ApiIntegrationSettings();

//   @override
//   Widget build(BuildContext context) {
//     return SingleChildScrollView(
//         child: Column(children: [
//       _SettingsCard(title: 'API Keys', children: [
//         const _TextField(
//             label: 'API Key Publik', initial: 'pk_live_xxxxxxxxxxxxxxxxxxxx'),
//         const _TextField(
//             label: 'API Key Rahasia',
//             initial: '',
//             isPassword: true,
//             hint: 'sk_live_xxxxxxxxxxxxxxxxxxxx'),
//         const SizedBox(height: 8),
//         ElevatedButton.icon(
//           icon: const Icon(Icons.refresh, size: 16),
//           label: const Text('Regenerate API Key'),
//           style: ElevatedButton.styleFrom(
//               backgroundColor: AppTheme.warningColor,
//               foregroundColor: Colors.white),
//           onPressed: () {},
//         ),
//       ]),
//       const SizedBox(height: 16),
//       _SettingsCard(title: 'Integrasi Pihak Ketiga', children: [
//         ...[
//           ('Midtrans', 'Payment Gateway', true, Icons.payment),
//           ('RajaOngkir', 'Cek Ongkir', true, Icons.local_shipping_outlined),
//           (
//             'Firebase',
//             'Push Notification',
//             false,
//             Icons.notifications_outlined
//           ),
//           ('Google Analytics', 'Analytics', false, Icons.analytics_outlined),
//         ].map((i) => Padding(
//             padding: const EdgeInsets.only(bottom: 12),
//             child: Row(children: [
//               Container(
//                   width: 36,
//                   height: 36,
//                   decoration: BoxDecoration(
//                       color: AppTheme.bgLight,
//                       borderRadius: BorderRadius.circular(8)),
//                   child: Icon(i.$4, size: 18, color: AppTheme.textSecondary)),
//               const SizedBox(width: 12),
//               Expanded(
//                   child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                     Text(i.$1,
//                         style: const TextStyle(
//                             fontSize: 13, fontWeight: FontWeight.w600)),
//                     Text(i.$2,
//                         style: const TextStyle(
//                             fontSize: 11, color: AppTheme.textSecondary)),
//                   ])),
//               Container(
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
//                   decoration: BoxDecoration(
//                       color: (i.$3
//                               ? AppTheme.successColor
//                               : AppTheme.textSecondary)
//                           .withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(20)),
//                   child: Text(i.$3 ? 'Terhubung' : 'Nonaktif',
//                       style: TextStyle(
//                           fontSize: 10,
//                           fontWeight: FontWeight.w700,
//                           color: i.$3
//                               ? AppTheme.successColor
//                               : AppTheme.textSecondary))),
//               const SizedBox(width: 8),
//               TextButton(
//                   onPressed: () {},
//                   child: Text(i.$3 ? 'Kelola' : 'Hubungkan',
//                       style: const TextStyle(fontSize: 12))),
//             ]))),
//       ]),
//     ]));
//   }
// }

// // ── Shared helpers ────────────────────────────────────────────────────────────
// class _DropdownRow extends StatelessWidget {
//   final String label, value;
//   final List<String> items;
//   final ValueChanged<String?> onChanged;
//   const _DropdownRow(
//       {required this.label,
//       required this.value,
//       required this.items,
//       required this.onChanged});

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//         padding: const EdgeInsets.only(bottom: 14),
//         child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//           Text(label,
//               style:
//                   const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
//           const SizedBox(height: 4),
//           DropdownButtonFormField<String>(
//             value: value,
//             decoration: InputDecoration(
//                 border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(8),
//                     borderSide: const BorderSide(color: AppTheme.borderLight)),
//                 contentPadding:
//                     const EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
//             items: items
//                 .map((i) => DropdownMenuItem(
//                     value: i,
//                     child: Text(i, style: const TextStyle(fontSize: 13))))
//                 .toList(),
//             onChanged: onChanged,
//           ),
//         ]));
//   }
// }
// Lokasi: flutter_app/lib/presentation/screens/settings/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/providers/settings_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int _selectedNav = 0;

  final _navItems = [
    (Icons.settings_outlined, 'Umum'),
    (Icons.notifications_outlined, 'Notifikasi'),
    (Icons.palette_outlined, 'Tampilan'),
    (Icons.language_outlined, 'Bahasa & Wilayah'),
    (Icons.backup_outlined, 'Backup'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SettingsProvider>().fetchSettings();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (ctx, prov, _) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Pengaturan Sistem',
                            style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.textPrimary)),
                        Text('Kelola konfigurasi aplikasi',
                            style: TextStyle(
                                fontSize: 13, color: AppTheme.textSecondary)),
                      ],
                    ),
                  ),
                  if (prov.loading)
                    const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2)),
                  if (prov.successMessage != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                          color: const Color(0xFFE8FFF0),
                          borderRadius: BorderRadius.circular(8)),
                      child: Text(prov.successMessage!,
                          style: const TextStyle(
                              color: Color(0xFF00C853),
                              fontSize: 12,
                              fontWeight: FontWeight.w600)),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Sidebar Nav
                    SizedBox(
                      width: 200,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceLight,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppTheme.borderLight),
                        ),
                        child: Column(
                          children: _navItems
                              .asMap()
                              .entries
                              .map((e) => _NavItem(
                                    icon: e.value.$1,
                                    label: e.value.$2,
                                    active: _selectedNav == e.key,
                                    onTap: () {
                                      setState(() => _selectedNav = e.key);
                                      prov.clearMessages();
                                    },
                                  ))
                              .toList(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    // Content
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppTheme.borderLight),
                        ),
                        child: prov.loading
                            ? const Center(child: CircularProgressIndicator())
                            : _buildContent(prov),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContent(SettingsProvider prov) {
    switch (_selectedNav) {
      case 0:
        return _GeneralSettings(prov: prov);
      case 1:
        return _NotifSettings();
      case 2:
        return _DisplaySettings();
      default:
        return _ComingSoon(_navItems[_selectedNav].$2);
    }
  }
}

// ── General Settings ──────────────────────────────────────────────────────────
class _GeneralSettings extends StatefulWidget {
  final SettingsProvider prov;
  const _GeneralSettings({required this.prov});
  @override
  State<_GeneralSettings> createState() => _GeneralSettingsState();
}

class _GeneralSettingsState extends State<_GeneralSettings> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.prov.appName);
    _emailCtrl = TextEditingController(text: widget.prov.appEmail);
    _phoneCtrl = TextEditingController(text: widget.prov.appPhone);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Pengaturan Umum',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary)),
          const SizedBox(height: 4),
          const Text('Informasi dasar aplikasi',
              style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
          const Divider(height: 32),
          _Field(
              label: 'Nama Aplikasi',
              controller: _nameCtrl,
              hint: 'AdminPanel Pro'),
          const SizedBox(height: 16),
          _Field(
              label: 'Email Kontak',
              controller: _emailCtrl,
              hint: 'admin@domain.com'),
          const SizedBox(height: 16),
          _Field(
              label: 'Nomor Telepon', controller: _phoneCtrl, hint: '+62 xxx'),
          const SizedBox(height: 24),
          SwitchListTile(
            title: const Text('Mode Maintenance',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            subtitle: const Text('Nonaktifkan akses publik sementara',
                style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
            value: widget.prov.maintenance,
            onChanged: (v) => widget.prov.saveSettings({'maintenance': v}),
            activeColor: AppTheme.secondaryColor,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: widget.prov.saving
                  ? null
                  : () {
                      widget.prov.saveSettings({
                        'app_name': _nameCtrl.text,
                        'app_email': _emailCtrl.text,
                        'app_phone': _phoneCtrl.text,
                      });
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.secondaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: widget.prov.saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Text('Simpan Pengaturan',
                      style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Notif Settings ────────────────────────────────────────────────────────────
class _NotifSettings extends StatefulWidget {
  @override
  State<_NotifSettings> createState() => _NotifSettingsState();
}

class _NotifSettingsState extends State<_NotifSettings> {
  bool _push = true, _email = true, _orderNotif = true, _stockAlert = true;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Notifikasi',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary)),
            const Divider(height: 32),
            SwitchListTile(
                title: const Text('Push Notification',
                    style: TextStyle(fontSize: 13)),
                value: _push,
                onChanged: (v) => setState(() => _push = v),
                activeColor: AppTheme.secondaryColor),
            SwitchListTile(
                title: const Text('Email Notification',
                    style: TextStyle(fontSize: 13)),
                value: _email,
                onChanged: (v) => setState(() => _email = v),
                activeColor: AppTheme.secondaryColor),
            SwitchListTile(
                title: const Text('Notifikasi Order Baru',
                    style: TextStyle(fontSize: 13)),
                value: _orderNotif,
                onChanged: (v) => setState(() => _orderNotif = v),
                activeColor: AppTheme.secondaryColor),
            SwitchListTile(
                title: const Text('Alert Stok Menipis',
                    style: TextStyle(fontSize: 13)),
                value: _stockAlert,
                onChanged: (v) => setState(() => _stockAlert = v),
                activeColor: AppTheme.secondaryColor),
          ],
        ),
      );
}

// ── Display Settings ──────────────────────────────────────────────────────────
class _DisplaySettings extends StatefulWidget {
  @override
  State<_DisplaySettings> createState() => _DisplaySettingsState();
}

class _DisplaySettingsState extends State<_DisplaySettings> {
  bool _darkMode = false;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tampilan',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary)),
            const Divider(height: 32),
            SwitchListTile(
              title: const Text('Mode Gelap', style: TextStyle(fontSize: 13)),
              subtitle: const Text('Aktifkan tampilan dark mode',
                  style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
              value: _darkMode,
              onChanged: (v) => setState(() => _darkMode = v),
              activeColor: AppTheme.secondaryColor,
            ),
          ],
        ),
      );
}

class _ComingSoon extends StatelessWidget {
  final String label;
  const _ComingSoon(this.label);
  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.construction_rounded,
                size: 48, color: AppTheme.textMuted),
            const SizedBox(height: 12),
            Text('$label — Segera Hadir',
                style:
                    const TextStyle(color: AppTheme.textMuted, fontSize: 14)),
          ],
        ),
      );
}

// ── Shared Widgets ────────────────────────────────────────────────────────────
class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _NavItem(
      {required this.icon,
      required this.label,
      required this.active,
      required this.onTap});
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: active
                ? AppTheme.secondaryColor.withOpacity(0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: active
                ? Border.all(color: AppTheme.secondaryColor.withOpacity(0.3))
                : null,
          ),
          child: Row(
            children: [
              Icon(icon,
                  size: 18,
                  color: active ? AppTheme.secondaryColor : AppTheme.textMuted),
              const SizedBox(width: 10),
              Text(label,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                      color: active
                          ? AppTheme.secondaryColor
                          : AppTheme.textPrimary)),
            ],
          ),
        ),
      );
}

class _Field extends StatelessWidget {
  final String label, hint;
  final TextEditingController controller;
  const _Field(
      {required this.label, required this.hint, required this.controller});
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary)),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle:
                  const TextStyle(fontSize: 12, color: AppTheme.textMuted),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: AppTheme.borderLight)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: AppTheme.borderLight)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppTheme.secondaryColor)),
            ),
            style: const TextStyle(fontSize: 13),
          ),
        ],
      );
}
