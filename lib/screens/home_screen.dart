import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/dummy_clinic_data.dart';
import '../models/booking_model.dart';
import '../models/doctor_model.dart';
import '../models/health_article_model.dart';
import '../providers/clinic_data_provider.dart';
import '../routing/app_router.dart';
import '../theme/sehatku_theme.dart';
import '../widgets/doctor_card.dart';
import '../widgets/shimmer_skeleton.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onNavigateToSchedule;
  final VoidCallback onNavigateToRecords;
  final void Function(Doctor doctor) onOpenBooking;

  const HomeScreen({
    super.key,
    required this.onNavigateToSchedule,
    required this.onNavigateToRecords,
    required this.onOpenBooking,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showArticleDetailSheet(BuildContext context, HealthArticle article) {
    final isDark = SehatKuColors.isDark(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 4, 22, 28),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: article.tags
                    .map(
                      (tag) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF0C4A6E)
                              : SehatKuColors.secondarySoft,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          tag,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? const Color(0xFF7DD3FC)
                                : SehatKuColors.secondary,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 12),
              Text(
                article.title,
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(
                    Icons.visibility_outlined,
                    size: 15,
                    color: SehatKuColors.textSecondary(ctx),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${article.views} pembaca • Referensi Edukasi SehatKu',
                    style: SehatKuTextStyles.tabular(
                      TextStyle(
                        fontSize: 12.5,
                        color: SehatKuColors.textSecondary(ctx),
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              Text(
                article.summary,
                style: Theme.of(ctx).textTheme.bodyLarge?.copyWith(height: 1.6),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: SehatKuColors.softAccentBg(ctx),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 18,
                      color: SehatKuColors.accentText(ctx),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Bila keluhan berlangsung lebih dari 3 hari atau disertai demam tinggi, segera jadwalkan konsultasi dokter melalui menu Jadwal.',
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.45,
                          color: SehatKuColors.accentText(ctx),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('Tutup'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        widget.onNavigateToSchedule();
                      },
                      icon: const Icon(Icons.calendar_month_outlined, size: 18),
                      label: const Text('Buat Janji'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClinicDataProvider>();
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPad = SehatKuResponsive.horizontalPadding(screenWidth);
    final isWide = screenWidth >= SehatKuResponsive.tabletBreakpoint;
    final featuredDoctors =
        provider.filteredDoctors.take(isWide ? 6 : 4).toList();
    final latestRecord = provider.medicalRecords.isNotEmpty
        ? provider.medicalRecords.first
        : null;

    return RefreshIndicator(
      onRefresh: () => provider.fetchApiData(),
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              horizontalPad,
              18,
              horizontalPad,
              28,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1180),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeroBanner(context, provider, isWide),
                        const SizedBox(height: 16),

                        _buildQuickMetricsRow(context, provider, isWide),
                        if (latestRecord != null) ...[
                          const SizedBox(height: 14),
                          _buildLatestVitalsStrip(context, latestRecord),
                        ],
                        const SizedBox(height: 20),

                        TextField(
                          key: const Key('home_search_textfield'),
                          controller: _searchController,
                          onChanged: provider.setSearchQuery,
                          decoration: InputDecoration(
                            hintText:
                                'Cari nama dokter, spesialis, atau ruangan poli...',
                            prefixIcon: Icon(
                              Icons.search,
                              color: SehatKuColors.accentText(context),
                            ),
                            suffixIcon: provider.searchQuery.isNotEmpty
                                ? IconButton(
                                    tooltip: 'Hapus pencarian',
                                    onPressed: () {
                                      _searchController.clear();
                                      provider.setSearchQuery('');
                                    },
                                    icon: const Icon(Icons.clear, size: 18),
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 12),

                        SizedBox(
                          height: 40,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: DummyClinicData.poliCategories.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final poli =
                                  DummyClinicData.poliCategories[index];
                              final selected = provider.selectedPoli == poli;
                              final isDark = SehatKuColors.isDark(context);
                              return ChoiceChip(
                                label: Text(poli),
                                selected: selected,
                                selectedColor: isDark
                                    ? SehatKuColors.primaryDarkAccent
                                    : SehatKuColors.primary,
                                labelStyle: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: selected
                                      ? (isDark
                                          ? SehatKuColors.darkBackground
                                          : Colors.white)
                                      : SehatKuColors.textPrimary(context),
                                ),
                                onSelected: (_) =>
                                    provider.setSelectedPoli(poli),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 22),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Dokter Praktik Tersedia',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        'Menampilkan ${featuredDoctors.length} dari ${provider.filteredDoctors.length} dokter (${provider.selectedPoli})',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                      if (provider.searchQuery.isNotEmpty ||
                                          provider.selectedPoli != 'Semua')
                                        ActionChip(
                                          key: const Key(
                                            'home_reset_filter_chip',
                                          ),
                                          label: const Text('Reset'),
                                          visualDensity: VisualDensity.compact,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 4,
                                          ),
                                          labelStyle: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: SehatKuColors.accentText(
                                              context,
                                            ),
                                          ),
                                          side: BorderSide(
                                            color: SehatKuColors.accentText(
                                              context,
                                            ).withValues(alpha: 0.3),
                                          ),
                                          onPressed: () {
                                            _searchController.clear();
                                            provider.setSearchQuery('');
                                            provider.setSelectedPoli('Semua');
                                          },
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            TextButton.icon(
                              onPressed: widget.onNavigateToSchedule,
                              icon: const Icon(Icons.arrow_forward, size: 16),
                              label: const Text('Lihat Semua'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        if (featuredDoctors.isEmpty)
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.search_off_rounded,
                                    size: 40,
                                    color: SehatKuColors.textSecondary(context),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Tidak ada dokter yang cocok dengan kata kunci atau poli tersebut.',
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 10),
                                  OutlinedButton(
                                    onPressed: () {
                                      _searchController.clear();
                                      provider.setSearchQuery('');
                                      provider.setSelectedPoli('Semua');
                                    },
                                    child: const Text('Reset Pencarian'),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else if (isWide)
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: featuredDoctors.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: SehatKuResponsive.gridColumns(
                                    screenWidth,
                                  ),
                                  crossAxisSpacing: 14,
                                  mainAxisSpacing: 14,
                                  mainAxisExtent:
                                      provider.compactCards ? 148 : 206,
                                ),
                            itemBuilder: (context, index) {
                              final doc = featuredDoctors[index];
                              return DoctorCard(
                                doctor: doc,
                                compact: provider.compactCards,
                                isFavorite: provider.isDoctorFavorite(doc.id),
                                onTapBooking: () => widget.onOpenBooking(doc),
                                onToggleFavorite: () =>
                                    provider.toggleFavoriteDoctor(doc.id),
                              );
                            },
                          )
                        else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: featuredDoctors.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final doc = featuredDoctors[index];
                              return DoctorCard(
                                doctor: doc,
                                compact: provider.compactCards,
                                isFavorite: provider.isDoctorFavorite(doc.id),
                                onTapBooking: () => widget.onOpenBooking(doc),
                                onToggleFavorite: () =>
                                    provider.toggleFavoriteDoctor(doc.id),
                              );
                            },
                          ),

                        const SizedBox(height: 26),

                        _buildHealthApiSection(context, provider, isWide),
                      ],
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroBanner(
    BuildContext context,
    ClinicDataProvider provider,
    bool isWide,
  ) {
    final activeBooking = provider.activeBooking;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/clinic_hero.png',
              fit: BoxFit.cover,
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF06403C).withValues(alpha: 0.94),
                  SehatKuColors.primary.withValues(alpha: 0.84),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            padding: EdgeInsets.all(isWide ? 26 : 18),
            child: isWide
                ? Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: _buildHeroGreetingText(provider),
                      ),
                      const SizedBox(width: 22),
                      Expanded(
                        flex: 2,
                        child: _buildActiveQueueCard(context, activeBooking),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeroGreetingText(provider),
                      const SizedBox(height: 16),
                      _buildActiveQueueCard(context, activeBooking),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroGreetingText(ClinicDataProvider provider) {
    final name = provider.patientProfile['name'] ?? 'Pasien SehatKu';
    final rmNo = provider.patientProfile['rmNumber'] ?? 'RM-2026-0104';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Selamat Datang, $name',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 21,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.35,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'No. Rekam Medis $rmNo • Daftar antrean poli dari rumah dan pantau riwayat kontrol medis Anda.',
          style: SehatKuTextStyles.tabular(
            const TextStyle(
              color: Color(0xFFE0F2F1),
              fontSize: 13,
              height: 1.45,
            ),
          ),
        ),
      ],
    );
  }

  static const Map<String, String> _shortMonthMap = {
    'Januari': 'Jan',
    'Februari': 'Feb',
    'Maret': 'Mar',
    'April': 'Apr',
    'Mei': 'Mei',
    'Juni': 'Jun',
    'Juli': 'Jul',
    'Agustus': 'Agu',
    'September': 'Sep',
    'Oktober': 'Okt',
    'November': 'Nov',
    'Desember': 'Des',
  };

  String _formatShortDate(String visitDate) {
    var result = visitDate;
    _shortMonthMap.forEach((full, short) {
      if (result.contains(full)) {
        result = result.replaceFirst(full, short);
      }
    });
    return result;
  }

  Widget _buildActiveQueueCard(
    BuildContext context,
    BookingAppointment? activeBooking,
  ) {
    final openQr = activeBooking == null
        ? null
        : () {
            Navigator.pushNamed(
              context,
              AppRouter.qrTicket,
              arguments: activeBooking,
            );
          };

    final compactRoom = activeBooking == null
        ? ''
        : activeBooking.room.replaceFirst('Ruang ', '');
    final shortDate = activeBooking == null
        ? ''
        : _formatShortDate(activeBooking.visitDate);
    final compactTime = activeBooking == null
        ? ''
        : activeBooking.sessionTime.replaceAll(' - ', '-');

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: activeBooking == null
            ? Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Icon(
                      Icons.event_available,
                      color: SehatKuColors.primary,
                      size: 26,
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Belum ada jadwal antrean aktif.',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: SehatKuColors.lightInkPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: widget.onNavigateToSchedule,
                      child: const Text('Daftar'),
                    ),
                  ],
                ),
              )
            : InkWell(
                onTap: openQr,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: SehatKuColors.primarySoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'ANTREAN',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: SehatKuColors.primaryDark,
                                letterSpacing: 0.4,
                              ),
                            ),
                            Text(
                              activeBooking.queueNumber,
                              style: SehatKuTextStyles.tabular(
                                const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: SehatKuColors.primaryDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    activeBooking.doctorName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: SehatKuColors.lightInkPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: SehatKuColors.successSoft,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      CircleAvatar(
                                        radius: 2.8,
                                        backgroundColor: SehatKuColors.success,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'Aktif',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          color: SehatKuColors.success,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${activeBooking.poli} ($compactRoom)',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: SehatKuColors.primaryDark,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '$shortDate • $compactTime',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: SehatKuTextStyles.tabular(
                                const TextStyle(
                                  fontSize: 11,
                                  color: SehatKuColors.lightInkSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      IconButton.filledTonal(
                        key: const Key('home_open_qr_button'),
                        tooltip: 'Buka Tiket QR Antrean',
                        style: IconButton.styleFrom(
                          backgroundColor: SehatKuColors.primarySoft,
                          foregroundColor: SehatKuColors.primaryDark,
                          minimumSize: const Size(44, 44),
                        ),
                        onPressed: openQr,
                        icon: const Icon(Icons.qr_code_2_rounded, size: 22),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildQuickMetricsRow(
    BuildContext context,
    ClinicDataProvider provider,
    bool isWide,
  ) {
    final isDark = SehatKuColors.isDark(context);
    final border = SehatKuColors.borderColor(context);
    final metrics = [
      (
        icon: Icons.medical_services_outlined,
        label: 'Dokter Aktif',
        shortLabel: 'Dokter',
        value: '${provider.activeDoctors.length}',
        shortValue: '${provider.activeDoctors.length}',
        color: isDark ? SehatKuColors.primaryDarkAccent : SehatKuColors.primary,
        bg: SehatKuColors.softAccentBg(context),
        onTap: widget.onNavigateToSchedule,
      ),
      (
        icon: Icons.local_hospital_outlined,
        label: 'Layanan Poli',
        shortLabel: 'Poli',
        value: '${DummyClinicData.poliCategories.length - 1} Poli',
        shortValue: '${DummyClinicData.poliCategories.length - 1}',
        color: isDark ? const Color(0xFF7DD3FC) : SehatKuColors.secondary,
        bg: isDark ? const Color(0xFF0E2F44) : SehatKuColors.secondarySoft,
        onTap: widget.onNavigateToSchedule,
      ),
      (
        icon: Icons.assignment_outlined,
        label: 'Rekam Medis',
        shortLabel: 'Rekam',
        value: '${provider.medicalRecords.length} Data',
        shortValue: '${provider.medicalRecords.length}',
        color: isDark ? const Color(0xFFC4B5FD) : const Color(0xFF6D28D9),
        bg: isDark ? const Color(0xFF281F44) : const Color(0xFFEDE9FE),
        onTap: widget.onNavigateToRecords,
      ),
      (
        icon: Icons.favorite_border_rounded,
        label: 'Favorit Saya',
        shortLabel: 'Favorit',
        value: '${provider.favoriteDoctorIds.length} Dokter',
        shortValue: '${provider.favoriteDoctorIds.length}',
        color: isDark ? const Color(0xFFFDA4AF) : const Color(0xFFBE123C),
        bg: isDark ? const Color(0xFF3E1824) : const Color(0xFFFFE4E6),
        onTap: widget.onNavigateToSchedule,
      ),
    ];

    if (!isWide) {
      return Card(
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            children: [
              for (int i = 0; i < metrics.length; i++) ...[
                Expanded(
                  child: InkWell(
                    onTap: metrics[i].onTap,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 12,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: metrics[i].bg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              metrics[i].icon,
                              color: metrics[i].color,
                              size: 16,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            metrics[i].shortValue,
                            maxLines: 1,
                            style: SehatKuTextStyles.tabular(
                              const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          Text(
                            metrics[i].shortLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: SehatKuColors.textSecondary(context),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (i < metrics.length - 1)
                  VerticalDivider(width: 1, thickness: 1, color: border),
              ],
            ],
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: metrics.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: 72,
      ),
      itemBuilder: (context, i) {
        final item = metrics[i];
        return Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: item.onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: item.bg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(item.icon, color: item.color, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SehatKuTextStyles.tabular(
                            const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLatestVitalsStrip(BuildContext context, dynamic record) {
    final accent = SehatKuColors.accentText(context);
    final subtle = SehatKuColors.textSecondary(context);
    final primaryText = SehatKuColors.textPrimary(context);

    return Container(
      decoration: BoxDecoration(
        color: SehatKuColors.softAccentBg(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: accent.withValues(alpha: 0.22),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onNavigateToRecords,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.monitor_heart_outlined,
                            size: 18,
                            color: accent,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'Tanda Vital Terakhir (${_formatShortDate(record.visitDate)})',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: primaryText,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: 14,
                        runSpacing: 6,
                        children: [
                          _vitalChip(
                            context,
                            Icons.favorite_outline,
                            'TD ${record.bloodPressure}',
                            subtle,
                          ),
                          _vitalChip(
                            context,
                            Icons.monitor_weight_outlined,
                            'BB ${record.bodyWeightKg} kg',
                            subtle,
                          ),
                          _vitalChip(
                            context,
                            Icons.event_repeat_outlined,
                            'Kontrol: ${record.nextControlDate}',
                            accent,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.chevron_right_rounded, size: 20, color: accent),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _vitalChip(
    BuildContext context,
    IconData icon,
    String label,
    Color textColor,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: textColor),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SehatKuTextStyles.tabular(
              TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHealthApiSection(
    BuildContext context,
    ClinicDataProvider provider,
    bool isWide,
  ) {
    final isDark = SehatKuColors.isDark(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.menu_book_outlined,
              size: 19,
              color: isDark ? const Color(0xFF7DD3FC) : SehatKuColors.secondary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Edukasi Kesehatan (REST API Publik)',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Muat ulang data REST API',
              onPressed: provider.isLoadingApi
                  ? null
                  : () => provider.fetchApiData(),
              icon: const Icon(Icons.refresh, size: 20),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (provider.isLoadingApi)
          const ArticleSkeletonList(itemCount: 3)
        else if (provider.apiErrorMessage != null &&
            provider.healthArticles.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.wifi_off_rounded,
                    color: SehatKuColors.statusAmberText(context),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Info API belum dimuat (mode offline). Data jadwal dan rekam medis lokal tetap aktif.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  TextButton(
                    onPressed: () => provider.fetchApiData(),
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          )
        else if (isWide)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: provider.healthArticles.take(3).length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              mainAxisExtent: 152,
            ),
            itemBuilder: (context, index) => _buildArticleCard(
              context,
              provider.healthArticles[index],
            ),
          )
        else
          Column(
            children: provider.healthArticles.take(3).map((article) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _buildArticleCard(context, article),
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget _buildArticleCard(BuildContext context, HealthArticle article) {
    final isDark = SehatKuColors.isDark(context);
    final subtle = SehatKuColors.textSecondary(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _showArticleDetailSheet(context, article),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF0C4A6E)
                          : SehatKuColors.secondarySoft,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      article.tags.first,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? const Color(0xFF7DD3FC)
                            : SehatKuColors.secondary,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Icon(Icons.visibility_outlined, size: 14, color: subtle),
                  const SizedBox(width: 4),
                  Text(
                    '${article.views}',
                    style: SehatKuTextStyles.tabular(
                      TextStyle(
                        fontSize: 11.5,
                        color: subtle,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                article.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                article.summary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
