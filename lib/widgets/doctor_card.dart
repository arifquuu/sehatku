import 'package:flutter/material.dart';

import '../models/doctor_model.dart';
import '../theme/sehatku_theme.dart';
import 'doctor_avatar.dart';

class DoctorCard extends StatelessWidget {
  final Doctor doctor;
  final bool isFavorite;
  final bool compact;
  final VoidCallback onTapBooking;
  final VoidCallback onToggleFavorite;

  const DoctorCard({
    super.key,
    required this.doctor,
    required this.isFavorite,
    this.compact = false,
    required this.onTapBooking,
    required this.onToggleFavorite,
  });

  String _formatRupiah(int amount) {
    final text = amount.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      final reverseIndex = text.length - i;
      buffer.write(text[i]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) {
        buffer.write('.');
      }
    }
    return 'Rp $buffer';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = SehatKuColors.isDark(context);
    final accent = SehatKuColors.accentText(context);
    final subtle = SehatKuColors.textSecondary(context);
    final avatarSize = compact ? 50.0 : 58.0;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTapBooking,
        child: Padding(
          padding: EdgeInsets.all(compact ? 12 : 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DoctorAvatar(
                    doctor: doctor,
                    size: avatarSize,
                    showSpecialtyBadge: !compact,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2.5,
                                ),
                                decoration: BoxDecoration(
                                  color: SehatKuColors.softAccentBg(context),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  doctor.poli,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: accent,
                                  ),
                                ),
                              ),
                            ),
                            if (doctor.isFromApi) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(0xFF0C4A6E)
                                      : SehatKuColors.secondarySoft,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'API',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: isDark
                                        ? const Color(0xFF7DD3FC)
                                        : SehatKuColors.secondary,
                                  ),
                                ),
                              ),
                            ] else if (!compact) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: SehatKuColors.statusSuccessBg(context),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'BPJS',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: SehatKuColors.statusSuccessText(
                                      context,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          doctor.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontSize: compact ? 13.5 : 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${doctor.specialistTitle} • ${doctor.room}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: subtle),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: isFavorite
                        ? 'Hapus dari Dokter Favorit'
                        : 'Simpan ke Dokter Favorit',
                    visualDensity: VisualDensity.compact,
                    onPressed: onToggleFavorite,
                    icon: AnimatedScale(
                      scale: isFavorite ? 1.12 : 1.0,
                      duration: const Duration(milliseconds: 160),
                      curve: Curves.easeOutCubic,
                      child: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: isFavorite
                            ? const Color(0xFFE11D48)
                            : subtle,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
              if (!compact) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: SehatKuColors.surfaceSubtle(context),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 14,
                        color: accent,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${doctor.scheduleDays} • ${doctor.scheduleTime}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SehatKuTextStyles.tabular(
                            const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.star_rounded,
                    size: 16,
                    color: SehatKuColors.accentAmber,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '${doctor.rating}',
                    style: SehatKuTextStyles.tabular(
                      const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Kuota ${doctor.quota} • ${_formatRupiah(doctor.consultationFee)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SehatKuTextStyles.tabular(
                        TextStyle(
                          fontSize: 12,
                          color: subtle,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: onTapBooking,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      minimumSize: const Size(82, 38),
                    ),
                    child: const Text(
                      'Booking',
                      style: TextStyle(fontSize: 12.5),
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
}
