import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/async_demo_service.dart';
import '../theme/sehatku_theme.dart';

class AsyncComparisonScreen extends StatefulWidget {
  const AsyncComparisonScreen({super.key});

  @override
  State<AsyncComparisonScreen> createState() => _AsyncComparisonScreenState();
}

class _AsyncComparisonScreenState extends State<AsyncComparisonScreen> {
  final AsyncDemoService _service = AsyncDemoService();

  AsyncComparisonReport? _lastReport;
  int? _lastSyncMs;
  int? _lastAsyncSeqMs;
  int? _lastAsyncParallelMs;
  bool _isRunningEventLoop = false;

  NetworkSimScenario _selectedScenario = NetworkSimScenario.success;
  bool _isLoadingNetwork = false;
  Map<String, dynamic>? _networkResult;
  String? _networkError;

  void _runSyncDemo() {
    final report = _service.runSynchronousDemo(workDurationMs: 180);
    setState(() {
      _lastReport = report;
      _lastSyncMs = report.totalElapsedMs;
    });
  }

  Future<void> _runAsyncDemo() async {
    setState(() => _isRunningEventLoop = true);
    final report = await _service.runAsynchronousEventLoopDemo(
      taskDelayMs: 160,
    );
    if (!mounted) return;
    setState(() {
      _lastReport = report;
      _lastAsyncSeqMs = report.totalElapsedMs;
      _lastAsyncParallelMs = report.parallelElapsedMs;
      _isRunningEventLoop = false;
    });
  }

  Future<void> _runNetworkScenario() async {
    setState(() {
      _isLoadingNetwork = true;
      _networkError = null;
      _networkResult = null;
    });

    try {
      final result = await _service.simulateClinicSync(
        _selectedScenario,
        delay: const Duration(milliseconds: 450),
        timeout: const Duration(milliseconds: 220),
      );
      if (!mounted) return;
      setState(() {
        _networkResult = result;
        _isLoadingNetwork = false;
      });
    } on NetworkSimException catch (e) {
      if (!mounted) return;
      setState(() {
        _networkError = e.message;
        _isLoadingNetwork = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _networkError = 'Kesalahan tidak terduga: $e';
        _isLoadingNetwork = false;
      });
    }
  }

  Color _queueBgColor(String queue, bool isDark) {
    if (isDark) {
      return switch (queue) {
        'Sync' => const Color(0xFF451A03),
        'Microtask' => const Color(0xFF134E4A),
        'Event Queue' => const Color(0xFF0C4A6E),
        'Timer' => const Color(0xFF312E81),
        _ => const Color(0xFF1E293B),
      };
    }
    return switch (queue) {
      'Sync' => const Color(0xFFFEF3C7),
      'Microtask' => SehatKuColors.primarySoft,
      'Event Queue' => const Color(0xFFE0F2FE),
      'Timer' => const Color(0xFFE0E7FF),
      _ => const Color(0xFFF1F5F9),
    };
  }

