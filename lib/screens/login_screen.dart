import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/clinic_data_provider.dart';
import '../routing/app_router.dart';
import '../theme/sehatku_theme.dart';
import '../widgets/sehatku_brand_mark.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final clinic = context.read<ClinicDataProvider>();

    final success = await auth.login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;
    if (success && auth.currentUser != null) {
      await clinic.applyAuthenticatedUser(auth.currentUser!);
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRouter.home,
        (_) => false,
      );
    }
  }

  Future<void> _handleOfflineDemo() async {
    final auth = context.read<AuthProvider>();
    final clinic = context.read<ClinicDataProvider>();
    await auth.enterOfflineDemoSession();
    if (auth.currentUser != null) {
      await clinic.applyAuthenticatedUser(auth.currentUser!);
    }
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRouter.home,
      (_) => false,
    );
  }

  Future<void> _showServerConfigDialog() async {
    final auth = context.read<AuthProvider>();
    final urlCtrl = TextEditingController(text: auth.serverBaseUrl);
    String? testStatus;
    bool isSuccess = false;
    bool isTesting = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Pengaturan Server Auth MySQL'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Masukkan alamat backend PHP yang terhubung ke database sehatku_db. Gunakan 10.0.2.2:8080 untuk emulator Android atau 127.0.0.1:8080 di Web/Desktop.',
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: urlCtrl,
                  decoration: const InputDecoration(
                    labelText: 'URL Server Backend',
                    hintText: 'http://127.0.0.1:8080',
                    prefixIcon: Icon(Icons.dns_outlined),
                  ),
                ),
                if (testStatus != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isSuccess
                          ? SehatKuColors.statusSuccessBg(ctx)
                          : (isTesting
                              ? SehatKuColors.surfaceSubtle(ctx)
                              : SehatKuColors.statusDangerBg(ctx)),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isTesting
                              ? Icons.hourglass_top_rounded
                              : (isSuccess
                                  ? Icons.check_circle_outline
                                  : Icons.error_outline),
                          size: 16,
                          color: isSuccess
                              ? SehatKuColors.statusSuccessText(ctx)
                              : (isTesting
                                  ? SehatKuColors.textSecondary(ctx)
                                  : SehatKuColors.statusDangerText(ctx)),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            testStatus!,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: isSuccess
                                  ? SehatKuColors.statusSuccessText(ctx)
                                  : (isTesting
                                      ? SehatKuColors.textSecondary(ctx)
                                      : SehatKuColors.statusDangerText(ctx)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isTesting
                  ? null
                  : () async {
                      setDialogState(() {
                        isTesting = true;
                        isSuccess = false;
                        testStatus = 'Memeriksa koneksi...';
                      });
                      await auth.updateServerBaseUrl(urlCtrl.text);
                      final ok = await auth.checkBackendConnection();
                      if (!ctx.mounted) return;
                      setDialogState(() {
                        isTesting = false;
                        isSuccess = ok;
                        testStatus = ok
                            ? 'Terhubung ke backend PHP dan MySQL sehatku_db.'
                            : 'Gagal terhubung. Pastikan server PHP dan MySQL aktif.';
                      });
                    },
              child: const Text('Uji Koneksi'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Tutup'),
            ),
            ElevatedButton(
              onPressed: () async {
                await auth.updateServerBaseUrl(urlCtrl.text);
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    urlCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final useSplit = width >= 860.0;
    final isDarkMode = context.select<ClinicDataProvider, bool>(
      (c) => c.isDarkMode,
    );

    final themeToggle = IconButton(
      tooltip: isDarkMode ? 'Mode Terang' : 'Mode Gelap',
      onPressed: () =>
          context.read<ClinicDataProvider>().toggleDarkMode(!isDarkMode),
      icon: Icon(
        isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
      ),
    );

    if (useSplit) {
      return Scaffold(
        body: Row(
          children: [
            Expanded(
              flex: 11,
              child: _buildBrandPanel(context),
            ),
            Expanded(
              flex: 12,
              child: SafeArea(
                child: Stack(
                  children: [
                    Positioned(top: 16, right: 20, child: themeToggle),
                    Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 36,
                          vertical: 28,
                        ),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 440),
                          child: _buildLoginFormColumn(
                            context,
                            showHeaderBrand: false,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: _buildLoginFormColumn(
                context,
                showHeaderBrand: true,
                themeToggle: themeToggle,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBrandPanel(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: SehatKuColors.primaryDark,
        gradient: LinearGradient(
          colors: [Color(0xFF06403C), Color(0xFF0B6E66)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.28,
              child: Image.asset(
                'assets/images/clinic_hero.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(48, 44, 48, 44),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      SehatKuBrandMark(
                        size: 46,
                        backgroundColor: Color(0xFF0D9488),
                        showBorder: true,
                      ),
                      SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SehatKu Klinik',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                          Text(
                            'Portal Pasien Pratama',
                            style: TextStyle(
                              color: Color(0xFFCCFBF1),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Antrean poli dan catatan medis dalam satu aplikasi.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                          height: 1.18,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Ambil nomor antrean dari rumah, simpan tiket QR untuk check-in di meja registrasi, dan akses riwayat pemeriksaan kapan saja tanpa bergantung pada sinyal.',
                        style: TextStyle(
                          color: Color(0xFFE0F2F1),
                          fontSize: 14.5,
                          height: 1.55,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: const [
                          _BrandHighlightPill(label: '12 Dokter • 6 Poli'),
                          _BrandHighlightPill(label: 'QR Check-in'),
                          _BrandHighlightPill(label: 'Offline SQLite'),
                        ],
                      ),
                      const SizedBox(height: 22),
                      _brandFeatureRow(
                        icon: Icons.calendar_month_outlined,
                        title: '12 Dokter Lintas 6 Poliklinik',
                        subtitle:
                            'Poli Umum, Gigi, Anak, KIA, Penyakit Dalam, serta Mata & THT.',
                      ),
                      const SizedBox(height: 16),
                      _brandFeatureRow(
                        icon: Icons.qr_code_2_rounded,
                        title: 'Tiket QR Antrean Siap Pindai',
                        subtitle:
                            'Nomor antrean otomatis dengan pengingat jadwal kontrol lokal.',
                      ),
                      const SizedBox(height: 16),
                      _brandFeatureRow(
                        icon: Icons.folder_shared_outlined,
                        title: 'Rekam Medis Offline-First',
                        subtitle:
                            'Diagnosis, tanda vital, resep obat, dan foto dokumen tersimpan lokal.',
                      ),
                    ],
                  ),
                  const Text(
                    'Kelompok 4 - Sistem Informasi FMIPA Universitas Tanjungpura',
                    style: TextStyle(
                      color: Color(0xFFB2DFDB),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _brandFeatureRow({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Color(0xFFCCFBF1),
                  fontSize: 12.5,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLoginFormColumn(
    BuildContext context, {
    required bool showHeaderBrand,
    Widget? themeToggle,
  }) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();
    final subtleTextColor = SehatKuColors.textSecondary(context);
    final linkColor = SehatKuColors.accentText(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showHeaderBrand) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF06403C), Color(0xFF0B6E66)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Row(
                    children: [
                      SehatKuBrandMark(
                        size: 42,
                        backgroundColor: Color(0xFF0D9488),
                        showBorder: true,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SehatKu Klinik',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.2,
                              ),
                            ),
                            Text(
                              'Pendaftaran dan Rekam Medis',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Color(0xFFCCFBF1),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (themeToggle != null)
                  IconTheme(
                    data: const IconThemeData(color: Colors.white),
                    child: themeToggle,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Masuk Akun Pasien',
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Masuk dengan akun MySQL klinik untuk mengambil antrean poli dan membuka catatan rekam medis.',
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.48,
                      color: subtleTextColor,
                    ),
                  ),
                  const SizedBox(height: 22),
                  if (auth.errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: SehatKuColors.statusDangerBg(context),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: SehatKuColors.statusDangerText(
                            context,
                          ).withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 18,
                            color: SehatKuColors.statusDangerText(context),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              auth.errorMessage!,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: SehatKuColors.statusDangerText(context),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  TextFormField(
                    key: const Key('login_email_field'),
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => auth.clearError(),
                    decoration: const InputDecoration(
                      labelText: 'Email Pasien',
                      hintText: 'nama@email.com',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (val) {
                      final text = (val ?? '').trim();
                      if (text.isEmpty || !text.contains('@')) {
                        return 'Masukkan alamat email yang valid';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    key: const Key('login_password_field'),
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => auth.clearError(),
                    onFieldSubmitted: (_) => _handleLogin(),
                    decoration: InputDecoration(
                      labelText: 'Kata Sandi',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        tooltip: _obscurePassword
                            ? 'Tampilkan kata sandi'
                            : 'Sembunyikan kata sandi',
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                    validator: (val) {
                      if (val == null || val.length < 6) {
                        return 'Kata sandi minimal 6 karakter';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      key: const Key('login_submit_button'),
                      onPressed: auth.isLoading ? null : _handleLogin,
                      child: auth.isLoading
                          ? const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(width: 10),
                                Text('Memverifikasi akun...'),
                              ],
                            )
                          : const Text('Masuk ke SehatKu'),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Belum punya akun pasien?',
                        style: TextStyle(
                          fontSize: 13,
                          color: subtleTextColor,
                        ),
                      ),
                      TextButton(
                        key: const Key('goto_register_button'),
                        onPressed: auth.isLoading
                            ? null
                            : () {
                                auth.clearError();
                                Navigator.pushNamed(
                                  context,
                                  AppRouter.register,
                                );
                              },
                        child: Text(
                          'Daftar Sekarang',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: linkColor,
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
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: SehatKuColors.surfaceSubtle(context),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.dns_outlined,
                        size: 18,
                        color: SehatKuColors.accentText(context),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Server Auth MySQL',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            auth.serverBaseUrl,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SehatKuTextStyles.tabular(
                              TextStyle(
                                fontSize: 12,
                                color: subtleTextColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _showServerConfigDialog,
                      icon: const Icon(Icons.tune, size: 16),
                      label: const Text('Atur Server'),
                    ),
                  ],
                ),
                const Divider(height: 20),
                SizedBox(
                  height: 44,
                  child: OutlinedButton.icon(
                    key: const Key('login_offline_demo_button'),
                    onPressed: auth.isLoading ? null : _handleOfflineDemo,
                    icon: const Icon(Icons.offline_bolt_outlined, size: 18),
                    label: const Text(
                      'Masuk Mode Demo Lokal (Tanpa Server)',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BrandHighlightPill extends StatelessWidget {
  final String label;

  const _BrandHighlightPill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.24),
          width: 1,
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.1,
        ),
      ),
    );
  }
}
