import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';
import 'package:sehatku/data/dummy_clinic_data.dart';
import 'package:sehatku/main.dart';
import 'package:sehatku/models/user_model.dart';
import 'package:sehatku/providers/clinic_data_provider.dart';
import 'package:sehatku/screens/booking_detail_screen.dart';
import 'package:sehatku/screens/doctor_schedule_screen.dart';
import 'package:sehatku/screens/medical_record_screen.dart';
import 'package:sehatku/services/api_service.dart';
import 'package:sehatku/services/database_helper.dart';
import 'package:sehatku/services/local_storage_service.dart';
import 'package:sehatku/theme/sehatku_theme.dart';
import 'package:sehatku/widgets/doctor_avatar.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('sehatku_v2_test_');
    SharedPreferences.setMockInitialValues({});
    DatabaseHelper.instance.configureTestDatabasePath(
      p.join(tempDir.path, 'test_sehatku_v2.db'),
    );
  });

  tearDown(() async {
    await DatabaseHelper.instance.closeDatabase();
    await Hive.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Future<ClinicDataProvider> createSeededProvider(WidgetTester tester) async {
    late ClinicDataProvider provider;
    await tester.runAsync(() async {
      final localStorage = LocalStorageService();
      await localStorage.init(inMemory: true);

      final mockApi = ApiService(
        client: MockClient(
          (_) async => http.Response('{"users":[],"posts":[]}', 200),
        ),
      );
      provider = ClinicDataProvider(
        apiService: mockApi,
        databaseHelper: DatabaseHelper.instance,
        localStorageService: localStorage,
      );
      await provider.initializeAll(fetchNetworkOnStart: false);
    });
    return provider;
  }

  Widget wrapApp(ClinicDataProvider provider) =>
      ChangeNotifierProvider<ClinicDataProvider>.value(
        value: provider,
        child: const SehatKuApp(),
      );

  test('DoctorAvatar.extractInitials mengekstrak inisial klinis dengan benar', () {
    expect(DoctorAvatar.extractInitials('dr. Andi Pratama, M.Kes'), 'AP');
    expect(DoctorAvatar.extractInitials('drg. Budi Santoso, Sp.KG'), 'BS');
    expect(DoctorAvatar.extractInitials('Prof. dr. Citra Dewi, Sp.A'), 'CD');
    expect(DoctorAvatar.extractInitials('H. Fauzan'), 'FA');
  });

  testWidgets('Shell adaptif: NavigationRail >= 1100px, BottomNavigationBar < 1100px', (tester) async {
    final provider = await createSeededProvider(tester);

    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());
    addTearDown(() => tester.view.resetDevicePixelRatio());

    await tester.pumpWidget(wrapApp(provider));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsNothing);

    tester.view.physicalSize = const Size(1024, 768);
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byType(BottomNavigationBar), findsOneWidget);

    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byType(BottomNavigationBar), findsOneWidget);
  });

  testWidgets('Tap kartu rekam medis membuka detail bottom sheet dengan gejala & catatan', (tester) async {
    final provider = await createSeededProvider(tester);
    expect(provider.medicalRecords, isNotEmpty);
    final first = provider.medicalRecords.first;

    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());
    addTearDown(() => tester.view.resetDevicePixelRatio());

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(
          theme: SehatKuTheme.lightTheme,
          home: const MedicalRecordScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(first.diagnosis).first);
    await tester.pumpAndSettle();

    expect(find.text('Keluhan & Gejala'), findsOneWidget);
    expect(find.text(first.symptoms), findsOneWidget);
    if (first.notes.trim().isNotEmpty) {
      expect(find.text('Catatan Dokter'), findsOneWidget);
      expect(find.text(first.notes), findsOneWidget);
    }
    expect(find.byKey(const Key('mr_sheet_remind_button')), findsOneWidget);
  });

  testWidgets('Jadwal Dokter mendukung sorting, filter Favorit Saja, dan filter status antrean', (tester) async {
    final provider = await createSeededProvider(tester);
    await tester.runAsync(() async {
      await provider.toggleFavoriteDoctor(DummyClinicData.localDoctors.last.id);
    });

    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());
    addTearDown(() => tester.view.resetDevicePixelRatio());

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(
          theme: SehatKuTheme.lightTheme,
          home: Scaffold(
            body: DoctorScheduleScreen(onOpenBooking: (_) {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('doctor_sort_menu_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tarif Terendah').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('active_sort_chip')), findsOneWidget);

    await tester.tap(find.byKey(const Key('schedule_favorites_only_chip')));
    await tester.pumpAndSettle();
    expect(
      find.text('Daftar Dokter (${provider.favoriteDoctorIds.length})'),
      findsOneWidget,
    );

    await tester.tap(find.textContaining('Antrean Saya'));
    await tester.pumpAndSettle();

    expect(find.text('Semua'), findsWidgets);
    expect(find.text('Terjadwal'), findsWidgets);
    final cancelledChip = find.byKey(const Key('booking_status_filter_Dibatalkan'));
    await tester.scrollUntilVisible(
      cancelledChip,
      120,
      scrollable: find.descendant(
        of: find.byType(ListView).last,
        matching: find.byType(Scrollable),
      ).first,
    );
    await tester.pumpAndSettle();
    expect(cancelledChip, findsOneWidget);

    await tester.tap(cancelledChip);
    await tester.pumpAndSettle();
  });

  testWidgets('BookingDetailScreen menampilkan 7-day quick date strip yang memperbarui tanggal', (tester) async {
    final provider = await createSeededProvider(tester);
    final doctor = DummyClinicData.localDoctors.first;
    final targetDate = DateTime.now().add(const Duration(days: 3));
    const fullMonths = [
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
    final expectedFormatted =
        '${targetDate.day.toString().padLeft(2, '0')} ${fullMonths[targetDate.month - 1]} ${targetDate.year}';

    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());
    addTearDown(() => tester.view.resetDevicePixelRatio());

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(
          theme: SehatKuTheme.lightTheme,
          home: BookingDetailScreen(doctor: doctor),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final chip3 = find.byKey(const Key('quick_date_chip_3'));
    await tester.ensureVisible(chip3);
    await tester.tap(chip3);
    await tester.pumpAndSettle();

    expect(find.text(expectedFormatted), findsOneWidget);
  });

  testWidgets('Tidak ada overflow di 375px, 390px, 1024px, dan 1280px (Light & Dark)', (tester) async {
    final provider = await createSeededProvider(tester);
    const viewports = [
      Size(375, 812),
      Size(390, 844),
      Size(1024, 768),
      Size(1280, 800),
    ];

    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());
    addTearDown(() => tester.view.resetDevicePixelRatio());

    for (final dark in [false, true]) {
      await tester.runAsync(() async {
        await provider.toggleDarkMode(dark);
      });
      for (final size in viewports) {
        tester.view.physicalSize = size;
        await tester.pumpWidget(wrapApp(provider));
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'Overflow pada ${size.width}x${size.height} dark=$dark',
        );
      }
    }
  });

  test('DoctorAvatar.localAssetForDoctor memetakan potret lokal dan fallback monogram', () {
    expect(
      DoctorAvatar.localAssetForDoctor('dok-01'),
      'assets/images/doctors/dok-01.png',
    );
    expect(
      DoctorAvatar.localAssetForDoctor('dok-11'),
      'assets/images/doctors/dok-11.png',
    );
    expect(DoctorAvatar.localAssetForDoctor('dok-12'), isNull);
    expect(DoctorAvatar.localAssetForDoctor('api-42'), isNull);
  });

  testWidgets('applyAuthenticatedUser menyinkronkan nama & NIK tiket antrean seed A-012', (tester) async {
    final provider = await createSeededProvider(tester);
    final demoUser = AppUser(
      id: 99,
      rmNumber: 'RM-2026-0101',
      nik: '6171031504040001',
      fullName: 'M. Arifqu Wa Liin',
      email: 'arif@sehatku.id',
      phone: '081255014401',
      bloodType: 'O+',
      allergies: 'Tidak ada alergi obat',
      bpjsNumber: '0001849201101',
      role: 'pasien',
    );

    await tester.runAsync(() async {
      await provider.applyAuthenticatedUser(demoUser);
    });

    final seed = provider.bookings.firstWhere((b) => b.queueNumber == 'A-012');
    expect(seed.patientName, 'M. Arifqu Wa Liin');
    expect(seed.patientNik, '6171031504040001');
  });
}