  Color _queueTextColor(String queue, bool isDark) {
    if (isDark) {
      return switch (queue) {
        'Sync' => const Color(0xFFFDE68A),
        'Microtask' => const Color(0xFF5EEAD4),
        'Event Queue' => const Color(0xFF7DD3FC),
        'Timer' => const Color(0xFFC7D2FE),
        _ => const Color(0xFFE2E8F0),
      };
    }
    return switch (queue) {
      'Sync' => const Color(0xFF92400E),
      'Microtask' => SehatKuColors.primaryDark,
      'Event Queue' => const Color(0xFF075985),
      'Timer' => const Color(0xFF3730A3),
      _ => const Color(0xFF334155),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = SehatKuColors.isDark(context);
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPad = SehatKuResponsive.horizontalPadding(width);
    final subtleColor = SehatKuColors.textSecondary(context);
    final primaryText = SehatKuColors.textPrimary(context);
    final hasChartData =
        _lastSyncMs != null ||
        _lastAsyncSeqMs != null ||
        _lastAsyncParallelMs != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Lab Asinkron & Event Loop')),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(horizontalPad, 16, horizontalPad, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '1. Perbandingan Sinkron vs Asinkron (Event Loop)',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  'Bandingkan pemrosesan sinkron yang memblokir thread utama dengan eksekusi asinkron Dart (Microtask, Event Queue, dan Future.wait).',
                  style: TextStyle(fontSize: 13, color: subtleColor),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            SizedBox(
                              height: 44,
                              child: OutlinedButton.icon(
                                key: const Key('run_sync_demo_button'),
                                onPressed: _isRunningEventLoop
                                    ? null
                                    : _runSyncDemo,
                                icon: const Icon(Icons.pause_circle_outline),
                                label: const Text('Jalankan Sinkron'),
                              ),
                            ),
                            SizedBox(
                              height: 44,
                              child: ElevatedButton.icon(
                                key: const Key('run_async_demo_button'),
                                onPressed: _isRunningEventLoop
                                    ? null
                                    : _runAsyncDemo,
                                icon: const Icon(Icons.bolt_outlined),
                                label: Text(
                                  _isRunningEventLoop
                                      ? 'Menjalankan Event Loop...'
                                      : 'Jalankan Asinkron (Event Loop)',
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (hasChartData) ...[
                          const SizedBox(height: 16),
                          _buildDurationChart(context),
                        ],
                        const SizedBox(height: 16),
                        if (_isRunningEventLoop)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.4,
                                  ),
                                ),
                                SizedBox(width: 12),
                                Text('Menjalankan antrean Microtask & Future...'),
                              ],
                            ),
                          )
                        else if (_lastReport == null)
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: SehatKuColors.surfaceSubtle(context),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Belum ada hasil pengujian. Pilih salah satu tombol di atas untuk melihat urutan eksekusi Event Loop dan waktu proses.',
                              style: TextStyle(
                                fontSize: 13,
                                color: subtleColor,
                              ),
                            ),
                          )
                        else
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 10,
                                runSpacing: 8,
                                children: [
                                  _metricBadge(
                                    context,
                                    label: 'Mode',
                                    value: _lastReport!.modeTitle,
                                  ),
                                  _metricBadge(
                                    context,
                                    label: _lastReport!.blockedMainThread
                                        ? 'Total Blocking'
                                        : 'Await Sekuensial',
                                    value: '${_lastReport!.totalElapsedMs} ms',
                                  ),
                                  if (_lastReport!.parallelElapsedMs != null)
                                    _metricBadge(
                                      context,
                                      label: 'Future.wait Paralel',
                                      value:
                                          '${_lastReport!.parallelElapsedMs} ms',
                                    ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'Log Urutan Eksekusi:',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: primaryText,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ..._lastReport!.entries.map(
                                (entry) => Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _queueBgColor(
                                            entry.queueLabel,
                                            isDark,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Text(
                                          entry.queueLabel,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: _queueTextColor(
                                              entry.queueLabel,
                                              isDark,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          entry.detail,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            height: 1.35,
                                            color: primaryText,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '+${entry.elapsedMs} ms',
                                        style: SehatKuTextStyles.tabular(
                                          TextStyle(
                                            fontSize: 11.5,
                                            color: subtleColor,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  '2. Simulasi Future, Try-Catch, Loading & Error State',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  'Uji penanganan jaringan klinik pada tiga skenario nyata: respons sukses, batas waktu habis (timeout), dan kondisi offline.',
                  style: TextStyle(fontSize: 13, color: subtleColor),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _scenarioChip(
                              context,
                              keyName: 'scenario_success_chip',
                              label: 'Koneksi Normal',
                              scenario: NetworkSimScenario.success,
                            ),
                            _scenarioChip(
                              context,
                              keyName: 'scenario_timeout_chip',
                              label: 'Simulasi Timeout',
                              scenario: NetworkSimScenario.timeout,
                            ),
                            _scenarioChip(
                              context,
                              keyName: 'scenario_offline_chip',
                              label: 'Simulasi Offline',
                              scenario: NetworkSimScenario.offline,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          height: 46,
                          child: ElevatedButton.icon(
                            key: const Key('run_network_sim_button'),
                            onPressed: _isLoadingNetwork
                                ? null
                                : _runNetworkScenario,
                            icon: const Icon(Icons.sync_rounded),
                            label: const Text('Uji Permintaan Asinkron'),
                          ),
                        ),
                        const SizedBox(height: 14),
                        if (_isLoadingNetwork)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 14),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                  ),
                                ),
                                SizedBox(width: 12),
                                Text('Memuat data sinkronisasi klinik...'),
                              ],
                            ),
                          )
                        else if (_networkError != null)
                          Container(
                            key: const Key('network_error_state'),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: SehatKuColors.statusDangerBg(context),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: SehatKuColors.statusDangerText(context)
                                    .withValues(alpha: 0.35),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.wifi_off_rounded,
                                      size: 20,
                                      color: SehatKuColors.statusDangerText(
                                        context,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Kegagalan Koneksi Tertangani',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: SehatKuColors.statusDangerText(
                                            context,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _networkError!,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: SehatKuColors.statusDangerText(
                                      context,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                OutlinedButton.icon(
                                  onPressed: _runNetworkScenario,
                                  icon: const Icon(Icons.refresh, size: 16),
                                  label: const Text('Coba Lagi'),
                                ),
                              ],
                            ),
                          )
                        else if (_networkResult != null)
                          Container(
                            key: const Key('network_success_state'),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: SehatKuColors.statusSuccessBg(context),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: SehatKuColors.statusSuccessText(context)
                                    .withValues(alpha: 0.35),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.check_circle_outline,
                                  color: SehatKuColors.statusSuccessText(
                                    context,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    '${_networkResult!['status']}: ${_networkResult!['availableDoctors']} dokter pada ${_networkResult!['activePoli']} poli dimuat dalam ${_networkResult!['latencyMs']} ms.',
                                    style: SehatKuTextStyles.tabular(
                                      TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: SehatKuColors.statusSuccessText(
                                          context,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          Text(
                            'Pilih skenario lalu tekan "Uji Permintaan Asinkron" untuk melihat transisi loading dan error handling.',
                            style: TextStyle(fontSize: 13, color: subtleColor),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDurationChart(BuildContext context) {
    final items = <(String, int, Color)>[
      if (_lastSyncMs != null)
        (
          'Sync Blocking',
          _lastSyncMs!,
          SehatKuColors.statusAmberText(context),
        ),
      if (_lastAsyncSeqMs != null)
        (
          'Async Sekuensial',
          _lastAsyncSeqMs!,
          SehatKuColors.isDark(context)
              ? const Color(0xFF7DD3FC)
              : SehatKuColors.secondary,
        ),
      if (_lastAsyncParallelMs != null)
        (
          'Async Paralel (Future.wait)',
          _lastAsyncParallelMs!,
          SehatKuColors.isDark(context)
              ? SehatKuColors.primaryDarkAccent
              : SehatKuColors.primary,
        ),
    ];

    final maxMs = items.fold<int>(1, (acc, e) => math.max(acc, e.$2));
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return Container(
      key: const Key('async_duration_chart'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SehatKuColors.surfaceSubtle(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SehatKuColors.borderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Perbandingan Durasi Eksekusi',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: SehatKuColors.textPrimary(context),
            ),
          ),
          const SizedBox(height: 10),
          ...items.map((item) {
            final ratio = (item.$2 / maxMs).clamp(0.04, 1.0);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          item.$1,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: SehatKuColors.textPrimary(context),
                          ),
                        ),
                      ),
                      Text(
                        '${item.$2} ms',
                        style: SehatKuTextStyles.tabular(
                          TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: item.$3,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: ratio),
                      duration: disableAnimations
                          ? Duration.zero
                          : const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) => LinearProgressIndicator(
                        value: value,
                        minHeight: 8,
                        backgroundColor: SehatKuColors.borderColor(context)
                            .withValues(alpha: 0.6),
                        color: item.$3,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _scenarioChip(
    BuildContext context, {
    required String keyName,
    required String label,
    required NetworkSimScenario scenario,
  }) {
    final selected = _selectedScenario == scenario;
    final isDark = SehatKuColors.isDark(context);
    return ChoiceChip(
      key: Key(keyName),
      label: Text(label),
      selected: selected,
      labelStyle: TextStyle(
        color: selected
            ? (isDark ? SehatKuColors.darkBackground : Colors.white)
            : SehatKuColors.textPrimary(context),
        fontWeight: FontWeight.w600,
      ),
      onSelected: (_) => setState(() => _selectedScenario = scenario),
    );
  }

  Widget _metricBadge(
    BuildContext context, {
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: SehatKuColors.surfaceSubtle(context),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: SehatKuColors.borderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: SehatKuColors.textSecondary(context),
            ),
          ),
          Text(
            value,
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
    );
  }
}
