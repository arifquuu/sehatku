import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/doctor_model.dart';
import '../providers/clinic_data_provider.dart';
import '../routing/app_router.dart';
import '../services/notification_service.dart';
import '../theme/sehatku_theme.dart';
import '../utils/patient_validator.dart';
import '../widgets/clinic_prep_checklist_widget.dart';
import '../widgets/doctor_avatar.dart';

class BookingDetailScreen extends StatefulWidget {
  static const String routeName = '/booking';
  final Doctor doctor;

  const BookingDetailScreen({
    super.key,
    required this.doctor,
  });

  @override
  State<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends State<BookingDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _nikController;
  final TextEditingController _complaintController = TextEditingController();

  late final List<DateTime> _quickDates;
  late DateTime _selectedDate;
  late String _selectedSession;
  String _paymentType = 'BPJS Kesehatan';
  bool _isSubmitting = false;

  static const List<String> _shortDays = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static const List<String> _fullMonths = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _quickDates = List.generate(7, (i) => today.add(Duration(days: i)));
    _selectedDate = today.add(const Duration(days: 1));
    _selectedSession = widget.doctor.availableSessions.first;

    final profile = context.read<ClinicDataProvider>().patientProfile;
    _nameController = TextEditingController(text: profile['name'] ?? '');
    _nikController = TextEditingController(text: profile['nik'] ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nikController.dispose();
    _complaintController.dispose();
    super.dispose();
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')} ${_fullMonths[date.month - 1]} ${date.year}';

  Future<void> _pickVisitDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  Future<void> _submitBooking() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    final provider = context.read<ClinicDataProvider>();
    final created = await provider.createBooking(
      doctor: widget.doctor,
      patientName: _nameController.text.trim(),
      patientNik: _nikController.text.trim(),
      visitDate: _formatDate(_selectedDate),
      sessionTime: _selectedSession,
      paymentType: _paymentType,
      complaint: _complaintController.text.trim(),
    );

    if (provider.reminderEnabled) {
      await NotificationService.instance.showBookingNotification(created);
    }

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: SehatKuColors.success, size: 26),
            SizedBox(width: 10),
            Expanded(child: Text('Booking Berhasil!')),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: SehatKuColors.softAccentBg(ctx),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  Text(
                    'NOMOR ANTREAN KLINIK',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: SehatKuColors.accentText(ctx),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    created.queueNumber,
                    style: SehatKuTextStyles.tabular(
                      TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: SehatKuColors.accentText(ctx),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text('Dokter: ${created.doctorName}'),
            const SizedBox(height: 3),
            Text('Poli: ${created.poli} (${created.room})'),
            const SizedBox(height: 3),
            Text(
              'Jadwal: ${created.visitDate} • ${created.sessionTime}',
              style: SehatKuTextStyles.tabular(const TextStyle(fontSize: 13.5)),
            ),
            const SizedBox(height: 3),
            Text('Penjamin: ${created.paymentType}'),
            const SizedBox(height: 10),
            Text(
              'Data pendaftaran disimpan ke SQLite lokal agar tetap bisa dibuka offline.',
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.pushReplacementNamed(
                context,
                AppRouter.qrTicket,
                arguments: created,
              );
            },
            icon: const Icon(Icons.qr_code_2_rounded, size: 18),
            label: const Text('Lihat QR Antrean'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop(created);
            },
            child: const Text('Selesai & Kembali'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClinicDataProvider>();
    final doc = widget.doctor;
    final isFav = provider.isDoctorFavorite(doc.id);
    final isDark = SehatKuColors.isDark(context);
    final accent = SehatKuColors.accentText(context);
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPad = SehatKuResponsive.horizontalPadding(width);
    final currencyFmt = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    final estimatedCost = PatientValidator.calculateConsultationEstimate(
      baseFee: doc.consultationFee,
      isBpjs: _paymentType == 'BPJS Kesehatan',
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Dokter & Booking'),
        actions: [
          IconButton(
            tooltip: isFav ? 'Hapus dari Favorit' : 'Simpan Dokter Favorit',
            onPressed: () => provider.toggleFavoriteDoctor(doc.id),
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: isFav
                  ? (isDark ? const Color(0xFFFB7185) : const Color(0xFFE11D48))
                  : SehatKuColors.textPrimary(context),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(horizontalPad, 18, horizontalPad, 34),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              DoctorAvatar(doctor: doc, size: 74),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      doc.name,
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.2,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${doc.specialistTitle} • ${doc.poli}',
                                      style: TextStyle(
                                        color: accent,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'No. STR: ${doc.strNumber}',
                                      style: SehatKuTextStyles.tabular(
                                        Theme.of(context).textTheme.bodySmall!,
                                      ),
                                    ),
                                    Text(
                                      'Alumni: ${doc.alumniUniversity}',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Text(
                            doc.bio,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const Divider(height: 24),
                          Wrap(
                            spacing: 16,
                            runSpacing: 8,
                            children: [
                              _infoBadge(
                                context,
                                Icons.meeting_room_outlined,
                                doc.room,
                              ),
                              _infoBadge(
                                context,
                                Icons.work_history_outlined,
                                '${doc.experienceYears} Tahun Praktik',
                              ),
                              _infoBadge(
                                context,
                                Icons.payments_outlined,
                                '${currencyFmt.format(doc.consultationFee)} / BPJS',
                              ),
                              _infoBadge(
                                context,
                                Icons.people_outline,
                                'Kuota Harian: ${doc.quota} Pasien',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  const ClinicPrepChecklistWidget(),
                  const SizedBox(height: 22),

                  Row(
                    children: [
                      _stepBadge(context, '1'),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Pilih Jadwal Kunjungan',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hari Praktik Reguler: ${doc.scheduleDays} (${doc.scheduleTime})',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: accent,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 76,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: _quickDates.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 8),
                              itemBuilder: (context, idx) {
                                final d = _quickDates[idx];
                                final selected = _isSameDay(d, _selectedDate);
                                final bg = selected
                                    ? (isDark
                                        ? SehatKuColors.primaryDarkAccent
                                        : SehatKuColors.primary)
                                    : SehatKuColors.surfaceSubtle(context);
                                final fg = selected
                                    ? (isDark
                                        ? SehatKuColors.darkBackground
                                        : Colors.white)
                                    : SehatKuColors.textPrimary(context);
                                final fgSub = selected
                                    ? fg.withValues(alpha: 0.85)
                                    : SehatKuColors.textSecondary(context);

                                return InkWell(
                                  key: Key('quick_date_chip_$idx'),
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () =>
                                      setState(() => _selectedDate = d),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 160),
                                    width: 62,
                                    decoration: BoxDecoration(
                                      color: bg,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: selected
                                            ? bg
                                            : SehatKuColors.borderColor(
                                                context,
                                              ),
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          _shortDays[d.weekday - 1],
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: fgSub,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${d.day}',
                                          style: SehatKuTextStyles.tabular(
                                            TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w800,
                                              color: fg,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          _shortMonths[d.month - 1],
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w600,
                                            color: fgSub,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 12),
                          InkWell(
                            onTap: _pickVisitDate,
                            borderRadius: BorderRadius.circular(12),
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Tanggal Kunjungan Terpilih',
                                prefixIcon: Icon(Icons.event),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      _formatDate(_selectedDate),
                                      key: const Key('booking_selected_date_text'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: SehatKuTextStyles.tabular(
                                        const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Pilih Tanggal Lain',
                                    style: TextStyle(
                                      color: accent,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Pilih Sesi Jam Praktik:',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: doc.availableSessions.map((session) {
                              final selected = _selectedSession == session;
                              return ChoiceChip(
                                label: Text(session),
                                selected: selected,
                                selectedColor: isDark
                                    ? SehatKuColors.primaryDarkAccent
                                    : SehatKuColors.primary,
                                labelStyle: SehatKuTextStyles.tabular(
                                  TextStyle(
                                    color: selected
                                        ? (isDark
                                            ? SehatKuColors.darkBackground
                                            : Colors.white)
                                        : SehatKuColors.textPrimary(context),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                onSelected: (_) {
                                  setState(() => _selectedSession = session);
                                },
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),

                  Row(
                    children: [
                      _stepBadge(context, '2'),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Data Pendaftaran Pasien',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextFormField(
                            key: const Key('booking_name_field'),
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Nama Lengkap Pasien',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            validator: PatientValidator.validatePatientName,
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            key: const Key('booking_nik_field'),
                            controller: _nikController,
                            keyboardType: TextInputType.number,
                            maxLength: 16,
                            decoration: const InputDecoration(
                              labelText: 'NIK Pasien (16 Digit)',
                              prefixIcon: Icon(Icons.badge_outlined),
                              counterText: '',
                            ),
                            validator: PatientValidator.validateNik,
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Jenis Penjamin Layanan:',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            children: ['BPJS Kesehatan', 'Pasien Umum'].map((
                              type,
                            ) {
                              final selected = _paymentType == type;
                              return ChoiceChip(
                                label: Text(type),
                                selected: selected,
                                selectedColor: isDark
                                    ? SehatKuColors.primaryDarkAccent
                                    : SehatKuColors.primary,
                                labelStyle: TextStyle(
                                  color: selected
                                      ? (isDark
                                          ? SehatKuColors.darkBackground
                                          : Colors.white)
                                      : SehatKuColors.textPrimary(context),
                                  fontWeight: FontWeight.w600,
                                ),
                                onSelected: (_) {
                                  setState(() => _paymentType = type);
                                },
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: SehatKuColors.surfaceSubtle(context),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Estimasi Biaya Konsultasi',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    estimatedCost == 0
                                        ? 'Rp 0 (Ditanggung BPJS)'
                                        : currencyFmt.format(estimatedCost),
                                    textAlign: TextAlign.end,
                                    style: SehatKuTextStyles.tabular(
                                      TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: accent,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            key: const Key('booking_complaint_field'),
                            controller: _complaintController,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'Keluhan Utama / Tujuan Kontrol',
                              hintText:
                                  'Contoh: Demam 2 hari, kontrol tekanan darah, atau pembersihan karang gigi...',
                              alignLabelWithHint: true,
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Mohon tuliskan keluhan singkat pasien';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      key: const Key('submit_booking_button'),
                      onPressed: _isSubmitting ? null : _submitBooking,
                      icon: const Icon(Icons.confirmation_number_outlined),
                      label: Text(
                        _isSubmitting
                            ? 'Menyimpan Pendaftaran...'
                            : 'Konfirmasi Booking & Ambil Nomor Antrean',
                        style: const TextStyle(fontSize: 14.5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _stepBadge(BuildContext context, String step) {
    final isDark = SehatKuColors.isDark(context);
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: isDark
            ? SehatKuColors.primaryDarkAccent
            : SehatKuColors.primary,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        step,
        style: SehatKuTextStyles.tabular(
          TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: isDark ? SehatKuColors.darkBackground : Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _infoBadge(BuildContext context, IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: SehatKuColors.accentText(context)),
        const SizedBox(width: 5),
        Text(
          text,
          style: SehatKuTextStyles.tabular(
            const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
