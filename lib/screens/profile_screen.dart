import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../models/doctor_model.dart';
import '../providers/auth_provider.dart';
import '../providers/clinic_data_provider.dart';
import '../routing/app_router.dart';
import '../services/notification_service.dart';
import '../theme/sehatku_theme.dart';
import '../widgets/doctor_avatar.dart';
import '../widgets/sehatku_brand_mark.dart';

class ProfileScreen extends StatelessWidget {
  final void Function(Doctor doctor) onOpenBooking;

  const ProfileScreen({
    super.key,
    required this.onOpenBooking,
  });

  Future<void> _showEditProfileDialog(BuildContext context) async {
    final provider = context.read<ClinicDataProvider>();
    final current = provider.patientProfile;

    final nameCtrl = TextEditingController(text: current['name']);
    final nikCtrl = TextEditingController(text: current['nik']);
    final bloodCtrl = TextEditingController(text: current['bloodType']);
    final allergyCtrl = TextEditingController(text: current['allergies']);
    final bpjsCtrl = TextEditingController(text: current['bpjsNumber']);
    final phoneCtrl = TextEditingController(text: current['phone']);

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Profil Pasien'),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Nama Lengkap'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: nikCtrl,
                  decoration: const InputDecoration(labelText: 'NIK Pasien'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: bloodCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Golongan Darah',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: phoneCtrl,
                        decoration: const InputDecoration(
                          labelText: 'No. Telepon',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: bpjsCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nomor Kartu BPJS',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: allergyCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Riwayat Alergi Obat / Makanan',
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final updated = {
                ...current,
                'name': nameCtrl.text.trim(),
                'nik': nikCtrl.text.trim(),
                'bloodType': bloodCtrl.text.trim(),
                'allergies': allergyCtrl.text.trim(),
                'bpjsNumber': bpjsCtrl.text.trim(),
                'phone': phoneCtrl.text.trim(),
              };
              await provider.updatePatientProfile(updated);
              if (context.mounted) {
                context.read<AuthProvider?>()?.syncLocalProfileChanges(updated);
              }
              if (ctx.mounted) Navigator.of(ctx).pop();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Profil pasien berhasil diperbarui.'),
                  ),
                );
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClinicDataProvider>();
    final auth = context.watch<AuthProvider?>();
    final profile = provider.patientProfile;
    final favDoctors = provider.favoriteDoctors;
    final poliCounts = provider.visitCountByPoli;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPad = SehatKuResponsive.horizontalPadding(screenWidth);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final primaryText = SehatKuColors.textPrimary(context);
    final secondaryText = SehatKuColors.textSecondary(context);
    final accentText = SehatKuColors.accentText(context);

    final totalVisits = poliCounts.values.fold<int>(0, (a, b) => a + b);
    final sortedPoli = poliCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topPoli = sortedPoli.isNotEmpty ? sortedPoli.first : null;
    final allergies = profile['allergies'] ?? 'Tidak ada alergi obat';
    final hasAllergy = !allergies.toLowerCase().contains('tidak ada');

    return ListView(
      padding: EdgeInsets.fromLTRB(horizontalPad, 16, horizontalPad, 32),
      children: [
        // 1. Kartu Pasien Digital SehatKu
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                color: SehatKuColors.primaryDark,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    const SehatKuBrandMark(size: 24),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Kartu Pasien Digital SehatKu',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                          Text(
                            'No. RM: ${profile['rmNumber'] ?? '-'}',
                            style: SehatKuTextStyles.tabular(
                              const TextStyle(
                                color: Color(0xFFCCFBF1),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Gol. ${profile['bloodType'] ?? '-'}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: SehatKuColors.softAccentBg(context),
                          child: Text(
                            (profile['name'] ?? 'P')
                                .substring(0, 1)
                                .toUpperCase(),
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: accentText,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                profile['name'] ?? 'Pasien SehatKu',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: primaryText,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'NIK: ${profile['nik'] ?? '-'}',
                                style: SehatKuTextStyles.tabular(
                                  TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: secondaryText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 40),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                          onPressed: () => _showEditProfileDialog(context),
                          icon: const Icon(Icons.edit_outlined, size: 16),
                          label: const Text('Edit'),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Wrap(
                      spacing: 16,
                      runSpacing: 10,
                      children: [
                        _profileMeta(
                          context,
                          Icons.health_and_safety_outlined,
                          'BPJS: ${profile['bpjsNumber'] ?? '-'}',
                          tabular: true,
                        ),
                        _profileMeta(
                          context,
                          Icons.phone_outlined,
                          'Telp: ${profile['phone'] ?? '-'}',
                          tabular: true,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: hasAllergy
                                ? SehatKuColors.statusAmberBg(context)
                                : SehatKuColors.statusSuccessBg(context),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                hasAllergy
                                    ? Icons.warning_amber_rounded
                                    : Icons.verified_outlined,
                                size: 14,
                                color: hasAllergy
                                    ? SehatKuColors.statusAmberText(context)
                                    : SehatKuColors.statusSuccessText(context),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  'Alergi: $allergies',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: hasAllergy
                                        ? SehatKuColors.statusAmberText(context)
                                        : SehatKuColors.statusSuccessText(
                                            context,
                                          ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // 2. Dokter Favorit Saya
        Text(
          'Dokter Favorit Saya',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (favDoctors.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Icon(
                    Icons.favorite_border,
                    color: secondaryText,
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Belum ada dokter favorit. Ketuk ikon hati pada daftar dokter untuk menyimpannya di sini.',
                      style: TextStyle(color: secondaryText, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ...favDoctors.map(
            (doc) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  leading: DoctorAvatar(
                    doctor: doc,
                    size: 46,
                    showSpecialtyBadge: false,
                  ),
                  title: Text(
                    doc.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${doc.poli} • ${doc.scheduleDays}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Wrap(
                    spacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      TextButton(
                        onPressed: () => onOpenBooking(doc),
                        child: const Text('Booking'),
                      ),
                      IconButton(
                        tooltip: 'Hapus dari favorit',
                        onPressed: () => provider.toggleFavoriteDoctor(doc.id),
                        icon: const Icon(
                          Icons.favorite,
                          color: Color(0xFFE11D48),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 16),

        // 3. Pengaturan Aplikasi
        Text(
          'Pengaturan Aplikasi',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                key: const Key('switch_dark_mode'),
                secondary: const Icon(Icons.dark_mode_outlined),
                title: const Text('Mode Gelap'),
                subtitle: const Text(
                  'Sesuaikan tampilan agar nyaman di ruangan redup',
                ),
                value: provider.isDarkMode,
                onChanged: provider.toggleDarkMode,
              ),
              const Divider(height: 1),
              SwitchListTile(
                key: const Key('switch_reminder'),
                secondary: const Icon(Icons.notifications_active_outlined),
                title: const Text('Pengingat Jadwal Kontrol H-1'),
                subtitle: const Text(
                  'Aktifkan pengingat otomatis sebelum tanggal kontrol ulang',
                ),
                value: provider.reminderEnabled,
                onChanged: (val) async {
                  if (val) {
                    final perm = await NotificationService.instance
                        .requestPermission();
                    if (!context.mounted) return;
                    if (!perm.granted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(perm.message),
                          action: perm.permanentlyDenied
                              ? const SnackBarAction(
                                  label: 'Pengaturan',
                                  onPressed: openAppSettings,
                                )
                              : null,
                        ),
                      );
                      return;
                    }
                  } else {
                    await NotificationService.instance.cancelAll();
                  }
                  await provider.toggleReminder(val);
                },
              ),
              const Divider(height: 1),
              ListTile(
                key: const Key('test_notification_tile'),
                leading: const Icon(Icons.notification_add_outlined),
                title: const Text('Uji Notifikasi Pengingat Kontrol'),
                subtitle: const Text(
                  'Kirim pengingat lokal jadwal kontrol terdekat sekarang',
                ),
                trailing: TextButton(
                  onPressed: () async {
                    final nextControl = provider.medicalRecords.isNotEmpty
                        ? provider.medicalRecords.first.nextControlDate
                        : 'sesuai jadwal klinik';
                    final res = await NotificationService.instance
                        .scheduleControlReminder(
                          id: 901,
                          title: 'Pengingat Kontrol SehatKu',
                          body:
                              'Halo ${profile['name'] ?? 'Pasien'}, jadwal kontrol ulang terdekat Anda: $nextControl.',
                          scheduledAt: DateTime.now().add(
                            const Duration(seconds: 5),
                          ),
                        );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(res.message),
                        action: res.permanentlyDenied
                            ? const SnackBarAction(
                                label: 'Pengaturan',
                                onPressed: openAppSettings,
                              )
                            : null,
                      ),
                    );
                  },
                  child: const Text('Kirim'),
                ),
              ),
              const Divider(height: 1),
              SwitchListTile(
                key: const Key('switch_compact_cards'),
                secondary: const Icon(Icons.view_compact_alt_outlined),
                title: const Text('Tampilan Kartu Dokter Ringkas'),
                subtitle: const Text(
                  'Tampilkan lebih banyak jadwal dokter dalam satu layar',
                ),
                value: provider.compactCards,
                onChanged: provider.toggleCompactCards,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // 4. Rekap Kunjungan per Poli
        Text(
          'Rekap Kunjungan per Poli',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: sortedPoli.isEmpty
                ? Text(
                    'Belum ada data kunjungan poli tercatat.',
                    style: TextStyle(color: secondaryText),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: SehatKuColors.softAccentBg(context),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Total: $totalVisits kunjungan',
                              style: SehatKuTextStyles.tabular(
                                TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: accentText,
                                ),
                              ),
                            ),
                          ),
                          if (topPoli != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: SehatKuColors.surfaceSubtle(context),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: SehatKuColors.borderColor(context),
                                ),
                              ),
                              child: Text(
                                'Terbanyak: ${topPoli.key}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: primaryText,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ...sortedPoli.map((entry) {
                        final ratio = totalVisits > 0
                            ? entry.value / totalVisits
                            : 0.0;
                        final pct = (ratio * 100).round();
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      entry.key,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                        color: primaryText,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${entry.value} ($pct%)',
                                    style: SehatKuTextStyles.tabular(
                                      TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: accentText,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: TweenAnimationBuilder<double>(
                                  tween: Tween<double>(begin: 0, end: ratio),
                                  duration: disableAnimations
                                      ? Duration.zero
                                      : const Duration(milliseconds: 350),
                                  curve: Curves.easeOutCubic,
                                  builder: (context, value, _) =>
                                      LinearProgressIndicator(
                                        value: value,
                                        minHeight: 8,
                                        backgroundColor:
                                            SehatKuColors.surfaceSubtle(
                                              context,
                                            ),
                                        color: SehatKuColors.isDark(context)
                                            ? SehatKuColors.primaryDarkAccent
                                            : SehatKuColors.primary,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 16),

        // 5. Status Penyimpanan & Sistem (collapsible)
        Card(
          clipBehavior: Clip.antiAlias,
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 4,
            ),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            leading: Icon(Icons.storage_outlined, color: accentText),
            title: const Text(
              'Status Penyimpanan & Sistem',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
            ),
            subtitle: Text(
              'Ringkasan data lokal & koneksi server akun',
              style: TextStyle(fontSize: 12, color: secondaryText),
            ),
            children: [
              _systemRow(
                context,
                'SQLite (Rekam Medis)',
                '${provider.medicalRecords.length} catatan',
              ),
              _systemRow(
                context,
                'SQLite (Antrean)',
                '${provider.bookings.length} jadwal',
              ),
              _systemRow(
                context,
                'Hive (Favorit & Profil)',
                '${favDoctors.length} dokter favorit',
              ),
              _systemRow(
                context,
                'SharedPreferences',
                'Tema: ${provider.isDarkMode ? "Gelap" : "Terang"}, Pengingat: ${provider.reminderEnabled ? "Aktif" : "Mati"}',
              ),
              _systemRow(
                context,
                'Koneksi MySQL / Auth',
                auth == null || !auth.isAuthenticated
                    ? 'Belum masuk'
                    : (auth.isOfflineSession
                          ? 'Mode Demo Lokal'
                          : 'Terhubung (${auth.serverBaseUrl})'),
                bottomPadding: 0,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        if (auth != null && auth.isAuthenticated) ...[
          Text(
            'Sesi Akun & Keamanan',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: Icon(
                auth.isOfflineSession
                    ? Icons.offline_bolt_outlined
                    : Icons.verified_user_outlined,
                color: auth.isOfflineSession
                    ? SehatKuColors.statusAmberText(context)
                    : SehatKuColors.statusSuccessText(context),
              ),
              title: Text(
                auth.currentUser?.email ?? '-',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                auth.isOfflineSession
                    ? 'Aktif pada mode demo lokal (tanpa koneksi MySQL)'
                    : 'Terverifikasi melalui server PHP + MySQL (${auth.serverBaseUrl})',
              ),
              trailing: TextButton.icon(
                key: const Key('profile_logout_button'),
                onPressed: () async {
                  await auth.logout();
                  if (!context.mounted) return;
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRouter.login,
                    (_) => false,
                  );
                },
                icon: Icon(
                  Icons.logout_rounded,
                  size: 18,
                  color: SehatKuColors.statusDangerText(context),
                ),
                label: Text(
                  'Keluar',
                  style: TextStyle(
                    color: SehatKuColors.statusDangerText(context),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _profileMeta(
    BuildContext context,
    IconData icon,
    String text, {
    bool tabular = false,
  }) {
    final style = TextStyle(
      fontSize: 12.5,
      fontWeight: FontWeight.w500,
      color: SehatKuColors.textPrimary(context),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: SehatKuColors.accentText(context)),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: tabular ? SehatKuTextStyles.tabular(style) : style,
          ),
        ),
      ],
    );
  }

  Widget _systemRow(
    BuildContext context,
    String label,
    String value, {
    double bottomPadding = 8,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                color: SehatKuColors.textSecondary(context),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: SehatKuTextStyles.tabular(
                TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: SehatKuColors.textPrimary(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
