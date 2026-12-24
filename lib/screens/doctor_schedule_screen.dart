import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/dummy_clinic_data.dart';
import '../models/doctor_model.dart';
import '../providers/clinic_data_provider.dart';
import '../routing/app_router.dart';
import '../theme/sehatku_theme.dart';
import '../widgets/doctor_card.dart';

enum DoctorSortMode { defaultOrder, highestRating, lowestFee, mostExperienced }

class DoctorScheduleScreen extends StatefulWidget {
  final void Function(Doctor doctor) onOpenBooking;

  const DoctorScheduleScreen({
    super.key,
    required this.onOpenBooking,
  });

  @override
  State<DoctorScheduleScreen> createState() => _DoctorScheduleScreenState();
}

class _DoctorScheduleScreenState extends State<DoctorScheduleScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _forceGridOnMobile = false;
  bool _favoritesOnly = false;
  DoctorSortMode _sortMode = DoctorSortMode.defaultOrder;
  String _bookingStatusFilter = 'Semua';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Doctor> _applySortAndFav(ClinicDataProvider provider) {
    final base = provider.filteredDoctors.where((doc) {
      if (_favoritesOnly && !provider.isDoctorFavorite(doc.id)) return false;
      return true;
    }).toList();

    switch (_sortMode) {
      case DoctorSortMode.highestRating:
        base.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case DoctorSortMode.lowestFee:
        base.sort((a, b) => a.consultationFee.compareTo(b.consultationFee));
        break;
      case DoctorSortMode.mostExperienced:
        base.sort((a, b) => b.experienceYears.compareTo(a.experienceYears));
        break;
      case DoctorSortMode.defaultOrder:
        break;
    }
    return base;
  }

  String _sortLabel(DoctorSortMode mode) => switch (mode) {
    DoctorSortMode.defaultOrder => 'Urutan Standar',
    DoctorSortMode.highestRating => 'Rating Tertinggi',
    DoctorSortMode.lowestFee => 'Tarif Terendah',
    DoctorSortMode.mostExperienced => 'Paling Berpengalaman',
  };

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClinicDataProvider>();
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPad = SehatKuResponsive.horizontalPadding(screenWidth);
    final isWide = screenWidth >= SehatKuResponsive.tabletBreakpoint;
    final doctors = _applySortAndFav(provider);

    return DefaultTabController(
      length: 2,
      child: Builder(
        builder: (tabContext) => Column(
          children: [
            Material(
              color: SehatKuColors.surfaceCard(context),
              child: TabBar(
                tabs: [
                  Tab(
                    text: 'Daftar Dokter (${doctors.length})',
                    icon: const Icon(Icons.people_alt_outlined, size: 18),
                  ),
                  Tab(
                    text: 'Antrean Saya (${provider.bookings.length})',
                    icon: const Icon(
                      Icons.confirmation_number_outlined,
                      size: 18,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildDoctorDirectoryTab(
                    context,
                    provider,
                    doctors,
                    screenWidth,
                    horizontalPad,
                    isWide,
                  ),
                  _buildMyBookingsTab(
                    tabContext,
                    provider,
                    horizontalPad,
                    isWide,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDoctorDirectoryTab(
    BuildContext context,
    ClinicDataProvider provider,
    List<Doctor> doctors,
    double screenWidth,
    double horizontalPad,
    bool isWide,
  ) {
    final isDark = SehatKuColors.isDark(context);
    final accent = SehatKuColors.accentText(context);

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(horizontalPad, 16, horizontalPad, 28),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: SehatKuColors.softAccentBg(context),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  provider.useApiDoctors
                                      ? Icons.public
                                      : Icons.storage_rounded,
                                  color: accent,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      provider.useApiDoctors
                                          ? 'Sumber Data: REST API Publik (DummyJSON)'
                                          : 'Sumber Data: Direktori Klinik SehatKu (12 Dokter)',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                    Text(
                                      provider.useApiDoctors
                                          ? 'JSON di-parsing langsung ke model class Doctor'
                                          : 'Aktifkan untuk memuat daftar dokter mitra dari API',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              if (provider.isLoadingApi)
                                const Padding(
                                  padding: EdgeInsets.only(right: 8),
                                  child: SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                ),
                              Switch(
                                key: const Key('switch_api_source'),
                                value: provider.useApiDoctors,
                                onChanged: (val) =>
                                    provider.toggleDoctorDataSource(val),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (provider.useApiDoctors &&
                          provider.apiErrorMessage != null &&
                          provider.apiDoctors.isEmpty) ...[
                        const SizedBox(height: 10),
                        Card(
                          color: SehatKuColors.statusAmberBg(context),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.warning_amber_rounded,
                                  color: SehatKuColors.statusAmberText(context),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Gagal terhubung ke API (${provider.apiErrorMessage}). Menampilkan data cadangan lokal agar layanan tetap berjalan.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: SehatKuColors.statusAmberText(
                                        context,
                                      ),
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => provider.fetchApiData(
                                    activateApiDoctors: true,
                                  ),
                                  child: const Text('Muat Ulang'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              key: const Key('schedule_search_textfield'),
                              controller: _searchController,
                              onChanged: provider.setSearchQuery,
                              decoration: InputDecoration(
                                hintText:
                                    'Cari dokter, poli, atau hari praktik...',
                                prefixIcon: Icon(Icons.search, color: accent),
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
                          ),
                          const SizedBox(width: 8),
                          PopupMenuButton<DoctorSortMode>(
                            key: const Key('doctor_sort_menu_button'),
                            tooltip: 'Urutkan dokter',
                            initialValue: _sortMode,
                            onSelected: (mode) =>
                                setState(() => _sortMode = mode),
                            itemBuilder: (_) => DoctorSortMode.values
                                .map(
                                  (m) => PopupMenuItem(
                                    value: m,
                                    child: Text(_sortLabel(m)),
                                  ),
                                )
                                .toList(),
                            child: Container(
                              height: 48,
                              width: 48,
                              decoration: BoxDecoration(
                                color: SehatKuColors.surfaceCard(context),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: SehatKuColors.borderColor(context),
                                ),
                              ),
                              child: Icon(
                                Icons.swap_vert_rounded,
                                color: _sortMode == DoctorSortMode.defaultOrder
                                    ? SehatKuColors.textSecondary(context)
                                    : accent,
                              ),
                            ),
                          ),
                          if (!isWide) ...[
                            const SizedBox(width: 8),
                            IconButton.filledTonal(
                              tooltip: _forceGridOnMobile
                                  ? 'Tampilan ListView'
                                  : 'Tampilan GridView',
                              style: IconButton.styleFrom(
                                minimumSize: const Size(48, 48),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () {
                                setState(() {
                                  _forceGridOnMobile = !_forceGridOnMobile;
                                });
                              },
                              icon: Icon(
                                _forceGridOnMobile
                                    ? Icons.view_list_rounded
                                    : Icons.grid_view_rounded,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 12),

                      SizedBox(
                        height: 40,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: DummyClinicData.poliCategories.length + 1,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              return FilterChip(
                                key: const Key('schedule_favorites_only_chip'),
                                label: const Text('Favorit Saja'),
                                avatar: Icon(
                                  _favoritesOnly
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  size: 16,
                                  color: _favoritesOnly
                                      ? const Color(0xFFE11D48)
                                      : SehatKuColors.textSecondary(context),
                                ),
                                selected: _favoritesOnly,
                                showCheckmark: false,
                                onSelected: (val) =>
                                    setState(() => _favoritesOnly = val),
                              );
                            }
                            final poli =
                                DummyClinicData.poliCategories[index - 1];
                            final selected = provider.selectedPoli == poli;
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
                              onSelected: (_) => provider.setSelectedPoli(poli),
                            );
                          },
                        ),
                      ),
                      if (_sortMode != DoctorSortMode.defaultOrder ||
                          _favoritesOnly) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            if (_sortMode != DoctorSortMode.defaultOrder)
                              InputChip(
                                key: const Key('active_sort_chip'),
                                avatar: Icon(
                                  Icons.swap_vert_rounded,
                                  size: 16,
                                  color: accent,
                                ),
                                label: Text(
                                  'Urutan: ${_sortLabel(_sortMode)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: accent,
                                  ),
                                ),
                                backgroundColor: SehatKuColors.softAccentBg(
                                  context,
                                ),
                                side: BorderSide(
                                  color: accent.withValues(alpha: 0.28),
                                ),
                                deleteIconColor: accent,
                                onDeleted: () => setState(
                                  () => _sortMode = DoctorSortMode.defaultOrder,
                                ),
                              ),
                            if (_favoritesOnly)
                              InputChip(
                                avatar: const Icon(
                                  Icons.favorite,
                                  size: 15,
                                  color: Color(0xFFE11D48),
                                ),
                                label: Text(
                                  'Favorit saja',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: accent,
                                  ),
                                ),
                                backgroundColor: SehatKuColors.softAccentBg(
                                  context,
                                ),
                                side: BorderSide(
                                  color: accent.withValues(alpha: 0.28),
                                ),
                                deleteIconColor: accent,
                                onDeleted: () =>
                                    setState(() => _favoritesOnly = false),
                              ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 14),

                      if (doctors.isEmpty)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(28),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.person_search_outlined,
                                  size: 40,
                                  color: SehatKuColors.textSecondary(context),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'Tidak ditemukan jadwal dokter yang sesuai filter.',
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 10),
                                OutlinedButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    provider.setSearchQuery('');
                                    provider.setSelectedPoli('Semua');
                                    setState(() {
                                      _favoritesOnly = false;
                                      _sortMode = DoctorSortMode.defaultOrder;
                                    });
                                  },
                                  child: const Text('Reset Semua Filter'),
                                ),
                              ],
                            ),
                          ),
                        )
                      else if (isWide || _forceGridOnMobile)
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: doctors.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: isWide
                                    ? SehatKuResponsive.gridColumns(screenWidth)
                                    : 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                mainAxisExtent:
                                    (provider.compactCards ||
                                        _forceGridOnMobile)
                                    ? 162
                                    : 206,
                              ),
                          itemBuilder: (context, index) {
                            final doc = doctors[index];
                            return DoctorCard(
                              doctor: doc,
                              compact:
                                  provider.compactCards || _forceGridOnMobile,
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
                          itemCount: doctors.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final doc = doctors[index];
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
                    ],
                  ),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _buildMyBookingsTab(
    BuildContext context,
    ClinicDataProvider provider,
    double horizontalPad,
    bool isWide,
  ) {
    final allBookings = provider.bookings;
    final filtered = _bookingStatusFilter == 'Semua'
        ? allBookings
        : allBookings.where((b) => b.status == _bookingStatusFilter).toList();
    final isDark = SehatKuColors.isDark(context);
    final subtle = SehatKuColors.textSecondary(context);
    final accent = SehatKuColors.accentText(context);

    return ListView(
      padding: EdgeInsets.fromLTRB(horizontalPad, 16, horizontalPad, 28),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: 4,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, idx) {
                      const statuses = [
                        'Semua',
                        'Terjadwal',
                        'Selesai',
                        'Dibatalkan',
                      ];
                      final st = statuses[idx];
                      final selected = _bookingStatusFilter == st;
                      return ChoiceChip(
                        key: Key('booking_status_filter_$st'),
                        label: Text(st),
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
                            setState(() => _bookingStatusFilter = st),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                if (filtered.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        children: [
                          Icon(
                            Icons.confirmation_number_outlined,
                            size: 40,
                            color: subtle,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            allBookings.isEmpty
                                ? 'Belum ada pendaftaran antrean. Pilih dokter pada tab Daftar Dokter untuk mengambil nomor antrean.'
                                : 'Tidak ada antrean dengan status "$_bookingStatusFilter".',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () {
                              if (allBookings.isEmpty) {
                                DefaultTabController.of(context).animateTo(0);
                              } else {
                                setState(() => _bookingStatusFilter = 'Semua');
                              }
                            },
                            icon: Icon(
                              allBookings.isEmpty
                                  ? Icons.search
                                  : Icons.filter_alt_off_outlined,
                              size: 16,
                            ),
                            label: Text(
                              allBookings.isEmpty
                                  ? 'Cari Dokter Sekarang'
                                  : 'Tampilkan Semua',
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...filtered.map((item) {
                    final isScheduled = item.status == 'Terjadwal';
                    final (statusBg, statusFg, statusIcon) = switch (item
                        .status) {
                      'Selesai' => (
                        SehatKuColors.statusSuccessBg(context),
                        SehatKuColors.statusSuccessText(context),
                        Icons.check_circle_outline,
                      ),
                      'Dibatalkan' => (
                        SehatKuColors.statusDangerBg(context),
                        SehatKuColors.statusDangerText(context),
                        Icons.cancel_outlined,
                      ),
                      _ => (
                        SehatKuColors.softAccentBg(context),
                        accent,
                        Icons.schedule_rounded,
                      ),
                    };

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: SehatKuColors.softAccentBg(
                                        context,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'Antrean ${item.queueNumber}',
                                      style: SehatKuTextStyles.tabular(
                                        TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: accent,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: statusBg,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          statusIcon,
                                          size: 13,
                                          color: statusFg,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          item.status,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: statusFg,
                                            fontSize: 11.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    item.paymentType,
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                item.doctorName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${item.poli} • ${item.room}',
                                style: TextStyle(
                                  color: accent,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.5,
                                ),
                              ),
                              const SizedBox(height: 10),
                              _bookingMetaRow(
                                Icons.event_outlined,
                                '${item.visitDate} • Sesi ${item.sessionTime}',
                                SehatKuColors.textPrimary(context),
                                tabular: true,
                              ),
                              const SizedBox(height: 4),
                              _bookingMetaRow(
                                Icons.person_outline,
                                '${item.patientName} (NIK: ${item.patientNik})',
                                SehatKuColors.textPrimary(context),
                                tabular: true,
                              ),
                              const SizedBox(height: 4),
                              _bookingMetaRow(
                                Icons.notes_outlined,
                                item.complaint,
                                subtle,
                              ),
                              const Divider(height: 22),
                              Wrap(
                                alignment: WrapAlignment.end,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      minimumSize: const Size(0, 38),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 8,
                                      ),
                                    ),
                                    onPressed: () {
                                      Navigator.pushNamed(
                                        context,
                                        AppRouter.qrTicket,
                                        arguments: item,
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.qr_code_2_rounded,
                                      size: 17,
                                    ),
                                    label: const Text('QR Antrean'),
                                  ),
                                  if (isScheduled && item.id != null) ...[
                                    OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(
                                        minimumSize: const Size(0, 38),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                      ),
                                      onPressed: () async {
                                        await provider.updateBookingStatus(
                                          item.id!,
                                          'Selesai',
                                        );
                                        if (!context.mounted) return;
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Antrean ${item.queueNumber} ditandai selesai.',
                                            ),
                                          ),
                                        );
                                      },
                                      icon: Icon(
                                        Icons.check_circle_outline,
                                        size: 16,
                                        color: SehatKuColors.statusSuccessText(
                                          context,
                                        ),
                                      ),
                                      label: const Text('Tandai Selesai'),
                                    ),
                                    TextButton.icon(
                                      onPressed: () =>
                                          provider.updateBookingStatus(
                                            item.id!,
                                            'Dibatalkan',
                                          ),
                                      icon: const Icon(
                                        Icons.cancel_outlined,
                                        size: 16,
                                        color: SehatKuColors.danger,
                                      ),
                                      label: const Text(
                                        'Batalkan',
                                        style: TextStyle(
                                          color: SehatKuColors.danger,
                                        ),
                                      ),
                                    ),
                                  ],
                                  if (item.id != null)
                                    IconButton(
                                      tooltip: 'Hapus riwayat antrean',
                                      onPressed: () =>
                                          provider.deleteBooking(item.id!),
                                      icon: Icon(
                                        Icons.delete_outline,
                                        size: 19,
                                        color: subtle,
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _bookingMetaRow(
    IconData icon,
    String text,
    Color textColor, {
    bool tabular = false,
  }) {
    final style = TextStyle(fontSize: 12.5, color: textColor, height: 1.35);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1.5),
          child: Icon(icon, size: 15, color: textColor),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: tabular ? SehatKuTextStyles.tabular(style) : style,
          ),
        ),
      ],
    );
  }
}
