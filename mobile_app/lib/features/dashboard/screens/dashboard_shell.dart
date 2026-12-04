import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/widgets/animated_smk_mascot.dart';
import '../../../core/widgets/premium_menu_card.dart';
import '../../auth/models/user_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../../profile/screens/profile_screen.dart';
import 'role_dashboard_view.dart';

class DashboardShell extends ConsumerStatefulWidget {
  const DashboardShell({super.key});

  @override
  ConsumerState<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends ConsumerState<DashboardShell> {
  int _currentIndex = 0;
  bool _isSidebarExpanded = true;

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final List<Widget> pages = [
      RoleDashboardView(user: user),
      _buildModulesGrid(user),
      _buildNotificationsView(),
      const ProfileScreen(),
    ];

    final isDesktop = Responsive.isDesktop(context);
    final isTablet = Responsive.isTablet(context);

    // Layout Universal: Desktop & Web (Sidebar + TopBar) vs Tablet vs Mobile (Bottom Nav)
    if (isDesktop || isTablet) {
      return Scaffold(
        body: Row(
          children: [
            // Left Sidebar / NavigationRail
            _buildDesktopSidebar(user, isTablet),
            // Right Main Content Area
            Expanded(
              child: Column(
                children: [
                  _buildDesktopTopBar(user),
                  Expanded(
                    child: ResponsiveContainer(
                      maxWidth: 1400,
                      child: IndexedStack(
                        index: _currentIndex,
                        children: pages,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Mobile Layout (< 768px)
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.primaryLight.withOpacity(0.3)),
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                'assets/images/smk_school_logo.jpg',
                fit: BoxFit.cover,
                errorBuilder: (ctx, err, stack) {
                  return Container(
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Center(
                      child: Icon(Icons.school, color: Colors.white, size: 20),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.tenant?.nama ?? 'DW REV.4.0',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          user.roleDisplayLabel,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.map_outlined),
            tooltip: 'Peta & GIS Kampus',
            onPressed: () => context.push('/campus-map'),
          ),
          IconButton(
            icon: const Badge(
              label: Text('3'),
              child: Icon(Icons.notifications_outlined),
            ),
            onPressed: () {
              setState(() {
                _currentIndex = 2;
              });
            },
          ),
          GestureDetector(
            onTap: () {
              setState(() {
                _currentIndex = 3;
              });
            },
            child: Container(
              width: 32,
              height: 32,
              margin: const EdgeInsets.only(right: 14),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary, width: 1.5),
              ),
              clipBehavior: Clip.antiAlias,
              child: (user.avatar != null && user.avatar!.isNotEmpty)
                  ? Image.network(
                      user.avatar!,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, stack) => CircleAvatar(
                        backgroundColor: AppColors.primary.withOpacity(0.12),
                        child: Text(
                          user.nama.isNotEmpty ? user.nama[0].toUpperCase() : 'U',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary),
                        ),
                      ),
                    )
                  : CircleAvatar(
                      backgroundColor: AppColors.primary.withOpacity(0.12),
                      child: Text(
                        user.nama.isNotEmpty ? user.nama[0].toUpperCase() : 'U',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary),
                      ),
                    ),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        backgroundColor: Colors.white,
        elevation: 10,
        indicatorColor: AppColors.primary.withOpacity(0.12),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard, color: AppColors.primary),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded, color: AppColors.primary),
            label: 'Modul',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_none_rounded),
            selectedIcon: Icon(Icons.notifications, color: AppColors.primary),
            label: 'Notifikasi',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person, color: AppColors.primary),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopSidebar(UserModel user, bool isTablet) {
    final isExpanded = _isSidebarExpanded && !isTablet;
    final sidebarWidth = isExpanded ? 260.0 : 80.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: sidebarWidth,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          right: BorderSide(color: Colors.grey.shade200, width: 1.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          // Logo & School Branding Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.asset(
                    'assets/images/smk_school_logo.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, err, stack) {
                      return Container(
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Icon(Icons.school, color: Colors.white, size: 24),
                        ),
                      );
                    },
                  ),
                ),
                if (isExpanded) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'DW REV.4.0',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                            letterSpacing: -0.3,
                          ),
                        ),
                        Text(
                          user.tenant?.nama ?? 'SMKS Dharma Wanita Kromengan',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Navigation Menu Items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              children: [
                _buildSidebarNavItem(
                  index: 0,
                  icon: Icons.dashboard_outlined,
                  selectedIcon: Icons.dashboard_rounded,
                  title: 'Beranda',
                  isExpanded: isExpanded,
                ),
                _buildSidebarNavItem(
                  index: 1,
                  icon: Icons.grid_view_outlined,
                  selectedIcon: Icons.grid_view_rounded,
                  title: _getModuleNavTitle(user),
                  isExpanded: isExpanded,
                ),
                _buildSidebarNavItem(
                  index: 2,
                  icon: Icons.notifications_none_rounded,
                  selectedIcon: Icons.notifications_rounded,
                  title: 'Notifikasi',
                  badgeText: '3',
                  isExpanded: isExpanded,
                ),
                _buildSidebarNavItem(
                  index: 3,
                  icon: Icons.person_outline_rounded,
                  selectedIcon: Icons.person_rounded,
                  title: 'Profil Saya',
                  isExpanded: isExpanded,
                ),
                ..._buildRoleSidebarActions(context, user, isExpanded),
              ],
            ),
          ),

          // User Card Profile at Bottom
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primary.withOpacity(0.2), width: 1.5),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: (user.avatar != null && user.avatar!.isNotEmpty)
                      ? Image.network(
                          user.avatar!,
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, err, stack) => CircleAvatar(
                            radius: 18,
                            backgroundColor: AppColors.primary.withOpacity(0.12),
                            child: Text(
                              user.nama.isNotEmpty ? user.nama[0].toUpperCase() : 'U',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        )
                      : CircleAvatar(
                          radius: 18,
                          backgroundColor: AppColors.primary.withOpacity(0.12),
                          child: Text(
                            user.nama.isNotEmpty ? user.nama[0].toUpperCase() : 'U',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                              fontSize: 14,
                            ),
                          ),
                        ),
                ),
                if (isExpanded) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.nama,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          user.roleDisplayLabel,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout, size: 18, color: Colors.red),
                    tooltip: 'Keluar',
                    onPressed: () {
                      ref.read(authProvider.notifier).logout();
                      context.go('/select-school');
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarNavItem({
    required int index,
    required IconData icon,
    required IconData selectedIcon,
    required String title,
    String? badgeText,
    required bool isExpanded,
  }) {
    final isSelected = _currentIndex == index;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        onTap: () => setState(() => _currentIndex = index),
        borderRadius: BorderRadius.circular(12),
        hoverColor: AppColors.primary.withOpacity(0.04),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: isExpanded ? 14 : 0,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary.withOpacity(0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: isSelected ? Border.all(color: AppColors.primary.withOpacity(0.2)) : null,
          ),
          child: Row(
            mainAxisAlignment: isExpanded ? MainAxisAlignment.start : MainAxisAlignment.center,
            children: [
              Icon(
                isSelected ? selectedIcon : icon,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
                size: 22,
              ),
              if (isExpanded) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? AppColors.primary : AppColors.textPrimary,
                    ),
                  ),
                ),
                if (badgeText != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      badgeText,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSidebarActionItem({
    required IconData icon,
    required String title,
    String? badgeText,
    required bool isExpanded,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        hoverColor: AppColors.primary.withOpacity(0.06),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: isExpanded ? 14 : 0,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: isExpanded ? MainAxisAlignment.start : MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: AppColors.primaryDark,
                size: 22,
              ),
              if (isExpanded) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                if (badgeText != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      badgeText,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopTopBar(UserModel user) {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          IconButton(
            icon: Icon(_isSidebarExpanded ? Icons.menu_open : Icons.menu),
            tooltip: 'Sembunyikan / Tampilkan Sidebar',
            onPressed: () {
              setState(() {
                _isSidebarExpanded = !_isSidebarExpanded;
              });
            },
          ),
          const SizedBox(width: 12),
          Text(
            _getTopBarTitle(user, _currentIndex),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const Spacer(),
          // Desktop Global Search Box
          Container(
            width: 280,
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: const Row(
              children: [
                Icon(Icons.search, size: 18, color: Colors.grey),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Cari modul, surat, data...',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.map_outlined),
            tooltip: 'Peta & GIS Kampus 2D',
            onPressed: () => context.push('/campus-map'),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Badge(
              label: Text('3'),
              child: Icon(Icons.notifications_none_outlined),
            ),
            onPressed: () => setState(() => _currentIndex = 2),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.verified_user, size: 16, color: AppColors.primary),
                const SizedBox(width: 6),
                Text(
                  user.roleDisplayLabel,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModulesGrid(UserModel user) {
    final modules = _getFilteredModulesForRole(user);
    final columns = Responsive.getGridCount(context, mobile: 3, tablet: 4, desktop: 6, widescreen: 8);

    return Scaffold(
      appBar: Responsive.isMobile(context)
          ? AppBar(
              title: Text('Modul ${user.roleDisplayLabel} (${modules.length} Modul)'),
            )
          : null,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedSmkMascotBanner(
              title: _getModuleBannerTitle(user),
              subtitle: _getModuleBannerSubtitle(user),
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 0.94,
              ),
              itemCount: modules.length,
              itemBuilder: (context, index) {
                final m = modules[index];
                return PremiumMenuCard(
                  title: m['title'] as String,
                  assetIcon: m['assetIcon'] as String?,
                  fallbackIcon: m['icon'] as IconData,
                  color: m['color'] as Color,
                  badge: m['badge'] as String?,
                  onTap: () => context.push(m['route'] as String),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _getTopBarTitle(UserModel user, int index) {
    if (index == 0) {
      if (user.isSuperAdmin || user.isAdminSekolah) return 'Pusat Kendali Administrasi';
      if (user.isKepalaSekolah) return 'Dashboard Eksekutif';
      if (user.role == 'BENDAHARA') return 'Pusat Keuangan & Kasir';
      if (user.role == 'KTU' || user.role == 'STAF_TU') return 'Pusat Administrasi & Persuratan';
      if (user.role == 'WALI_KELAS') return 'Pusat Komando Rombel';
      if (user.role == 'GURU_BK' || user.role == 'KOORDINATOR_BK') return 'Pusat Layanan Konseling & BK';
      if (user.role.contains('BENGKEL')) return 'Unit Produksi TEFA Bengkel';
      if (user.role.contains('LAB')) return 'Laboratorium Komputer & Sains';
      if (user.role.contains('PERPUS')) return 'Layanan Perpustakaan Digital';
      if (user.isSatpam) return 'Pos Keamanan Gerbang';
      if (user.isSiswa) return 'Portal Siswa & Belajar';
      if (user.isGuru) return 'Portal Guru & Pengajar';
      return 'Dashboard ${user.roleDisplayLabel}';
    } else if (index == 1) {
      if (user.isSuperAdmin || user.isAdminSekolah) return 'Katalog Semua Modul (31 Modul)';
      return 'Katalog Layanan ${user.roleDisplayLabel}';
    } else if (index == 2) {
      return 'Pusat Notifikasi';
    } else {
      return 'Profil Pengguna';
    }
  }

  String _getModuleNavTitle(UserModel user) {
    final filtered = _getFilteredModulesForRole(user);
    if (user.isSuperAdmin || user.isAdminSekolah) {
      return 'Semua Modul (${filtered.length})';
    }
    return 'Modul ${user.roleDisplayLabel.split(" ").first} (${filtered.length})';
  }

  String _getModuleBannerTitle(UserModel user) {
    if (user.isSiswa) return 'PORTAL SISWA DW REV.4.0 🚀';
    if (user.isSatpam) return 'POS KEAMANAN GERBANG 🛡️';
    if (user.role == 'BENDAHARA') return 'PORTAL KEUANGAN & KASIR 💰';
    if (user.role == 'WALI_KELAS') return 'PUSAT KOMANDO WALI KELAS 👥';
    if (user.role == 'GURU_BK' || user.role == 'KOORDINATOR_BK') return 'LAYANAN BIMBINGAN KONSELING 🤝';
    if (user.role.contains('BENGKEL')) return 'BENGKEL TSM TEFA MOTOR 🔧';
    if (user.role.contains('LAB')) return 'LABORATORIUM IT & IPAS 💻';
    if (user.role.contains('PERPUS')) return 'PERPUSTAKAAN DIGITAL 📚';
    if (user.isGuru) return 'PORTAL GURU & PENGAJAR 📖';
    return 'E-EKOSISTEM DW REV.4.0 🚀';
  }

  String _getModuleBannerSubtitle(UserModel user) {
    if (user.isSiswa) return 'Akses materi belajar, ujian CBT online, e-Rapor nilai, saldo SAS Pay, dan presensi mandiri.';
    if (user.isSatpam) return 'Pantau tap kartu RFID gerbang, registrasi buku tamu digital, dan visitor pass pengunjung.';
    if (user.role == 'BENDAHARA') return 'Buku Kas Umum BOS/Komite, tagihan musim panen kopi/tebu, DPS, dan transaksi e-wallet.';
    if (user.role == 'WALI_KELAS') return 'Pantau 36 siswa rombel binaan, kelola leger nilai PTS/PAS, dan catatan e-rapor.';
    if (user.role == 'GURU_BK' || user.role == 'KOORDINATOR_BK') return 'Catat poin kedisiplinan siswa, buku konseling privat, dan surat pemanggilan orang tua.';
    if (user.isGuru) return 'Manajemen jadwal mengajar KBM, absensi mata pelajaran, materi LMS, dan bank soal ujian CBT.';
    return 'Akses modul kejuruan, praktikum TEFA, CBT online, dan administrasi sekolah terpadu.';
  }

  static const List<Map<String, dynamic>> _allModules = [
    {'title': 'Absensi GPS', 'icon': Icons.location_on_outlined, 'color': AppColors.primary, 'route': '/absen-gps', 'assetIcon': 'assets/icons/icon_rfid_absen.jpg', 'badge': 'GPS'},
    {'title': 'Kartu RFID', 'icon': Icons.contactless_outlined, 'color': AppColors.accent, 'route': '/rfid-scan', 'assetIcon': 'assets/icons/icon_rfid_absen.jpg', 'badge': 'NFC'},
    {'title': 'Absen Mapel', 'icon': Icons.co_present_outlined, 'color': Color(0xFF0284C7), 'route': '/absen-mapel'},
    {'title': 'Rekap Absen', 'icon': Icons.analytics_outlined, 'color': Color(0xFF6366F1), 'route': '/rekap-absensi'},
    {'title': 'LMS Belajar', 'icon': Icons.menu_book_outlined, 'color': Color(0xFF0D9488), 'route': '/lms', 'assetIcon': 'assets/icons/icon_cbt_ujian.jpg'},
    {'title': 'Tugas Siswa', 'icon': Icons.assignment_turned_in_outlined, 'color': Color(0xFF4F46E5), 'route': '/cbt-exam', 'assetIcon': 'assets/icons/icon_cbt_ujian.jpg', 'badge': 'KBM'},
    {'title': 'e-Rapor', 'icon': Icons.grade_outlined, 'color': Color(0xFF8B5CF6), 'route': '/rapor', 'assetIcon': 'assets/icons/icon_surat_rapor.jpg'},
    {'title': 'Cetak Surat 50', 'icon': Icons.print_outlined, 'color': Color(0xFFEC4899), 'route': '/cetak-surat', 'assetIcon': 'assets/icons/icon_surat_rapor.jpg', 'badge': '50 Tpl'},
    {'title': 'Master Data', 'icon': Icons.storage_rounded, 'color': Color(0xFF0F172A), 'route': '/master-data', 'badge': 'Utama'},
    {'title': 'Tugas Tambahan & KPI', 'icon': Icons.assignment_turned_in_outlined, 'color': Color(0xFF0284C7), 'route': '/tugas-tambahan', 'badge': 'Jobdesk'},
    {'title': 'Sinkron Dapodik', 'icon': Icons.cloud_sync_outlined, 'color': Color(0xFF2563EB), 'route': '/dapodik-sync'},
    {'title': 'Keuangan & DPS', 'icon': Icons.account_balance_wallet_outlined, 'color': Color(0xFF059669), 'route': '/keuangan', 'badge': 'Tahunan'},
    {'title': 'Tata Usaha KTU', 'icon': Icons.mark_email_read_outlined, 'color': Color(0xFFD97706), 'route': '/ktu'},
    {'title': 'E-Wallet Siswa', 'icon': Icons.wallet_outlined, 'color': Color(0xFF10B981), 'route': '/ewallet', 'assetIcon': 'assets/icons/icon_ewallet_pay.jpg', 'badge': 'SAS Pay'},
    {'title': 'Kantin Sehat', 'icon': Icons.fastfood_outlined, 'color': Color(0xFFF97316), 'route': '/kantin'},
    {'title': 'Kesiswaan & BK', 'icon': Icons.psychology_outlined, 'color': Color(0xFFD946EF), 'route': '/bk'},
    {'title': 'Wali Kelas Hub', 'icon': Icons.supervised_user_circle_outlined, 'color': Color(0xFF7C3AED), 'route': '/wali-kelas'},
    {'title': 'Bengkel TSM', 'icon': Icons.build_outlined, 'color': Color(0xFF64748B), 'route': '/bengkel', 'assetIcon': 'assets/icons/icon_bengkel_motor.jpg', 'badge': 'TEFA'},
    {'title': 'Lab Komputer (TKJ)', 'icon': Icons.computer_outlined, 'color': Color(0xFF0284C7), 'route': '/lab-komputer', 'assetIcon': 'assets/icons/icon_lab_it_ipas.jpg', 'badge': 'TKJ'},
    {'title': 'Lab IPAS (Sains)', 'icon': Icons.biotech_outlined, 'color': Color(0xFF0F766E), 'route': '/lab-ipas', 'badge': 'PjBL'},
    {'title': 'Perpustakaan', 'icon': Icons.local_library_outlined, 'color': AppColors.info, 'route': '/perpus'},
    {'title': 'Prakerin DUDI', 'icon': Icons.apartment_outlined, 'color': Color(0xFFEA580C), 'route': '/prakerin'},
    {'title': 'Satpam & Tamu', 'icon': Icons.shield_outlined, 'color': Color(0xFF1E293B), 'route': '/satpam'},
    {'title': 'UKS Sekolah', 'icon': Icons.health_and_safety_outlined, 'color': Color(0xFFEF4444), 'route': '/uks'},
    {'title': 'Transportasi', 'icon': Icons.directions_bus_outlined, 'color': Color(0xFF0891B2), 'route': '/transportasi'},
    {'title': 'Alumni & BKK', 'icon': Icons.school_outlined, 'color': Color(0xFF8B5CF6), 'route': '/alumni'},
    {'title': 'Marketplace', 'icon': Icons.storefront_outlined, 'color': Color(0xFFCA8A04), 'route': '/marketplace'},
    {'title': 'Helpdesk IT', 'icon': Icons.support_agent_outlined, 'color': Color(0xFF10B981), 'route': '/helpdesk'},
    {'title': 'Chat Sekolah', 'icon': Icons.chat_bubble_outline, 'color': Color(0xFF6366F1), 'route': '/chat'},
    {'title': 'Server & DB', 'icon': Icons.dns_outlined, 'color': Color(0xFF0284C7), 'route': '/server-config', 'badge': 'Online'},
    {'title': 'WA Gateway', 'icon': Icons.mark_chat_read_outlined, 'color': Color(0xFF25D366), 'route': '/whatsapp-gateway', 'badge': 'WA'},
    {'title': 'Hardware Hub', 'icon': Icons.hardware_outlined, 'color': Color(0xFF475569), 'route': '/hardware-hub', 'badge': 'Alat'},
    {'title': 'Backup Data', 'icon': Icons.security_outlined, 'color': Color(0xFF0F172A), 'route': '/backup-restore', 'badge': 'Cloud'},
    {'title': 'Peta & GIS Kampus', 'icon': Icons.map_outlined, 'color': Color(0xFF0284C7), 'route': '/campus-map', 'badge': 'GIS 3D'},
    {'title': 'PPDB Online', 'icon': Icons.how_to_reg_rounded, 'color': Color(0xFF0F766E), 'route': '/ppdb', 'badge': '2026'},
  ];

  List<Map<String, dynamic>> _getFilteredModulesForRole(UserModel user) {
    final role = user.role;
    if (user.isSuperAdmin || user.isAdminSekolah) {
      return _allModules;
    }
    List<String> allowedRoutes = [];
    if (user.isKepalaSekolah) {
      allowedRoutes = [
        '/ppdb', '/master-data', '/tugas-tambahan', '/ktu', '/keuangan', '/rapor', '/cetak-surat',
        '/rekap-absensi', '/bk', '/prakerin', '/bengkel', '/lab-komputer', '/lab-ipas',
        '/perpus', '/satpam', '/chat', '/whatsapp-gateway'
      ];
    } else if (user.isSiswa) {
      allowedRoutes = [
        '/absen-gps', '/rfid-scan', '/lms', '/cbt-exam', '/rapor',
        '/ewallet', '/kantin', '/keuangan', '/marketplace', '/chat'
      ];
    } else if (user.isSatpam) {
      allowedRoutes = [
        '/satpam', '/rfid-scan', '/absen-gps', '/hardware-hub'
      ];
    } else if (role == 'BENDAHARA') {
      allowedRoutes = [
        '/keuangan', '/ewallet', '/kantin', '/cetak-surat', '/hardware-hub', '/whatsapp-gateway'
      ];
    } else if (role == 'KTU' || role == 'STAF_TU') {
      allowedRoutes = [
        '/ppdb', '/ktu', '/cetak-surat', '/master-data', '/rekap-absensi', '/dapodik-sync', '/whatsapp-gateway'
      ];
    } else if (role == 'WALI_KELAS') {
      allowedRoutes = [
        '/wali-kelas', '/tugas-tambahan', '/rapor', '/absen-mapel', '/rekap-absensi', '/bk', '/chat'
      ];
    } else if (role == 'GURU_BK' || role == 'KOORDINATOR_BK') {
      allowedRoutes = [
        '/bk', '/cetak-surat', '/chat', '/rekap-absensi', '/master-data', '/whatsapp-gateway'
      ];
    } else if (role.contains('BENGKEL') || role.contains('TSM')) {
      allowedRoutes = [
        '/bengkel', '/prakerin', '/marketplace', '/helpdesk'
      ];
    } else if (role == 'KEPALA_LAB_KOMPUTER') {
      allowedRoutes = [
        '/lab-komputer', '/cbt-exam', '/helpdesk', '/server-config'
      ];
    } else if (role == 'KEPALA_LAB_IPAS') {
      allowedRoutes = [
        '/lab-ipas', '/helpdesk', '/master-data'
      ];
    } else if (role.contains('LAB') || role == 'TEKNISI_LABORAN') {
      allowedRoutes = [
        '/lab-komputer', '/lab-ipas', '/cbt-exam', '/helpdesk', '/server-config'
      ];
    } else if (role.contains('PERPUS')) {
      allowedRoutes = [
        '/perpus', '/rfid-scan', '/dapodik-sync'
      ];
    } else if (user.isGuru) {
      allowedRoutes = [
        '/absen-gps', '/tugas-tambahan', '/absen-mapel', '/lms', '/cbt-exam', '/rapor', '/lab-komputer', '/lab-ipas', '/chat'
      ];
    } else {
      allowedRoutes = [
        '/absen-gps', '/rfid-scan', '/chat'
      ];
    }

    allowedRoutes.add('/campus-map');
    return _allModules.where((m) => allowedRoutes.contains(m['route'])).toList();
  }

  List<Widget> _buildRoleSidebarActions(BuildContext context, UserModel user, bool isExpanded) {
    final role = user.role;
    final List<Map<String, dynamic>> items = [];

    if (user.isSuperAdmin || user.isAdminSekolah) {
      items.addAll([
        {'icon': Icons.storage_rounded, 'title': 'Master Data Hub', 'badge': 'Master', 'route': '/master-data'},
        {'icon': Icons.dns_outlined, 'title': 'Server & DB Online', 'badge': 'Live', 'route': '/server-config'},
        {'icon': Icons.mark_chat_read_outlined, 'title': 'WhatsApp Gateway', 'badge': 'WA', 'route': '/whatsapp-gateway'},
        {'icon': Icons.print_outlined, 'title': 'Hardware & Struk', 'route': '/hardware-hub'},
        {'icon': Icons.backup_outlined, 'title': 'Backup Database', 'route': '/backup-restore'},
      ]);
    } else if (user.isKepalaSekolah) {
      items.addAll([
        {'icon': Icons.supervisor_account_outlined, 'title': 'Supervisi Guru', 'badge': 'GTK', 'route': '/master-data'},
        {'icon': Icons.mark_email_read_outlined, 'title': 'Disposisi Surat', 'badge': 'KTU', 'route': '/ktu'},
        {'icon': Icons.account_balance_wallet_outlined, 'title': 'Laporan Kas & BOS', 'route': '/keuangan'},
        {'icon': Icons.print_outlined, 'title': '50 Template Surat', 'route': '/cetak-surat'},
      ]);
    } else if (role == 'WAKA_KURIKULUM') {
      items.addAll([
        {'icon': Icons.school_outlined, 'title': 'Komando Kurikulum MLS', 'badge': 'MLS', 'route': '/dashboard'},
        {'icon': Icons.assignment_outlined, 'title': 'Perangkat Ajar & LMS', 'route': '/lms'},
        {'icon': Icons.quiz_outlined, 'title': 'Bank Soal CBT & Ujian', 'route': '/cbt-exam'},
        {'icon': Icons.grade_outlined, 'title': 'e-Rapor Merdeka', 'badge': 'Nilai', 'route': '/rapor'},
        {'icon': Icons.checklist_rtl_rounded, 'title': 'Jurnal & Absensi Mapel', 'route': '/absen-mapel'},
      ]);
    } else if (role == 'WAKA_KESISWAAN') {
      items.addAll([
        {'icon': Icons.groups_outlined, 'title': 'Komando Kesiswaan MLS', 'badge': 'MLS', 'route': '/dashboard'},
        {'icon': Icons.psychology_outlined, 'title': 'Disiplin Siswa & BK', 'badge': 'BK', 'route': '/bk'},
        {'icon': Icons.fact_check_outlined, 'title': 'Presensi GPS & RFID', 'route': '/rekap-absensi'},
        {'icon': Icons.how_to_reg_outlined, 'title': 'PPDB Siswa Baru', 'badge': 'PPDB', 'route': '/ppdb'},
        {'icon': Icons.emoji_events_outlined, 'title': 'Prestasi Siswa', 'route': '/master-data'},
      ]);
    } else if (role == 'WAKA_SARPRAS') {
      items.addAll([
        {'icon': Icons.apartment_outlined, 'title': 'Komando Sarpras MLS', 'badge': 'MLS', 'route': '/dashboard'},
        {'icon': Icons.computer_outlined, 'title': 'Lab Komputer TKJ', 'badge': 'PC', 'route': '/lab-komputer'},
        {'icon': Icons.biotech_outlined, 'title': 'Lab IPAS Terpadu', 'badge': 'IPAS', 'route': '/lab-ipas'},
        {'icon': Icons.build_circle_outlined, 'title': 'Bengkel TEFA TSM', 'badge': 'TEFA', 'route': '/bengkel'},
        {'icon': Icons.support_agent_outlined, 'title': 'Helpdesk Sarpras IT', 'route': '/helpdesk'},
      ]);
    } else if (role == 'WAKA_HUMAS' || role == 'HUBIN') {
      items.addAll([
        {'icon': Icons.handshake_outlined, 'title': 'Komando Humas MLS', 'badge': 'MLS', 'route': '/dashboard'},
        {'icon': Icons.business_outlined, 'title': 'Prakerin / PKL Industri', 'badge': 'DUDI', 'route': '/prakerin'},
        {'icon': Icons.school_outlined, 'title': 'BKK & Alumni Tracer', 'badge': 'BKK', 'route': '/alumni'},
        {'icon': Icons.storefront_outlined, 'title': 'Marketplace Siswa SAS', 'route': '/marketplace'},
        {'icon': Icons.directions_bus_outlined, 'title': 'Armada Transportasi', 'route': '/transportasi'},
      ]);
    } else if (role == 'BENDAHARA') {
      items.addAll([
        {'icon': Icons.account_balance_wallet_outlined, 'title': 'Buku Kas BOS & Komite', 'badge': 'BKU', 'route': '/keuangan'},
        {'icon': Icons.agriculture_outlined, 'title': 'Tagihan Musim Panen', 'route': '/keuangan'},
        {'icon': Icons.wallet_outlined, 'title': 'E-Wallet SAS Pay', 'route': '/ewallet'},
        {'icon': Icons.print_outlined, 'title': 'Hardware Struk Kasir', 'route': '/hardware-hub'},
        {'icon': Icons.mark_chat_read_outlined, 'title': 'WhatsApp Kwitansi', 'badge': 'WA', 'route': '/whatsapp-gateway'},
      ]);
    } else if (role == 'KTU' || role == 'STAF_TU') {
      items.addAll([
        {'icon': Icons.mark_email_read_outlined, 'title': 'Agenda Verbal Surat', 'badge': 'TU', 'route': '/ktu'},
        {'icon': Icons.print_outlined, 'title': '50 Template Surat', 'badge': 'Dinas', 'route': '/cetak-surat'},
        {'icon': Icons.groups_outlined, 'title': 'Master GTK & Staf', 'route': '/master-data'},
        {'icon': Icons.mark_chat_read_outlined, 'title': 'WhatsApp Pengantar', 'badge': 'WA', 'route': '/whatsapp-gateway'},
      ]);
    } else if (role == 'WALI_KELAS') {
      items.addAll([
        {'icon': Icons.supervised_user_circle_outlined, 'title': 'Komando Rombel', 'badge': 'Kelas', 'route': '/wali-kelas'},
        {'icon': Icons.grade_outlined, 'title': 'e-Rapor Merdeka', 'badge': 'Leger', 'route': '/rapor'},
        {'icon': Icons.checklist_rtl_rounded, 'title': 'Absen Mapel Kelas', 'route': '/absen-mapel'},
        {'icon': Icons.psychology_outlined, 'title': 'Rujukan Siswa ke BK', 'route': '/bk'},
      ]);
    } else if (role == 'GURU_BK' || role == 'KOORDINATOR_BK') {
      items.addAll([
        {'icon': Icons.psychology_outlined, 'title': 'Kesiswaan & BK Hub', 'badge': 'BK', 'route': '/bk'},
        {'icon': Icons.warning_amber_rounded, 'title': 'Poin Pelanggaran', 'route': '/bk'},
        {'icon': Icons.print_outlined, 'title': 'Surat Panggilan Ortu', 'route': '/cetak-surat'},
        {'icon': Icons.chat_outlined, 'title': 'Chat Konseling Siswa', 'route': '/chat'},
        {'icon': Icons.mark_chat_read_outlined, 'title': 'WhatsApp Panggilan', 'badge': 'WA', 'route': '/whatsapp-gateway'},
      ]);
    } else if (role.contains('BENGKEL') || role.contains('TSM')) {
      items.addAll([
        {'icon': Icons.build_circle_outlined, 'title': 'Bengkel TEFA Servis', 'badge': 'TEFA', 'route': '/bengkel'},
        {'icon': Icons.inventory_2_outlined, 'title': 'Stok Sparepart & Oli', 'route': '/bengkel'},
        {'icon': Icons.apartment_outlined, 'title': 'Siswa PKL Industri', 'route': '/prakerin'},
        {'icon': Icons.storefront_outlined, 'title': 'Marketplace Siswa', 'route': '/marketplace'},
      ]);
    } else if (role == 'KEPALA_LAB_KOMPUTER') {
      items.addAll([
        {'icon': Icons.computer_outlined, 'title': 'Lab Komputer TKJ', 'badge': 'PC', 'route': '/lab-komputer'},
        {'icon': Icons.assignment_outlined, 'title': 'Server CBT & Ujian', 'badge': 'CBT', 'route': '/cbt-exam'},
        {'icon': Icons.dns_outlined, 'title': 'Server & DB Online', 'route': '/server-config'},
        {'icon': Icons.support_agent_outlined, 'title': 'Helpdesk Sarpras IT', 'route': '/helpdesk'},
      ]);
    } else if (role == 'KEPALA_LAB_IPAS') {
      items.addAll([
        {'icon': Icons.biotech_outlined, 'title': 'Lab IPAS Terpadu', 'badge': 'Sains', 'route': '/lab-ipas'},
        {'icon': Icons.health_and_safety_outlined, 'title': 'K3 & Bahan Kimia', 'badge': 'K3', 'route': '/lab-ipas'},
        {'icon': Icons.eco_outlined, 'title': 'Projek Lingkungan', 'route': '/lab-ipas'},
        {'icon': Icons.support_agent_outlined, 'title': 'Helpdesk Sarpras Lab', 'route': '/helpdesk'},
      ]);
    } else if (role.contains('LAB') || role == 'TEKNISI_LABORAN') {
      items.addAll([
        {'icon': Icons.computer_outlined, 'title': 'Lab Komputer (TKJ)', 'badge': 'TKJ', 'route': '/lab-komputer'},
        {'icon': Icons.biotech_outlined, 'title': 'Lab IPAS (Sains)', 'badge': 'IPAS', 'route': '/lab-ipas'},
        {'icon': Icons.support_agent_outlined, 'title': 'Helpdesk Sarpras Lab', 'route': '/helpdesk'},
      ]);
    } else if (role.contains('PERPUS')) {
      items.addAll([
        {'icon': Icons.local_library_outlined, 'title': 'Sirkulasi Buku RFID', 'badge': 'RFID', 'route': '/perpus'},
        {'icon': Icons.cloud_sync_outlined, 'title': 'Sinkron Dapodik Buku', 'route': '/dapodik-sync'},
        {'icon': Icons.contactless_outlined, 'title': 'Scan Kartu Pelajar', 'route': '/rfid-scan'},
      ]);
    } else if (user.isSatpam) {
      items.addAll([
        {'icon': Icons.contactless_outlined, 'title': 'Tap Gerbang RFID', 'badge': 'Pintu', 'route': '/rfid-scan'},
        {'icon': Icons.shield_outlined, 'title': 'Buku Tamu & Visitor', 'route': '/satpam'},
        {'icon': Icons.print_outlined, 'title': 'Hardware Hub Scanner', 'route': '/hardware-hub'},
      ]);
    } else if (user.isSiswa) {
      items.addAll([
        {'icon': Icons.contactless_outlined, 'title': 'Kartu Pelajar RFID', 'badge': 'ID', 'route': '/ewallet'},
        {'icon': Icons.location_on_outlined, 'title': 'Absensi GPS Siswa', 'badge': 'GPS', 'route': '/absen-gps'},
        {'icon': Icons.menu_book_outlined, 'title': 'Materi LMS Belajar', 'route': '/lms'},
        {'icon': Icons.assignment_turned_in, 'title': 'Tugas & Ujian Siswa', 'badge': 'Tugas', 'route': '/cbt-exam'},
        {'icon': Icons.grade_outlined, 'title': 'e-Rapor Nilai Siswa', 'route': '/rapor'},
        {'icon': Icons.receipt_long_outlined, 'title': 'Tagihan Musim Panen', 'route': '/keuangan'},
      ]);
    } else if (user.isGuru) {
      items.addAll([
        {'icon': Icons.location_on_outlined, 'title': 'Presensi Masuk Guru', 'badge': 'GPS', 'route': '/absen-gps'},
        {'icon': Icons.co_present_outlined, 'title': 'Absen Mapel Siswa', 'route': '/absen-mapel'},
        {'icon': Icons.menu_book_outlined, 'title': 'Materi & Tugas LMS', 'route': '/lms'},
        {'icon': Icons.assignment, 'title': 'Tugas & Penilaian Siswa', 'route': '/cbt-exam'},
        {'icon': Icons.chat_outlined, 'title': 'Chat Siswa & Guru', 'route': '/chat'},
      ]);
    }

    if (items.isEmpty) return [];

    return [
      const Divider(height: 20),
      if (isExpanded)
        Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 8),
          child: Text(
            'MENU KHUSUS ${user.roleDisplayLabel.toUpperCase()}',
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: Color(0xFF64748B),
              letterSpacing: 0.6,
            ),
          ),
        ),
      ...items.map((item) => _buildSidebarActionItem(
        icon: item['icon'] as IconData,
        title: item['title'] as String,
        badgeText: item['badge'] as String?,
        isExpanded: isExpanded,
        onTap: () => context.push(item['route'] as String),
      )),
    ];
  }


  Widget _buildNotificationsView() {
    return Scaffold(
      appBar: Responsive.isMobile(context)
          ? AppBar(
              title: const Text('Pusat Notifikasi'),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildNotificationTile(
            title: 'Absensi Masuk Berhasil',
            subtitle: 'Waktu: 06:48 WIB • Posisi: 22m dalam radius sekolah',
            time: '15 menit lalu',
            icon: Icons.check_circle_outline,
            color: AppColors.success,
          ),
          _buildNotificationTile(
            title: 'Tugas Baru: Pemrograman Web',
            subtitle: 'Guru Bpk Budi Santoso menambahkan tugas bab 4',
            time: '1 jam lalu',
            icon: Icons.assignment_outlined,
            color: AppColors.primary,
          ),
          _buildNotificationTile(
            title: 'Pengumuman Penting Upacara',
            subtitle: 'Senin mengenakan seragam kejuruan lengkap',
            time: 'Kemarin',
            icon: Icons.campaign_outlined,
            color: AppColors.accent,
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationTile({
    required String title,
    required String subtitle,
    required String time,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 4),
                Text(
                  time,
                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
