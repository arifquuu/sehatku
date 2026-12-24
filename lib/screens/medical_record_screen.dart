import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../data/dummy_clinic_data.dart';
import '../models/medical_record_model.dart';
import '../providers/clinic_data_provider.dart';
import '../services/media_service.dart';
import '../services/notification_service.dart';
import '../theme/sehatku_theme.dart';
import '../widgets/medical_document_preview.dart';

class MedicalRecordScreen extends StatefulWidget {
  const MedicalRecordScreen({super.key});

  @override
  State<MedicalRecordScreen> createState() => _MedicalRecordScreenState();
}

class _MedicalRecordScreenState extends State<MedicalRecordScreen> {
  static const List<String> _monthsId = [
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

  final TextEditingController _searchController = TextEditingController();
  final MediaService _mediaService = MediaService();
  String _poliFilter = 'Semua';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatDateId(DateTime dt) =>
      '${dt.day} ${_monthsId[dt.month - 1]} ${dt.year}';

  Future<void> _pickDateInto(
    BuildContext dialogContext,
    TextEditingController controller, {
    required bool allowFutureOnly,
  }) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: dialogContext,
      initialDate: allowFutureOnly ? now.add(const Duration(days: 7)) : now,
      firstDate: allowFutureOnly ? now : DateTime(now.year - 5),
      lastDate: DateTime(now.year + 2),
      helpText: allowFutureOnly
          ? 'Pilih Jadwal Kontrol Ulang'
          : 'Pilih Tanggal Kunjungan',
    );
    if (picked != null) {
      controller.text = _formatDateId(picked);
    }
  }

  List<MedicalRecord> _filterRecords(List<MedicalRecord> records) {
    final q = _searchController.text.trim().toLowerCase();
    return records.where((rec) {
      final matchesPoli = _poliFilter == 'Semua' || rec.poli == _poliFilter;
      if (!matchesPoli) return false;
      if (q.isEmpty) return true;
      return rec.diagnosis.toLowerCase().contains(q) ||
          rec.doctorName.toLowerCase().contains(q) ||
          rec.poli.toLowerCase().contains(q) ||
          rec.treatmentAndPrescription.toLowerCase().contains(q) ||
          rec.visitDate.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _showRecordFormDialog({MedicalRecord? existing}) async {
    final provider = context.read<ClinicDataProvider>();
    final profile = provider.patientProfile;

    final visitDateCtrl = TextEditingController(
      text: existing?.visitDate ?? _formatDateId(DateTime.now()),
    );
    final doctorCtrl = TextEditingController(
      text: existing?.doctorName ?? DummyClinicData.localDoctors.first.name,
    );
    final diagnosisCtrl = TextEditingController(
      text: existing?.diagnosis ?? '',
    );
    final symptomsCtrl = TextEditingController(text: existing?.symptoms ?? '');
    final prescriptionCtrl = TextEditingController(
      text: existing?.treatmentAndPrescription ?? '',
    );
    final bpCtrl = TextEditingController(
      text: existing?.bloodPressure ?? '120/80 mmHg',
    );
    final weightCtrl = TextEditingController(
      text: (existing?.bodyWeightKg ?? 64.0).toString(),
    );
    final nextControlCtrl = TextEditingController(
      text:
          existing?.nextControlDate ??
          _formatDateId(DateTime.now().add(const Duration(days: 14))),
    );
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    String selectedPoli = existing?.poli ?? 'Poli Umum';
    String? attachedPhotoPath = existing?.documentPhotoPath;
    String? attachmentNotice;

    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            existing == null
                ? 'Tambah Catatan Rekam Medis'
                : 'Edit Rekam Medis',
          ),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: selectedPoli,
                      decoration: const InputDecoration(
                        labelText: 'Poli Layanan',
                      ),
                      items: DummyClinicData.poliCategories
                          .where((p) => p != 'Semua')
                          .map(
                            (p) => DropdownMenuItem(value: p, child: Text(p)),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() => selectedPoli = val);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      key: const Key('mr_visit_date_field'),
                      controller: visitDateCtrl,
                      decoration: InputDecoration(
                        labelText: 'Tanggal Kunjungan',
                        suffixIcon: IconButton(
                          tooltip: 'Pilih tanggal kunjungan',
                          icon: const Icon(Icons.calendar_today_outlined, size: 18),
                          onPressed: () => _pickDateInto(
                            ctx,
                            visitDateCtrl,
                            allowFutureOnly: false,
                          ),
                        ),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      key: const Key('mr_doctor_field'),
                      controller: doctorCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Dokter Pemeriksa',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      key: const Key('mr_diagnosis_field'),
                      controller: diagnosisCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Diagnosis Medis',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Diagnosis wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      key: const Key('mr_symptoms_field'),
                      controller: symptomsCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Gejala / Keluhan Pasien',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      key: const Key('mr_prescription_field'),
                      controller: prescriptionCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Tindakan & Resep Obat',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Resep/tindakan wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: bpCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Tekanan Darah',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: weightCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Berat Badan (kg)',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: nextControlCtrl,
                      decoration: InputDecoration(
                        labelText: 'Jadwal Kontrol Ulang',
                        suffixIcon: IconButton(
                          tooltip: 'Pilih jadwal kontrol ulang',
                          icon: const Icon(Icons.event_repeat_outlined, size: 18),
                          onPressed: () => _pickDateInto(
                            ctx,
                            nextControlCtrl,
                            allowFutureOnly: true,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: notesCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Catatan Tambahan Dokter',
                      ),
                    ),
                    const SizedBox(height: 14),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Lampiran Foto Dokumen Medis (Resep / Hasil Lab)',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: SehatKuColors.textPrimary(context),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            key: const Key('mr_pick_gallery_button'),
                            onPressed: () async {
                              final result = await _mediaService
                                  .pickMedicalDocument(ImageSource.gallery);
                              setDialogState(() {
                                if (result.savedPath != null) {
                                  attachedPhotoPath = result.savedPath;
                                }
                                attachmentNotice = result.message;
                              });
                              if (result.permanentlyDenied && ctx.mounted) {
                                ScaffoldMessenger.of(ctx).showSnackBar(
                                  SnackBar(
                                    content: Text(result.message),
                                    action: SnackBarAction(
                                      label: 'Pengaturan',
                                      onPressed: openAppSettings,
                                    ),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(
                              Icons.photo_library_outlined,
                              size: 17,
                            ),
                            label: const Text('Galeri'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            key: const Key('mr_pick_camera_button'),
                            onPressed: () async {
                              final result = await _mediaService
                                  .pickMedicalDocument(ImageSource.camera);
                              setDialogState(() {
                                if (result.savedPath != null) {
                                  attachedPhotoPath = result.savedPath;
                                }
                                attachmentNotice = result.message;
                              });
                              if (result.permanentlyDenied && ctx.mounted) {
                                ScaffoldMessenger.of(ctx).showSnackBar(
                                  SnackBar(
                                    content: Text(result.message),
                                    action: SnackBarAction(
                                      label: 'Pengaturan',
                                      onPressed: openAppSettings,
                                    ),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(
                              Icons.camera_alt_outlined,
                              size: 17,
                            ),
                            label: const Text('Kamera'),
                          ),
                        ),
                      ],
                    ),
                    if (attachmentNotice != null) ...[
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          attachmentNotice!,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: SehatKuColors.textSecondary(context),
                          ),
                        ),
                      ),
                    ],
                    if (attachedPhotoPath != null) ...[
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: MedicalDocumentPreview(
                          photoPath: attachedPhotoPath!,
                          height: 120,
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () => setDialogState(() {
                            attachedPhotoPath = null;
                            attachmentNotice = 'Lampiran foto dihapus.';
                          }),
                          icon: Icon(
                            Icons.delete_outline,
                            size: 16,
                            color: SehatKuColors.statusDangerText(context),
                          ),
                          label: Text(
                            'Hapus Lampiran',
                            style: TextStyle(
                              color: SehatKuColors.statusDangerText(context),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              key: const Key('save_mr_button'),
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final record = MedicalRecord(
                  id: existing?.id,
                  patientName: profile['name'] ?? 'M. Fadjri Akbar',
                  medicalRecordNumber: profile['rmNumber'] ?? 'RM-2026-0104',
                  visitDate: visitDateCtrl.text.trim(),
                  poli: selectedPoli,
                  doctorName: doctorCtrl.text.trim(),
                  diagnosis: diagnosisCtrl.text.trim(),
                  symptoms: symptomsCtrl.text.trim().isEmpty
                      ? 'Pemeriksaan rawat jalan'
                      : symptomsCtrl.text.trim(),
                  treatmentAndPrescription: prescriptionCtrl.text.trim(),
                  bloodPressure: bpCtrl.text.trim(),
                  bodyWeightKg:
                      double.tryParse(weightCtrl.text.trim()) ?? 64.0,
                  nextControlDate: nextControlCtrl.text.trim(),
                  notes: notesCtrl.text.trim(),
                  documentPhotoPath: attachedPhotoPath,
                );

                if (existing == null) {
                  await provider.addMedicalRecord(record);
                } else {
                  await provider.updateMedicalRecord(record);
                }

                if (ctx.mounted) {
                  Navigator.of(ctx).pop();
                }
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        existing == null
                            ? 'Rekam medis baru berhasil disimpan.'
                            : 'Rekam medis berhasil diperbarui.',
                      ),
                    ),
                  );
                }
              },
              child: const Text('Simpan SQLite'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(MedicalRecord record) async {
    if (record.id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Rekam Medis?'),
        content: Text(
          'Catatan "${record.diagnosis}" tanggal ${record.visitDate} akan dihapus dari penyimpanan lokal perangkat.',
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
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await context.read<ClinicDataProvider>().deleteMedicalRecord(record.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Catatan rekam medis dihapus.')),
        );
      }
    }
  }

  Future<void> _showPhotoPreviewDialog(MedicalRecord rec) async {
    final path = rec.documentPhotoPath;
    if (path == null || path.isEmpty) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Lampiran: ${rec.diagnosis}'),
        content: SizedBox(
          width: 440,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: MedicalDocumentPreview(
              photoPath: path,
              height: 300,
              fit: BoxFit.contain,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Future<void> _showRecordDetailSheet(MedicalRecord rec) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final primaryText = SehatKuColors.textPrimary(ctx);
        final secondaryText = SehatKuColors.textSecondary(ctx);
        final accentText = SehatKuColors.accentText(ctx);
        final subtleBg = SehatKuColors.surfaceSubtle(ctx);
        final border = SehatKuColors.borderColor(ctx);
        final hasPhoto =
            rec.documentPhotoPath != null && rec.documentPhotoPath!.isNotEmpty;

        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(ctx).height * 0.85,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: SehatKuColors.softAccentBg(ctx),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          rec.poli,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: accentText,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: SehatKuColors.statusAmberBg(ctx),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          rec.visitDate,
                          style: SehatKuTextStyles.tabular(
                            TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: SehatKuColors.statusAmberText(ctx),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    rec.diagnosis,
                    style: Theme.of(ctx).textTheme.headlineSmall?.copyWith(
                      color: primaryText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Pemeriksa: ${rec.doctorName}',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: secondaryText,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _vitalPill(
                          ctx,
                          icon: Icons.favorite_outline,
                          label: 'Tekanan Darah',
                          value: rec.bloodPressure,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _vitalPill(
                          ctx,
                          icon: Icons.monitor_weight_outlined,
                          label: 'Berat Badan',
                          value: '${rec.bodyWeightKg} kg',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _detailSectionBox(
                    ctx,
                    icon: Icons.healing_outlined,
                    title: 'Keluhan & Gejala',
                    body: rec.symptoms.isNotEmpty
                        ? rec.symptoms
                        : 'Tidak ada catatan keluhan tambahan.',
                    bg: subtleBg,
                    border: border,
                  ),
                  const SizedBox(height: 10),
                  _detailSectionBox(
                    ctx,
                    icon: Icons.medication_outlined,
                    title: 'Tindakan & Resep Obat',
                    body: rec.treatmentAndPrescription,
                    bg: subtleBg,
                    border: border,
                  ),
                  if (rec.notes.trim().isNotEmpty) ...[
                    const SizedBox(height: 10),
                    _detailSectionBox(
                      ctx,
                      icon: Icons.notes_outlined,
                      title: 'Catatan Dokter',
                      body: rec.notes,
                      bg: subtleBg,
                      border: border,
                    ),
                  ],
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: SehatKuColors.softAccentBg(ctx),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: accentText.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.event_repeat_outlined,
                          size: 18,
                          color: accentText,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Jadwal Kontrol Ulang: ${rec.nextControlDate}',
                            style: SehatKuTextStyles.tabular(
                              TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: accentText,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (hasPhoto) ...[
                    const SizedBox(height: 14),
                    Text(
                      'Lampiran Dokumen Medis',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: secondaryText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => _showPhotoPreviewDialog(rec),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            MedicalDocumentPreview(
                              photoPath: rec.documentPhotoPath!,
                              height: 160,
                            ),
                            Container(
                              margin: const EdgeInsets.all(8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.65),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.zoom_in_outlined,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Perbesar',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    key: const Key('mr_sheet_remind_button'),
                    onPressed: () async {
                      final res = await NotificationService.instance
                          .scheduleControlReminder(
                            id: 950 + (rec.id ?? 0),
                            title: 'Pengingat Kontrol: ${rec.poli}',
                            body:
                                'Kontrol ulang ${rec.diagnosis} bersama ${rec.doctorName} (${rec.nextControlDate}).',
                            scheduledAt: DateTime.now().add(
                              const Duration(seconds: 5),
                            ),
                          );
                      if (!ctx.mounted) return;
                      Navigator.of(ctx).pop();
                      if (!mounted) return;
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
                    icon: const Icon(
                      Icons.notifications_active_outlined,
                      size: 18,
                    ),
                    label: const Text('Jadwalkan Pengingat Kontrol'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(ctx).pop();
                            _showRecordFormDialog(existing: rec);
                          },
                          icon: const Icon(Icons.edit_outlined, size: 17),
                          label: const Text('Edit'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor:
                                SehatKuColors.statusDangerText(ctx),
                            side: BorderSide(
                              color: SehatKuColors.statusDangerText(ctx)
                                  .withValues(alpha: 0.4),
                            ),
                          ),
                          onPressed: () {
                            Navigator.of(ctx).pop();
                            _confirmDelete(rec);
                          },
                          icon: const Icon(Icons.delete_outline, size: 17),
                          label: const Text('Hapus'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _vitalPill(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SehatKuColors.surfaceSubtle(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SehatKuColors.borderColor(context)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: SehatKuColors.accentText(context)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: SehatKuColors.textSecondary(context),
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SehatKuTextStyles.tabular(
                    TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: SehatKuColors.textPrimary(context),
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

  Widget _detailSectionBox(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String body,
    required Color bg,
    required Color border,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: SehatKuColors.accentText(context)),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: SehatKuColors.textSecondary(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.45,
              color: SehatKuColors.textPrimary(context),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClinicDataProvider>();
    final allRecords = provider.medicalRecords;
    final filtered = _filterRecords(allRecords);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPad = SehatKuResponsive.horizontalPadding(screenWidth);
    final isWide = screenWidth >= SehatKuResponsive.tabletBreakpoint;

    final uniquePoliCount = allRecords.map((e) => e.poli).toSet().length;
    final nextControl = allRecords.isNotEmpty
        ? allRecords.first.nextControlDate
        : '-';

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('fab_add_medical_record'),
        backgroundColor: SehatKuColors.isDark(context)
            ? SehatKuColors.primaryDarkAccent
            : SehatKuColors.primary,
        foregroundColor: SehatKuColors.isDark(context)
            ? SehatKuColors.darkBackground
            : Colors.white,
        onPressed: () => _showRecordFormDialog(),
        icon: const Icon(Icons.note_add_outlined),
        label: const Text('Tambah Catatan'),
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              horizontalPad,
              16,
              horizontalPad,
              96,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Row(
                  children: [
                    Expanded(
                      child: _summaryStatCard(
                        context,
                        title: 'Total Kunjungan',
                        value: '${allRecords.length}',
                        icon: Icons.folder_shared_outlined,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _summaryStatCard(
                        context,
                        title: 'Poli Dikunjungi',
                        value: '$uniquePoliCount Poli',
                        icon: Icons.local_hospital_outlined,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _summaryStatCard(
                        context,
                        title: 'Kontrol Terdekat',
                        value: nextControl,
                        icon: Icons.event_repeat_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextField(
                  key: const Key('mr_search_textfield'),
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Cari diagnosis, nama dokter, atau resep obat...',
                    prefixIcon: Icon(
                      Icons.search,
                      color: SehatKuColors.accentText(context),
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.clear, size: 18),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: DummyClinicData.poliCategories.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final poli = DummyClinicData.poliCategories[index];
                      final selected = _poliFilter == poli;
                      final isDark = SehatKuColors.isDark(context);
                      return ChoiceChip(
                        label: Text(poli),
                        selected: selected,
                        labelStyle: TextStyle(
                          fontSize: 12.5,
                          color: selected
                              ? (isDark
                                    ? SehatKuColors.darkBackground
                                    : Colors.white)
                              : SehatKuColors.textPrimary(context),
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                        onSelected: (_) => setState(() => _poliFilter = poli),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                if (filtered.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        children: [
                          Icon(
                            Icons.folder_off_outlined,
                            size: 36,
                            color: SehatKuColors.textSecondary(context),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Belum ada catatan rekam medis yang sesuai filter.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: SehatKuColors.textSecondary(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (isWide)
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filtered.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          mainAxisExtent: 268,
                        ),
                    itemBuilder: (context, index) =>
                        _buildRecordCard(context, filtered[index]),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) =>
                        _buildRecordCard(context, filtered[index]),
                  ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: SehatKuColors.softAccentBg(context),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                size: 16,
                color: SehatKuColors.accentText(context),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SehatKuTextStyles.tabular(
                TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                  color: SehatKuColors.textPrimary(context),
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                color: SehatKuColors.textSecondary(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecordCard(BuildContext context, MedicalRecord rec) {
    final accent = SehatKuColors.accentText(context);
    final secondary = SehatKuColors.textSecondary(context);
    final hasPhoto =
        rec.documentPhotoPath != null && rec.documentPhotoPath!.isNotEmpty;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _showRecordDetailSheet(rec),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: SehatKuColors.statusAmberBg(context),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text(
                      rec.visitDate,
                      style: SehatKuTextStyles.tabular(
                        TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: SehatKuColors.statusAmberText(context),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      rec.poli,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: accent,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit catatan',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _showRecordFormDialog(existing: rec),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                  ),
                  IconButton(
                    tooltip: 'Hapus catatan',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _confirmDelete(rec),
                    icon: Icon(
                      Icons.delete_outline,
                      size: 18,
                      color: SehatKuColors.statusDangerText(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                rec.diagnosis,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: SehatKuColors.textPrimary(context),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Dokter: ${rec.doctorName}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: secondary,
                ),
              ),
              const SizedBox(height: 7),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1.5),
                    child: Icon(
                      Icons.medication_outlined,
                      size: 15,
                      color: accent,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Resep/Tindakan: ${rec.treatmentAndPrescription}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.38,
                        color: secondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Divider(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'TD: ${rec.bloodPressure} • BB: ${rec.bodyWeightKg} kg',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SehatKuTextStyles.tabular(
                        TextStyle(fontSize: 11.5, color: secondary),
                      ),
                    ),
                  ),
                  Text(
                    'Kontrol: ${rec.nextControlDate}',
                    style: SehatKuTextStyles.tabular(
                      TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: accent,
                      ),
                    ),
                  ),
                ],
              ),
              if (hasPhoto) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                    ),
                    onPressed: () => _showPhotoPreviewDialog(rec),
                    icon: const Icon(Icons.image_outlined, size: 15),
                    label: const Text(
                      'Lihat Foto Dokumen',
                      style: TextStyle(fontSize: 12),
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
}
