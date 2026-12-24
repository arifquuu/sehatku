import 'package:flutter/material.dart';

import '../models/doctor_model.dart';
import '../theme/sehatku_theme.dart';
import 'doctor_avatar.dart';

class DoctorCard extends StatefulWidget {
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

  @override
  State<DoctorCard> createState() => _DoctorCardState();
}

class _DoctorCardState extends State<DoctorCard> {
  bool _hovered = false;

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
    final doctor = widget.doctor;
    final isFavorite = widget.isFavorite;
    final compact = widget.compact;
    final theme = Theme.of(context);
    final isDark = SehatKuColors.isDark(context);
    final accent = SehatKuColors.accentText(context);
    final subtle = SehatKuColors.textSecondary(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final avatarSize = compact ? 50.0 : 60.0;
    final baseBorder = SehatKuColors.borderColor(context);
    final hoverBorder = isDark
        ? SehatKuColors.primaryDarkAccent.withValues(alpha: 0.55)
        : SehatKuColors.primary.withValues(alpha: 0.45);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: disableAnimations
            ? Duration.zero
            : const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: SehatKuColors.surfaceCard(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _hovered ? hoverBorder : baseBorder,
            width: 1,
          ),
          boxShadow: _hovered
              ? [
                  BoxShadow(
                    color: (isDark ? Colors.black : SehatKuColors.primaryDark)
                        .withValues(alpha: isDark ? 0.34 : 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : const [],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(15),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTapBooking,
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
                                      horizontal: 9,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: SehatKuColors.softAccentBg(
                                        context,
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      doctor.poli,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.1,
                                        color: accent,
                                      ),
                                    ),
                                  ),
                                ),
                                if (doctor.isFromApi) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6.5,
                                      vertical: 2.5,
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
                                        letterSpacing: 0.2,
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
                                      horizontal: 6.5,
                                      vertical: 2.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: SehatKuColors.statusSuccessBg(
                                        context,
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      'BPJS',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.2,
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
                        onPressed: widget.onToggleFavorite,
                        icon: AnimatedScale(
                          scale: isFavorite ? 1.12 : 1.0,
                          duration: disableAnimations
                              ? Duration.zero
                              : const Duration(milliseconds: 160),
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
                        onPressed: widget.onTapBooking,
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
        ),
      ),
    );
  }
}
