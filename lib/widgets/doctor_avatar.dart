import 'package:flutter/material.dart';

import '../models/doctor_model.dart';
import '../theme/sehatku_theme.dart';

class DoctorAvatarPalette {
  final Color bgLight;
  final Color fgLight;
  final Color bgDark;
  final Color fgDark;
  final IconData icon;

  const DoctorAvatarPalette({
    required this.bgLight,
    required this.fgLight,
    required this.bgDark,
    required this.fgDark,
    required this.icon,
  });
}

class DoctorAvatar extends StatelessWidget {
  final Doctor doctor;
  final double size;
  final bool showSpecialtyBadge;

  const DoctorAvatar({
    super.key,
    required this.doctor,
    this.size = 58,
    this.showSpecialtyBadge = true,
  });

  static String extractInitials(String fullName) {
    final cleaned = fullName
        .replaceAll(RegExp(r'\b(drg?|prof|h|hj)\.\s*', caseSensitive: false), '')
        .split(',')
        .first
        .trim();
    final parts = cleaned
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'DR';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  static DoctorAvatarPalette paletteForPoli(String poli) {
    return switch (poli) {
      'Poli Gigi & Mulut' => const DoctorAvatarPalette(
          bgLight: Color(0xFFE0F2FE),
          fgLight: Color(0xFF075985),
          bgDark: Color(0xFF103044),
          fgDark: Color(0xFF7DD3FC),
          icon: Icons.medical_information_outlined,
        ),
      'Poli Anak' => const DoctorAvatarPalette(
          bgLight: Color(0xFFFEF3C7),
          fgLight: Color(0xFF92400E),
          bgDark: Color(0xFF3A280A),
          fgDark: Color(0xFFFDE68A),
          icon: Icons.child_care_outlined,
        ),
      'Poli Penyakit Dalam' => const DoctorAvatarPalette(
          bgLight: Color(0xFFE2E8F0),
          fgLight: Color(0xFF1E293B),
          bgDark: Color(0xFF1E2B38),
          fgDark: Color(0xFFCBD5E1),
          icon: Icons.monitor_heart_outlined,
        ),
      'Poli KIA & Kandungan' => const DoctorAvatarPalette(
          bgLight: Color(0xFFFCE7F3),
          fgLight: Color(0xFF9D174D),
          bgDark: Color(0xFF3D172B),
          fgDark: Color(0xFFF9A8D4),
          icon: Icons.pregnant_woman_outlined,
        ),
      'Poli Mata & THT' => const DoctorAvatarPalette(
          bgLight: Color(0xFFE0E7FF),
          fgLight: Color(0xFF3730A3),
          bgDark: Color(0xFF1D2248),
          fgDark: Color(0xFFC7D2FE),
          icon: Icons.visibility_outlined,
        ),
      _ => const DoctorAvatarPalette(
          bgLight: Color(0xFFE1F5F2),
          fgLight: Color(0xFF08554F),
          bgDark: Color(0xFF12363A),
          fgDark: Color(0xFF5EEAD4),
          icon: Icons.medical_services_outlined,
        ),
    };
  }

  static final RegExp _localDoctorPattern = RegExp(r'^dok-(0[1-9]|1[01])$');

  /// Returns bundled local portrait path for clinic doctors with generated portraits.
  static String? localAssetForDoctor(String doctorId) {
    if (_localDoctorPattern.hasMatch(doctorId)) {
      return 'assets/images/doctors/$doctorId.png';
    }
    return null;
  }

  bool get _hasRealPhoto =>
      doctor.imageUrl.isNotEmpty &&
      !doctor.imageUrl.contains('dummyjson.com/icon/');

  @override
  Widget build(BuildContext context) {
    final isDark = SehatKuColors.isDark(context);
    final pal = paletteForPoli(doctor.poli);
    final bg = isDark ? pal.bgDark : pal.bgLight;
    final fg = isDark ? pal.fgDark : pal.fgLight;
    final radius = size * 0.24;
    final initials = extractInitials(doctor.name);
    final localAsset = localAssetForDoctor(doctor.id);

    final fallback = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: fg.withValues(alpha: isDark ? 0.22 : 0.14),
          width: 1,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          fontFamily: SehatKuTextStyles.fontFamily,
          color: fg,
          fontSize: size * 0.34,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
      ),
    );

    final Widget baseAvatar;
    if (localAsset != null) {
      baseAvatar = Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: SehatKuColors.borderColor(context),
            width: 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius - 1),
          child: Image.asset(
            localAsset,
            width: size,
            height: size,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            errorBuilder: (_, _, _) => fallback,
          ),
        ),
      );
    } else if (_hasRealPhoto) {
      baseAvatar = ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.network(
          doctor.imageUrl,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => fallback,
        ),
      );
    } else {
      baseAvatar = fallback;
    }

    if (!showSpecialtyBadge || size < 48) {
      return baseAvatar;
    }

    final badgeSize = (size * 0.34).clamp(18.0, 26.0);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          baseAvatar,
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: badgeSize,
              height: badgeSize,
              decoration: BoxDecoration(
                color: SehatKuColors.surfaceCard(context),
                shape: BoxShape.circle,
                border: Border.all(
                  color: SehatKuColors.borderColor(context),
                  width: 1.2,
                ),
              ),
              child: Icon(
                pal.icon,
                size: badgeSize * 0.56,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
