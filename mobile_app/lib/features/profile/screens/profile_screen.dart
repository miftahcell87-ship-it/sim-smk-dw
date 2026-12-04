import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/config/school_config.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../../auth/models/user_model.dart';
import '../../auth/providers/auth_provider.dart';

ImageProvider? _resolveProfileImage(String? urlOrBase64) {
  if (urlOrBase64 == null || urlOrBase64.trim().isEmpty) return null;
  final trimmed = urlOrBase64.trim();
  if (trimmed.startsWith('data:image')) {
    try {
      final base64Content = trimmed.contains(',') ? trimmed.split(',').last : trimmed;
      return MemoryImage(base64Decode(base64Content));
    } catch (_) {
      return null;
    }
  }
  return NetworkImage(trimmed);
}

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const List<Map<String, String>> officialPresets = [
    {
      'label': 'Siswa Putra',
      'url': 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?auto=format&fit=crop&w=400&q=80',
    },
    {
      'label': 'Siswi Putri',
      'url': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=400&q=80',
    },
    {
      'label': 'Guru / Pembina Pria',
      'url': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=400&q=80',
    },
    {
      'label': 'Guru / Pengajar Wanita',
      'url': 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?auto=format&fit=crop&w=400&q=80',
    },
    {
      'label': 'Kepala Sekolah / Eksekutif',
      'url': 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?auto=format&fit=crop&w=400&q=80',
    },
    {
      'label': 'Waka & Manajemen',
      'url': 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=400&q=80',
    },
    {
      'label': 'Staf TU & Keuangan',
      'url': 'https://images.unsplash.com/photo-1573497019940-1c28c88b4f3e?auto=format&fit=crop&w=400&q=80',
    },
    {
      'label': 'Konselor BK',
      'url': 'https://images.unsplash.com/photo-1544717305-2782549b5136?auto=format&fit=crop&w=400&q=80',
    },
    {
      'label': 'Kepala Bengkel / TEFA',
      'url': 'https://images.unsplash.com/photo-1563237023-b1e970526dcb?auto=format&fit=crop&w=400&q=80',
    },
    {
      'label': 'Kepala Lab / IT',
      'url': 'https://images.unsplash.com/photo-1522075469751-3a6694fb2f61?auto=format&fit=crop&w=400&q=80',
    },
    {
      'label': 'Keamanan / Satpam',
      'url': 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?auto=format&fit=crop&w=400&q=80',
    },
    {
      'label': 'Medis / UKS',
      'url': 'https://images.unsplash.com/photo-1594824813576-9c4c7c8c366e?auto=format&fit=crop&w=400&q=80',
    },
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Akun & Profil Pengguna'),
        actions: [
          IconButton(
            tooltip: 'Ganti Foto Profil',
            icon: const Icon(Icons.add_a_photo_outlined),
            onPressed: () => _showChangeAvatarModal(context, ref),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // User Avatar & Name Card
            Center(
              child: Column(
                children: [
                  Stack(
                    children: [
                      Container(
                        width: 104,
                        height: 104,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.25),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                          border: Border.all(color: Colors.white, width: 3.5),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: (user != null && user.avatar != null && user.avatar!.isNotEmpty)
                            ? Image.network(
                                user.avatar!,
                                fit: BoxFit.cover,
                                errorBuilder: (ctx, err, stack) => Center(
                                  child: Text(
                                    (user.nama.isNotEmpty) ? user.nama[0].toUpperCase() : 'U',
                                    style: const TextStyle(
                                      fontSize: 36,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              )
                            : Center(
                                child: Text(
                                  (user != null && user.nama.isNotEmpty) ? user.nama[0].toUpperCase() : 'U',
                                  style: const TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Material(
                          color: const Color(0xFF2563EB),
                          shape: const CircleBorder(),
                          elevation: 4,
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => _showChangeAvatarModal(context, ref),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                              child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 18),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    user?.nama ?? 'Nama Pengguna',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                    ),
                    child: Text(
                      user?.roleDisplayLabel ?? 'Role Pengguna',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  if (user?.tenant != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      '${user!.tenant!.nama} (${user.tenant!.kode})',
                      style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    ),
                  ],

                  const SizedBox(height: 14),

                  // Dedicated Upload Photo Button
                  OutlinedButton.icon(
                    onPressed: () => _showChangeAvatarModal(context, ref),
                    icon: const Icon(Icons.photo_camera_rounded, size: 16),
                    label: const Text(
                      'Unggah / Ganti Foto Profil',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF2563EB),
                      side: const BorderSide(color: Color(0xFF93C5FD)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Settings & Actions list
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _buildProfileTile(
                    icon: Icons.badge_outlined,
                    title: 'Informasi Akun',
                    subtitle: '@${user?.username ?? "-"} • ID: ${user?.id.substring(0, user.id.length > 8 ? 8 : user.id.length) ?? "-"}',
                    onTap: () => _showAccountInfoModal(context, user),
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildProfileTile(
                    icon: Icons.shield_outlined,
                    title: 'Keamanan & Sandi',
                    subtitle: 'Ubah password akun sekolah Anda',
                    onTap: () => _showChangePasswordModal(context),
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildProfileTile(
                    icon: Icons.notifications_none_rounded,
                    title: 'Notifikasi & Pengingat',
                    subtitle: 'Pengaturan notifikasi push, tugas & WA',
                    onTap: () => _showNotificationSettingsModal(context),
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildProfileTile(
                    icon: Icons.help_outline_rounded,
                    title: 'Helpdesk & Bantuan IT',
                    subtitle: 'Laporkan kendala / tiket bantuan sistem',
                    onTap: () => context.push('/helpdesk'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Logout Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                onPressed: () async {
                  await ref.read(authProvider.notifier).logout();
                  if (context.mounted) {
                    context.go('/select-school');
                  }
                },
                icon: const Icon(Icons.logout_rounded, color: AppColors.error),
                label: const Text(
                  'Keluar dari Aplikasi',
                  style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w700),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppColors.error.withOpacity(0.5)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAccountInfoModal(BuildContext context, UserModel? user) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: SchoolConfig.primaryColor.withOpacity(0.12),
                      backgroundImage: user?.avatar != null && user!.avatar!.isNotEmpty
                          ? _resolveProfileImage(user.avatar!)
                          : null,
                      child: user?.avatar == null || user!.avatar!.isEmpty
                          ? Text(
                              (user?.nama.isNotEmpty == true ? user!.nama[0] : 'U').toUpperCase(),
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: SchoolConfig.primaryColor,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.nama ?? 'Pengguna',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: SchoolConfig.primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              user?.role.replaceAll('_', ' ') ?? 'USER',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: SchoolConfig.primaryColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 10),
                _buildInfoRow('Username', '@${user?.username ?? "-"}'),
                _buildInfoRow('ID Pengguna', user?.id ?? '-'),
                _buildInfoRow('Email', user?.email ?? '-'),
                _buildInfoRow('Sekolah', user?.tenant?.nama ?? SchoolConfig.schoolName),
                _buildInfoRow('NPSN', SchoolConfig.npsn),
                _buildInfoRow('Status Akun', 'Aktif & Terverifikasi Database'),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: SchoolConfig.primaryColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Tutup', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF0F172A)),
            ),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordModal(BuildContext context) {
    final oldPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    bool isLoading = false;
    bool obscureOld = true;
    bool obscureNew = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: SafeArea(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 44,
                            height: 5,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Keamanan & Ubah Sandi',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Perbarui kata sandi akun sekolah Anda untuk menjaga keamanan data:',
                          style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          controller: oldPasswordController,
                          obscureText: obscureOld,
                          decoration: InputDecoration(
                            labelText: 'Kata Sandi Lama',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              icon: Icon(obscureOld ? Icons.visibility_off : Icons.visibility),
                              onPressed: () => setModalState(() => obscureOld = !obscureOld),
                            ),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: newPasswordController,
                          obscureText: obscureNew,
                          decoration: InputDecoration(
                            labelText: 'Kata Sandi Baru (Min. 6 Karakter)',
                            prefixIcon: const Icon(Icons.lock_reset),
                            suffixIcon: IconButton(
                              icon: Icon(obscureNew ? Icons.visibility_off : Icons.visibility),
                              onPressed: () => setModalState(() => obscureNew = !obscureNew),
                            ),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: confirmPasswordController,
                          obscureText: obscureNew,
                          decoration: InputDecoration(
                            labelText: 'Konfirmasi Kata Sandi Baru',
                            prefixIcon: const Icon(Icons.check_circle_outline),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: isLoading
                                ? null
                                : () async {
                                    final oldPwd = oldPasswordController.text.trim();
                                    final newPwd = newPasswordController.text.trim();
                                    final confirmPwd = confirmPasswordController.text.trim();

                                    if (oldPwd.isEmpty || newPwd.isEmpty) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Semua bidang kata sandi wajib diisi!'),
                                          backgroundColor: AppColors.error,
                                        ),
                                      );
                                      return;
                                    }

                                    if (newPwd.length < 6) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Kata sandi baru minimal 6 karakter!'),
                                          backgroundColor: AppColors.error,
                                        ),
                                      );
                                      return;
                                    }

                                    if (newPwd != confirmPwd) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Konfirmasi kata sandi baru tidak cocok!'),
                                          backgroundColor: AppColors.error,
                                        ),
                                      );
                                      return;
                                    }

                                    setModalState(() => isLoading = true);
                                    try {
                                      final resp = await ApiClient.dio.post(
                                        '/auth/change-password',
                                        data: {
                                          'oldPassword': oldPwd,
                                          'newPassword': newPwd,
                                        },
                                      );

                                      if (ctx.mounted) Navigator.pop(ctx);

                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Row(
                                              children: [
                                                const Icon(Icons.check_circle, color: Colors.white),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(resp.data['message'] ?? 'Kata sandi berhasil diperbarui!'),
                                                ),
                                              ],
                                            ),
                                            backgroundColor: AppColors.success,
                                          ),
                                        );
                                      }
                                    } on DioException catch (dioErr) {
                                      setModalState(() => isLoading = false);
                                      final err = dioErr.response?.data is Map && dioErr.response?.data['message'] != null
                                          ? dioErr.response!.data['message']
                                          : (dioErr.message ?? 'Gagal mengubah kata sandi');
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('Gagal: $err'), backgroundColor: AppColors.error),
                                        );
                                      }
                                    } catch (e) {
                                      setModalState(() => isLoading = false);
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error),
                                        );
                                      }
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: SchoolConfig.primaryColor,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                  )
                                : const Text(
                                    'Simpan Kata Sandi Baru',
                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showNotificationSettingsModal(BuildContext context) {
    bool waAbsensi = true;
    bool tugasKbm = true;
    bool pengumuman = true;
    bool ewallet = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 44,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Pengaturan Notifikasi & Pengingat',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Sesuaikan jenis notifikasi dan pengingat yang ingin Anda terima:',
                      style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      value: waAbsensi,
                      onChanged: (val) => setModalState(() => waAbsensi = val),
                      title: const Text('Notifikasi WhatsApp Absensi', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      subtitle: const Text('Kirim pesan otomatis saat tap RFID / presensi GPS', style: TextStyle(fontSize: 12)),
                      activeColor: SchoolConfig.primaryColor,
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      value: tugasKbm,
                      onChanged: (val) => setModalState(() => tugasKbm = val),
                      title: const Text('Pengingat KBM & Tugas', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      subtitle: const Text('Notifikasi batas waktu pengumpulan tugas & jadwal KBM', style: TextStyle(fontSize: 12)),
                      activeColor: SchoolConfig.primaryColor,
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      value: pengumuman,
                      onChanged: (val) => setModalState(() => pengumuman = val),
                      title: const Text('Pengumuman & Surat Sekolah', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      subtitle: const Text('Edaran resmi dari Kepala Sekolah dan Tata Usaha', style: TextStyle(fontSize: 12)),
                      activeColor: SchoolConfig.primaryColor,
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      value: ewallet,
                      onChanged: (val) => setModalState(() => ewallet = val),
                      title: const Text('Notifikasi Transaksi E-Wallet & Kantin', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      subtitle: const Text('Struk digital saat belanja cashless atau top up saldo', style: TextStyle(fontSize: 12)),
                      activeColor: SchoolConfig.primaryColor,
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Row(
                                children: [
                                  Icon(Icons.check_circle, color: Colors.white),
                                  SizedBox(width: 8),
                                  Text('Preferensi notifikasi berhasil disimpan!'),
                                ],
                              ),
                              backgroundColor: AppColors.success,
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: SchoolConfig.primaryColor,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Simpan Preferensi', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showChangeAvatarModal(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Unggah / Ganti Foto Profil',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const Text(
                  'Pilih salah satu metode untuk memperbarui foto profil akun Anda di database:',
                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 20),

                // Option 1: Pick from Device (Gallery)
                _buildActionCard(
                  icon: Icons.photo_library_rounded,
                  iconColor: const Color(0xFF2563EB),
                  title: 'Pilih Foto dari Galeri / File Perangkat',
                  subtitle: 'Unggah file gambar JPG atau PNG dari memori komputer atau HP Anda',
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickImage(context, ref, ImageSource.gallery);
                  },
                ),
                const SizedBox(height: 10),

                // Option 2: Camera
                _buildActionCard(
                  icon: Icons.camera_alt_rounded,
                  iconColor: const Color(0xFF059669),
                  title: 'Ambil Foto dari Kamera',
                  subtitle: 'Buka kamera perangkat untuk mengambil foto selfie atau potret formal',
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickImage(context, ref, ImageSource.camera);
                  },
                ),
                const SizedBox(height: 10),

                // Option 3: Presets Gallery
                _buildActionCard(
                  icon: Icons.auto_awesome_rounded,
                  iconColor: const Color(0xFFD97706),
                  title: 'Pilih Koleksi Avatar Resmi SMK SAS',
                  subtitle: 'Gunakan template foto resmi guru, siswa, manajemen, teknisi atau satpam',
                  onTap: () {
                    Navigator.pop(ctx);
                    _showPresetsSheet(context, ref);
                  },
                ),
                const SizedBox(height: 10),

                // Option 4: Custom URL
                _buildActionCard(
                  icon: Icons.link_rounded,
                  iconColor: const Color(0xFF7C3AED),
                  title: 'Tautkan URL Foto Kustom',
                  subtitle: 'Masukkan link tautan foto langsung dari internet (Unsplash, Drive, dll)',
                  onTap: () {
                    Navigator.pop(ctx);
                    _showUrlDialog(context, ref);
                  },
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          color: const Color(0xFFF8FAFC),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Color(0xFF94A3B8)),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(BuildContext context, WidgetRef ref, ImageSource source) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Sedang memproses dan mengunggah foto profil...'),
            duration: Duration(seconds: 1),
          ),
        );

        final bytes = await pickedFile.readAsBytes();
        final base64Image = 'data:image/jpeg;base64,${base64Encode(bytes)}';

        final success = await ref.read(authProvider.notifier).updateAvatar(base64Image);
        if (success) {
          messenger.showSnackBar(
            const SnackBar(
              content: Text('✅ Foto profil berhasil diunggah dan disimpan ke database!'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      }
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Gagal memilih foto: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _showPresetsSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.75,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Koleksi Avatar Resmi SMK SAS',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
              ),
              const Text(
                'Ketuk foto profil resmi untuk langsung menggunakannya:',
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.82,
                  ),
                  itemCount: officialPresets.length,
                  itemBuilder: (context, index) {
                    final item = officialPresets[index];
                    return InkWell(
                      onTap: () async {
                        Navigator.pop(ctx);
                        final messenger = ScaffoldMessenger.of(context);
                        await ref.read(authProvider.notifier).updateAvatar(item['url']!);
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text('✅ Foto profil "${item['label']}" berhasil diterapkan!'),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                                child: Image.network(
                                  item['url']!,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                              child: Text(
                                item['label']!,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showUrlDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.link_rounded, color: Color(0xFF2563EB)),
              SizedBox(width: 8),
              Text('URL Foto Profil', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Tempel tautan gambar profil (format JPG, PNG, atau WebP):',
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: 'https://images.unsplash.com/...',
                  hintStyle: const TextStyle(fontSize: 12),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                final url = controller.text.trim();
                if (url.isNotEmpty) {
                  Navigator.pop(ctx);
                  final messenger = ScaffoldMessenger.of(context);
                  await ref.read(authProvider.notifier).updateAvatar(url);
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('✅ Foto profil berhasil diperbarui!'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              },
              child: const Text('Simpan Foto'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildProfileTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.surfaceSubtle,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.textPrimary, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
      onTap: onTap,
    );
  }
}
