import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/doctor_model.dart';
import '../providers/auth_provider.dart';
import '../providers/clinic_data_provider.dart';
import '../routing/app_router.dart';
import '../theme/sehatku_theme.dart';
import '../widgets/sehatku_brand_mark.dart';
import 'booking_detail_screen.dart';
import 'doctor_schedule_screen.dart';
import 'home_screen.dart';
import 'medical_record_screen.dart';
import 'profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final int initialIndex;

  const MainNavigationScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late int _currentIndex;

  static const List<String> _pageTitles = [
    'SehatKu Klinik',
    'Jadwal Dokter & Booking',
    'Rekam Medis Pasien',
    'Profil & Preferensi',
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _openDoctorBooking(Doctor doctor) {
    Navigator.pushNamed(
      context,
      BookingDetailScreen.routeName,
      arguments: doctor,
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final auth = context.read<AuthProvider?>();
    if (auth == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari SehatKu?'),
        content: const Text(
          'Sesi login Anda akan diakhiri dan Anda akan diarahkan kembali ke halaman Masuk.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: SehatKuColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await auth.logout();
      if (!context.mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRouter.login,
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClinicDataProvider>();
    final auth = context.watch<AuthProvider?>();
    final width = MediaQuery.sizeOf(context).width;
    final useRail = SehatKuResponsive.usesNavigationRail(context);
    final extendRail = width >= 1240.0;
    final border = SehatKuColors.borderColor(context);

    final pages = [
      HomeScreen(
        onNavigateToSchedule: () => setState(() => _currentIndex = 1),
        onNavigateToRecords: () => setState(() => _currentIndex = 2),
        onOpenBooking: _openDoctorBooking,
      ),
      DoctorScheduleScreen(
        onOpenBooking: _openDoctorBooking,
      ),
      const MedicalRecordScreen(),
      ProfileScreen(
        onOpenBooking: _openDoctorBooking,
      ),
    ];

    final mainBody = IndexedStack(
      index: _currentIndex,
      children: pages,
    );

    if (useRail) {
      return Scaffold(
        body: Row(
          children: [
            _buildDesktopRail(
              context: context,
              provider: provider,
              auth: auth,
              extended: extendRail,
            ),
            VerticalDivider(width: 1, thickness: 1, color: border),
            Expanded(
              child: Column(
                children: [
                  Container(
                    height: 64,
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    decoration: BoxDecoration(
                      color: SehatKuColors.surfaceCard(context),
                      border: Border(
                        bottom: BorderSide(color: border, width: 1),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _pageTitles[_currentIndex],
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        if (auth?.currentUser != null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: auth!.isOfflineSession
                                  ? SehatKuColors.statusAmberBg(context)
                                  : SehatKuColors.statusSuccessBg(context),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  auth.isOfflineSession
                                      ? Icons.offline_bolt_outlined
                                      : Icons.verified_user_outlined,
                                  size: 14,
                                  color: auth.isOfflineSession
                                      ? SehatKuColors.statusAmberText(context)
                                      : SehatKuColors.statusSuccessText(context),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  auth.isOfflineSession
                                      ? 'Mode Demo Lokal'
                                      : 'Sesi MySQL Aktif',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: auth.isOfflineSession
                                        ? SehatKuColors.statusAmberText(context)
                                        : SehatKuColors.statusSuccessText(
                                            context,
                                          ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                        IconButton(
                          tooltip: provider.isDarkMode
                              ? 'Mode Terang'
                              : 'Mode Gelap',
                          onPressed: () =>
                              provider.toggleDarkMode(!provider.isDarkMode),
                          icon: Icon(
                            provider.isDarkMode
                                ? Icons.light_mode_outlined
                                : Icons.dark_mode_outlined,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(child: mainBody),
                ],
              ),
            ),
          ],
        ),
      );
    }

    Widget activePillIcon(IconData icon) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: SehatKuColors.softAccentBg(context),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, size: 22),
    );

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_currentIndex == 0) ...[
              const SehatKuBrandMark(size: 28),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: Text(
                _pageTitles[_currentIndex],
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: provider.isDarkMode ? 'Mode Terang' : 'Mode Gelap',
            onPressed: () => provider.toggleDarkMode(!provider.isDarkMode),
            icon: Icon(
              provider.isDarkMode
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      drawer: _buildMobileDrawer(context, provider, auth),
      body: mainBody,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: border, width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (idx) => setState(() => _currentIndex = idx),
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined),
              activeIcon: activePillIcon(Icons.home_rounded),
              label: 'Beranda',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.calendar_month_outlined),
              activeIcon: activePillIcon(Icons.calendar_month_rounded),
              label: 'Jadwal',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.assignment_outlined),
              activeIcon: activePillIcon(Icons.assignment_rounded),
              label: 'Rekam Medis',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person_outline),
              activeIcon: activePillIcon(Icons.person_rounded),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopRail({
    required BuildContext context,
    required ClinicDataProvider provider,
    required AuthProvider? auth,
    required bool extended,
  }) {
    final textPrimary = SehatKuColors.textPrimary(context);
    final textSecondary = SehatKuColors.textSecondary(context);

    return NavigationRail(
      extended: extended,
      minWidth: 78,
      minExtendedWidth: 236,
      selectedIndex: _currentIndex,
      onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
      leading: Padding(
        padding: EdgeInsets.fromLTRB(
          extended ? 16 : 8,
          20,
          extended ? 16 : 8,
          18,
        ),
        child: extended
            ? SizedBox(
                width: 204,
                child: Row(
                  children: [
                    const SehatKuBrandMark(size: 40),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'SehatKu',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                              color: textPrimary,
                            ),
                          ),
                          Text(
                            'Portal Klinik',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            : const SehatKuBrandMark(size: 40),
      ),
      destinations: const [
        NavigationRailDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: Text('Beranda'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.calendar_month_outlined),
          selectedIcon: Icon(Icons.calendar_month_rounded),
          label: Text('Jadwal & Booking'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.assignment_outlined),
          selectedIcon: Icon(Icons.assignment_rounded),
          label: Text('Rekam Medis'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person_rounded),
          label: Text('Profil'),
        ),
      ],
      trailing: Expanded(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              extended ? 12 : 4,
              8,
              extended ? 12 : 4,
              18,
            ),
            child: SizedBox(
              width: extended ? 212 : 70,
              child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: extended
                  ? CrossAxisAlignment.stretch
                  : CrossAxisAlignment.center,
              children: [
                const Divider(height: 16),
                if (extended) ...[
                  TextButton.icon(
                    key: const Key('rail_async_lab_button'),
                    style: TextButton.styleFrom(
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRouter.asyncLab),
                    icon: const Icon(Icons.bolt_outlined, size: 19),
                    label: const Text('Lab Asinkron'),
                  ),
                  if (auth != null && auth.isAuthenticated)
                    TextButton.icon(
                      key: const Key('rail_logout_button'),
                      style: TextButton.styleFrom(
                        alignment: Alignment.centerLeft,
                        foregroundColor: SehatKuColors.danger,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                      onPressed: () => _confirmLogout(context),
                      icon: const Icon(Icons.logout_rounded, size: 19),
                      label: const Text('Keluar Akun'),
                    ),
                ] else ...[
                  IconButton(
                    tooltip: 'Lab Asinkron',
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRouter.asyncLab),
                    icon: const Icon(Icons.bolt_outlined),
                  ),
                  if (auth != null && auth.isAuthenticated)
                    IconButton(
                      tooltip: 'Keluar Akun',
                      onPressed: () => _confirmLogout(context),
                      icon: const Icon(
                        Icons.logout_rounded,
                        color: SehatKuColors.danger,
                      ),
                    ),
                ],
              ],
            ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileDrawer(
    BuildContext context,
    ClinicDataProvider provider,
    AuthProvider? auth,
  ) {
    final rmNumber = provider.patientProfile['rmNumber'] ?? 'RM-2026-0101';
    final patientName = provider.patientProfile['name'] ?? 'Pasien SehatKu';
    final secondaryColor = SehatKuColors.textSecondary(context);

    return Drawer(
      backgroundColor: SehatKuColors.surfaceCard(context),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
              color: SehatKuColors.primaryDark,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      SehatKuBrandMark(
                        size: 40,
                        backgroundColor: Color(0xFF0B6E66),
                        showBorder: true,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'SehatKu Klinik',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.25,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    patientName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          rmNumber,
                          style: SehatKuTextStyles.tabular(
                            const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      if (auth?.currentUser != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            auth!.isOfflineSession
                                ? 'Mode Lokal'
                                : 'MySQL Aktif',
                            style: const TextStyle(
                              color: Color(0xFFCCFBF1),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(top: 8, bottom: 8),
                children: [
                  _drawerItem(
                    context: context,
                    icon: Icons.home_outlined,
                    activeIcon: Icons.home_rounded,
                    title: 'Beranda Klinik',
                    subtitle: 'Antrean aktif dan dokter tersedia',
                    selected: _currentIndex == 0,
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _currentIndex = 0);
                    },
                  ),
                  _drawerItem(
                    context: context,
                    icon: Icons.calendar_month_outlined,
                    activeIcon: Icons.calendar_month_rounded,
                    title: 'Jadwal & Booking Online',
                    subtitle: 'Direktori 12 dokter dan antrean saya',
                    selected: _currentIndex == 1,
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _currentIndex = 1);
                    },
                  ),
                  _drawerItem(
                    context: context,
                    icon: Icons.assignment_outlined,
                    activeIcon: Icons.assignment_rounded,
                    title: 'Rekam Medis Pasien',
                    subtitle: 'Riwayat pemeriksaan offline',
                    selected: _currentIndex == 2,
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _currentIndex = 2);
                    },
                  ),
                  _drawerItem(
                    context: context,
                    icon: Icons.person_outline,
                    activeIcon: Icons.person_rounded,
                    title: 'Profil & Preferensi',
                    subtitle: 'Identitas medis dan favorit',
                    selected: _currentIndex == 3,
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _currentIndex = 3);
                    },
                  ),
                  const Divider(height: 16),
                  ListTile(
                    key: const Key('drawer_async_lab_tile'),
                    leading: Icon(
                      Icons.bolt_outlined,
                      color: SehatKuColors.accentText(context),
                    ),
                    title: const Text(
                      'Lab Asinkron & Event Loop',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    subtitle: const Text('Demo sync vs async dan error state'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, AppRouter.asyncLab);
                    },
                  ),
                ],
              ),
            ),
            if (auth != null && auth.isAuthenticated) ...[
              const Divider(height: 1),
              ListTile(
                key: const Key('drawer_logout_tile'),
                leading: const Icon(
                  Icons.logout_rounded,
                  color: SehatKuColors.danger,
                ),
                title: const Text(
                  'Keluar Akun',
                  style: TextStyle(
                    color: SehatKuColors.danger,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _confirmLogout(context);
                },
              ),
            ],
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Kelompok 4 - SehatKu v2.0\nProdi Sistem Informasi FMIPA UNTAN',
                style: TextStyle(fontSize: 11.5, color: secondaryColor),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem({
    required BuildContext context,
    required IconData icon,
    required IconData activeIcon,
    required String title,
    required String subtitle,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final accent = SehatKuColors.accentText(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: ListTile(
        selected: selected,
        selectedTileColor: SehatKuColors.softAccentBg(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Icon(
          selected ? activeIcon : icon,
          color: selected ? accent : SehatKuColors.textSecondary(context),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            fontSize: 14,
            color: selected ? accent : SehatKuColors.textPrimary(context),
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12),
        ),
        onTap: onTap,
      ),
    );
  }
}
