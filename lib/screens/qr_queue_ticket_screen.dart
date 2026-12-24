import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../models/booking_model.dart';
import '../providers/clinic_data_provider.dart';
import '../services/notification_service.dart';
import '../theme/sehatku_theme.dart';
import '../widgets/sehatku_brand_mark.dart';
import '../widgets/ticket_clipper.dart';

class QrQueueTicketScreen extends StatelessWidget {
  final BookingAppointment booking;

  const QrQueueTicketScreen({
    super.key,
    required this.booking,
  });

  static String buildQrPayload(
    BookingAppointment booking, {
    String rmNumber = '',
  }) {
    return jsonEncode({
      'app': 'SehatKu',
      'queue': booking.queueNumber,
      if (rmNumber.isNotEmpty) 'rm': rmNumber,
      'patient': booking.patientName,
      'nik': booking.patientNik,
      'doctor': booking.doctorName,
      'poli': booking.poli,
      'room': booking.room,
      'date': booking.visitDate,
      'session': booking.sessionTime,
      'payment': booking.paymentType,
      'status': booking.status,
    });
  }

  @override
  Widget build(BuildContext context) {
    final rmNumber = context.select<ClinicDataProvider, String>(
      (p) => p.patientProfile['rmNumber'] ?? '',
    );
    final payload = buildQrPayload(booking, rmNumber: rmNumber);
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPad = SehatKuResponsive.horizontalPadding(width);
    final secondaryColor = SehatKuColors.textSecondary(context);
    final primaryColor = SehatKuColors.textPrimary(context);
    final accentColor = SehatKuColors.accentText(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Tiket QR Antrean Klinik')),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(horizontalPad, 20, horizontalPad, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClinicTicketCard(
                  headerColor: SehatKuColors.primaryDark,
                  header: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Flexible(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SehatKuBrandMark(size: 22),
                                  SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      'SehatKu Klinik',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                booking.status,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'NOMOR ANTREAN',
                          style: TextStyle(
                            color: Color(0xFFCCFBF1),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.9,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Text(
                                booking.queueNumber,
                                key: const Key('qr_queue_number_text'),
                                style: SehatKuTextStyles.tabular(
                                  const TextStyle(
                                    color: Colors.white,
                                    fontSize: 38,
                                    height: 1.05,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  booking.poli,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  booking.room,
                                  style: const TextStyle(
                                    color: Color(0xFFCCFBF1),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  body: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
                    child: Column(
                      children: [
                        // White quiet zone keeps QR scannable in dark mode.
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: const Color(0xFFD9E4E3),
                            ),
                          ),
                          child: QrImageView(
                            key: const Key('qr_queue_image'),
                            data: payload,
                            version: QrVersions.auto,
                            size: 204,
                            backgroundColor: Colors.white,
                            eyeStyle: const QrEyeStyle(
                              eyeShape: QrEyeShape.square,
                              color: Color(0xFF0B1F22),
                            ),
                            dataModuleStyle: const QrDataModuleStyle(
                              dataModuleShape: QrDataModuleShape.square,
                              color: Color(0xFF0B1F22),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Tunjukkan kode QR ini di meja registrasi klinik untuk check-in otomatis tanpa antre ulang.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.42,
                            color: secondaryColor,
                          ),
                        ),
                        const Divider(height: 26),
                        _detailRow(
                          'Pasien',
                          booking.patientName,
                          secondaryColor,
                          primaryColor,
                        ),
                        if (rmNumber.isNotEmpty)
                          _detailRow(
                            'No. Rekam Medis',
                            rmNumber,
                            secondaryColor,
                            primaryColor,
                            tabular: true,
                          ),
                        _detailRow(
                          'NIK',
                          booking.patientNik,
                          secondaryColor,
                          primaryColor,
                          tabular: true,
                        ),
                        _detailRow(
                          'Dokter',
                          booking.doctorName,
                          secondaryColor,
                          primaryColor,
                        ),
                        _detailRow(
                          'Tanggal & Sesi',
                          '${booking.visitDate}, ${booking.sessionTime}',
                          secondaryColor,
                          primaryColor,
                          tabular: true,
                        ),
                        _detailRow(
                          'Penjamin',
                          booking.paymentType,
                          secondaryColor,
                          primaryColor,
                        ),
                        _detailRow(
                          'Keluhan',
                          booking.complaint,
                          secondaryColor,
                          primaryColor,
                          bottomPadding: 0,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: SehatKuColors.softAccentBg(context),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: accentColor.withValues(alpha: 0.22),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline, size: 18, color: accentColor),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Datang 15 menit sebelum sesi praktik dimulai dan siapkan kartu identitas asli untuk verifikasi cepat.',
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.4,
                            fontWeight: FontWeight.w500,
                            color: primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 46,
                        child: OutlinedButton.icon(
                          key: const Key('qr_copy_button'),
                          onPressed: () async {
                            await Clipboard.setData(
                              ClipboardData(
                                text:
                                    'Tiket Antrean ${booking.queueNumber} - ${booking.doctorName} (${booking.poli}, ${booking.visitDate} ${booking.sessionTime})',
                              ),
                            );
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Kode antrean disalin ke clipboard.',
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.copy_outlined, size: 18),
                          label: const Text('Salin Kode'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SizedBox(
                        height: 46,
                        child: ElevatedButton.icon(
                          key: const Key('qr_notify_button'),
                          onPressed: () async {
                            final result = await NotificationService.instance
                                .showBookingNotification(booking);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(result.message)),
                            );
                          },
                          icon: const Icon(
                            Icons.notifications_active_outlined,
                            size: 18,
                          ),
                          label: const Text('Ingatkan'),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _detailRow(
    String label,
    String value,
    Color labelColor,
    Color valueColor, {
    bool tabular = false,
    double bottomPadding = 9,
  }) {
    final baseStyle = TextStyle(
      fontSize: 12.5,
      fontWeight: FontWeight.w700,
      color: valueColor,
    );
    return Padding(
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                color: labelColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: tabular ? SehatKuTextStyles.tabular(baseStyle) : baseStyle,
            ),
          ),
        ],
      ),
    );
  }
}
