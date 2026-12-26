import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../models/klinik_models.dart';
import '../../state/klinik_controller.dart';
import '../../widgets/sehati_motion.dart';
import '../../widgets/sehati_widgets.dart';

/// P07 (Pasien) & A01 (Admin) · Masuk persis Figma (`Pasien / 07 / Masuk`).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.controller});

  final KlinikController controller;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  UserRole _role = UserRole.pasien;
  bool _obscure = true;
  bool _submitting = false;
  String? _errorText;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _errorText = null);
    if (!_formKey.currentState!.validate()) {
      setState(() {
        _errorText = 'Data belum lengkap. Periksa isian wajib sebelum masuk.';
      });
      return;
    }

    setState(() => _submitting = true);
    final result = await widget.controller.login(
      email: _emailCtrl.text,
      password: _passCtrl.text,
      expectedRole: _role,
    );
    if (!mounted) return;
    setState(() => _submitting = false);

    if (!result.isOk) {
      setState(() => _errorText = result.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdminMode = _role == UserRole.admin;
    return Scaffold(
      backgroundColor: SehatiColors.ivory,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: SehatiTheme.maxAuthWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Logo & wordmark tersemat rapi di bagian PALING ATAS (tidak melayang di tengah)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                  child: Row(
                    children: [
                      const Expanded(
                        child: SehatiWordmark(iconSize: 34, fontSize: 19),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: SehatiColors.softMint,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SehatiPulseDot(
                              color: SehatiColors.leafGreen,
                              size: 6,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'Buka hari ini',
                              style: SehatiTheme.caption.copyWith(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: SehatiColors.leafGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Area konten atas mengisi ruang proporsional + kartu form rapi di bawah
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight - 26,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Banner visual klinik modern di atas
                              SehatiFadeSlide(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: Stack(
                                    children: [
                                      SizedBox(
                                        height: 152,
                                        width: double.infinity,
                                        child: Image.asset(
                                          'assets/images/klinik_eksterior_color.jpg',
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      Positioned.fill(
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                                SehatiColors.forestInk
                                                    .withValues(alpha: 0.08),
                                                SehatiColors.forestInk
                                                    .withValues(alpha: 0.72),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        left: 16,
                                        right: 16,
                                        bottom: 14,
                                        child: AnimatedSwitcher(
                                          duration:
                                              const Duration(milliseconds: 180),
                                          child: Column(
                                            key: ValueKey('hero-$_role'),
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                isAdminMode
                                                    ? 'PORTAL PENGELOLA'
                                                    : 'LAYANAN KELUARGA',
                                                style: SehatiTheme.eyebrow
                                                    .copyWith(
                                                  color: SehatiColors.softMint,
                                                  fontSize: 10.5,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                isAdminMode
                                                    ? 'Kelola klinik lebih cepat.'
                                                    : 'Sehat lebih mudah & tenang.',
                                                style: SehatiTheme.sectionTitle
                                                    .copyWith(
                                                  color: SehatiColors.warmWhite,
                                                  fontSize: 19,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),

                              // Form login rapi menempel ke bagian bawah layar
                              Container(
                                decoration: sehatiCardDecoration(
                                  color: SehatiColors.warmWhite,
                                  borderColor: SehatiColors.cardBorder,
                                  radius: 24,
                                ),
                                padding: const EdgeInsets.all(20),
                                child: Form(
                                  key: _formKey,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Text(
                                        isAdminMode
                                            ? 'Masuk akun Admin'
                                            : 'Selamat datang kembali',
                                        style: SehatiTheme.pageTitle
                                            .copyWith(fontSize: 21),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        isAdminMode
                                            ? 'Masuk untuk memantau antrean dan layanan.'
                                            : 'Masuk untuk reservasi, antrean, dan rekam medis.',
                                        style: SehatiTheme.caption,
                                      ),
                                      const SizedBox(height: 14),

                                      // Segmented switcher Pasien | Admin modern
                                      Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: SehatiColors.ivory,
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border: Border.all(
                                              color: SehatiColors.cardBorder),
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: _RolePillButton(
                                                label: 'Pasien',
                                                selected: !isAdminMode,
                                                onTap: () => setState(() {
                                                  _role = UserRole.pasien;
                                                  _errorText = null;
                                                }),
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: _RolePillButton(
                                                label: 'Admin',
                                                selected: isAdminMode,
                                                onTap: () => setState(() {
                                                  _role = UserRole.admin;
                                                  _errorText = null;
                                                }),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 14),

                                      if (_errorText != null) ...[
                                        InfoBanner(
                                          icon: Icons.error_outline_rounded,
                                          text: _errorText!,
                                          foreground: SehatiColors.errorFg,
                                          background: SehatiColors.errorBg,
                                        ),
                                        const SizedBox(height: 12),
                                      ],

                                      SehatiFormField(
                                        label: 'Alamat surel',
                                        child: TextFormField(
                                          controller: _emailCtrl,
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          textInputAction: TextInputAction.next,
                                          decoration: const InputDecoration(
                                            hintText: 'Masukkan alamat surel',
                                            prefixIcon: Icon(
                                                Icons.email_outlined,
                                                size: 20),
                                          ),
                                          validator: (v) {
                                            final t = v?.trim() ?? '';
                                            if (t.isEmpty) {
                                              return 'Alamat surel wajib diisi';
                                            }
                                            if (!t.contains('@') ||
                                                !t.contains('.')) {
                                              return 'Format surel belum valid';
                                            }
                                            return null;
                                          },
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      SehatiFormField(
                                        label: 'Kata sandi',
                                        child: TextFormField(
                                          controller: _passCtrl,
                                          obscureText: _obscure,
                                          textInputAction: TextInputAction.done,
                                          onFieldSubmitted: (_) => _submit(),
                                          decoration: InputDecoration(
                                            hintText: 'Masukkan kata sandi',
                                            prefixIcon: const Icon(
                                                Icons.lock_outline,
                                                size: 20),
                                            suffixIcon: IconButton(
                                              tooltip: _obscure
                                                  ? 'Tampilkan sandi'
                                                  : 'Sembunyikan sandi',
                                              icon: Icon(
                                                _obscure
                                                    ? Icons.visibility_outlined
                                                    : Icons
                                                        .visibility_off_outlined,
                                                size: 20,
                                              ),
                                              onPressed: () => setState(
                                                  () => _obscure = !_obscure),
                                            ),
                                          ),
                                          validator: (v) {
                                            if (v == null || v.isEmpty) {
                                              return 'Kata sandi wajib diisi';
                                            }
                                            if (v.length < 6) {
                                              return 'Kata sandi minimal 6 karakter';
                                            }
                                            return null;
                                          },
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: TextButton(
                                          onPressed: () {
                                            if (isAdminMode) {
                                              showSehatiSnackBar(
                                                context,
                                                'Silakan hubungi pengelola Klinik Sehati untuk bantuan akses admin.',
                                              );
                                            } else {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      ForgotPasswordScreen(
                                                    controller:
                                                        widget.controller,
                                                  ),
                                                ),
                                              );
                                            }
                                          },
                                          child: Text(
                                            isAdminMode
                                                ? 'Bantuan akses admin'
                                                : 'Lupa kata sandi?',
                                            style: SehatiTheme.label.copyWith(
                                              fontSize: 13,
                                              color: SehatiColors.leafGreen,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      SizedBox(
                                        height: 52,
                                        child: FilledButton(
                                          onPressed:
                                              _submitting ? null : _submit,
                                          child: Text(_submitting
                                              ? 'Memproses...'
                                              : 'Masuk'),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      if (!isAdminMode)
                                        Wrap(
                                          alignment: WrapAlignment.center,
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          spacing: 4,
                                          children: [
                                            Text(
                                              'Belum punya akun?',
                                              style: SehatiTheme.caption
                                                  .copyWith(fontSize: 13),
                                            ),
                                            TextButton(
                                              style: TextButton.styleFrom(
                                                minimumSize: const Size(0, 32),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 6),
                                              ),
                                              onPressed: () {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        RegisterPasienScreen(
                                                      controller:
                                                          widget.controller,
                                                    ),
                                                  ),
                                                );
                                              },
                                              child: Text(
                                                'Daftar pasien',
                                                style:
                                                    SehatiTheme.label.copyWith(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w700,
                                                  color: SehatiColors.leafGreen,
                                                ),
                                              ),
                                            ),
                                          ],
                                        )
                                      else
                                        const InfoBanner(
                                          icon: Icons
                                              .admin_panel_settings_outlined,
                                          text:
                                              'Akun admin dikelola oleh pihak Klinik Sehati.',
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RolePillButton extends StatelessWidget {
  const _RolePillButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? SehatiColors.leafGreen : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? SehatiColors.leafGreen : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: SehatiTheme.button.copyWith(
              fontSize: 13.5,
              color: selected ? SehatiColors.warmWhite : SehatiColors.slateGreen,
            ),
          ),
        ),
      ),
    );
  }
}

/// P08 · Daftar pasien (hanya role Pasien!).
class RegisterPasienScreen extends StatefulWidget {
  const RegisterPasienScreen({super.key, required this.controller});

  final KlinikController controller;

  @override
  State<RegisterPasienScreen> createState() => _RegisterPasienScreenState();
}

class _RegisterPasienScreenState extends State<RegisterPasienScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _hpCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _agree = false;
  bool _obscure = true;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _namaCtrl.dispose();
    _hpCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    if (!_agree) {
      setState(() => _error = 'Centang persetujuan syarat dan privasi dahulu.');
      return;
    }

    setState(() => _submitting = true);
    final result = await widget.controller.registerPasien(
      nama: _namaCtrl.text,
      telepon: _hpCtrl.text,
      email: _emailCtrl.text,
      password: _passCtrl.text,
    );
    if (!mounted) return;
    setState(() => _submitting = false);

    if (!result.isOk) {
      setState(() => _error = result.message);
      return;
    }
    showSehatiSnackBar(context, result.message);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SehatiColors.ivory,
      body: Column(
        children: [
          SehatiAppHeader(onBack: () => Navigator.pop(context)),
          Expanded(
            child: SingleChildScrollView(
              child: ResponsiveBody(
                maxWidth: SehatiTheme.maxAuthWidth,
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Daftar pasien', style: SehatiTheme.pageTitle),
                      const SizedBox(height: 4),
                      Text(
                        'Mulai langkah sehat bersama Klinik Sehati.',
                        style: SehatiTheme.caption,
                      ),
                      const SizedBox(height: 16),
                      if (_error != null) ...[
                        InfoBanner(
                          icon: Icons.error_outline_rounded,
                          text: _error!,
                          foreground: SehatiColors.errorFg,
                          background: SehatiColors.errorBg,
                        ),
                        const SizedBox(height: 14),
                      ],
                      SehatiFormField(
                        label: 'Nama lengkap',
                        requiredField: true,
                        child: TextFormField(
                          controller: _namaCtrl,
                          decoration: const InputDecoration(
                              hintText: 'Contoh: Subiartini'),
                          validator: (v) {
                            if (v == null || v.trim().length < 3) {
                              return 'Nama lengkap minimal 3 huruf';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 14),
                      SehatiFormField(
                        label: 'Nomor ponsel',
                        requiredField: true,
                        child: TextFormField(
                          controller: _hpCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                              hintText: '0812 3456 7890'),
                          validator: (v) {
                            final digits =
                                (v ?? '').replaceAll(RegExp(r'\D'), '');
                            if (digits.length < 9) {
                              return 'Masukkan nomor ponsel yang valid';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 14),
                      SehatiFormField(
                        label: 'Alamat surel',
                        requiredField: true,
                        child: TextFormField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                              hintText: 'nama@gmail.com'),
                          validator: (v) {
                            final t = v?.trim() ?? '';
                            if (t.isEmpty) return 'Alamat surel wajib diisi';
                            if (!t.contains('@') || !t.contains('.')) {
                              return 'Format surel belum valid';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 14),
                      SehatiFormField(
                        label: 'Kata sandi',
                        requiredField: true,
                        child: TextFormField(
                          controller: _passCtrl,
                          obscureText: _obscure,
                          decoration: InputDecoration(
                            hintText: 'Minimal 8 karakter',
                            suffixIcon: IconButton(
                              icon: Icon(_obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined),
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                            ),
                          ),
                          validator: (v) {
                            if (v == null || v.length < 8) {
                              return 'Kata sandi minimal 8 karakter';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 14),
                      SehatiFormField(
                        label: 'Ulangi kata sandi',
                        requiredField: true,
                        child: TextFormField(
                          controller: _confirmCtrl,
                          obscureText: _obscure,
                          decoration: const InputDecoration(
                              hintText: 'Ulangi kata sandi Anda'),
                          validator: (v) {
                            if (v != _passCtrl.text) {
                              return 'Kata sandi tidak sama';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                      CheckboxListTile(
                        value: _agree,
                        onChanged: (v) => setState(() => _agree = v ?? false),
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(
                          'Saya menyetujui syarat dan privasi Klinik Sehati.',
                          style: SehatiTheme.caption,
                        ),
                      ),
                      const SizedBox(height: 10),
                      FilledButton(
                        onPressed: _submitting ? null : _submit,
                        child: Text(
                          _submitting ? 'Membuat akun...' : 'Buat akun pasien',
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Sudah punya akun? Masuk'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// P09 · Lupa kata sandi (simulasi kirim tautan).
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, required this.controller});

  final KlinikController controller;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  String? _statusMsg;
  bool _isError = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    final res = await widget.controller.requestPasswordReset(_emailCtrl.text);
    if (!mounted) return;
    setState(() {
      _isError = !res.isOk;
      _statusMsg = res.message;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SehatiColors.ivory,
      body: Column(
        children: [
          SehatiAppHeader(onBack: () => Navigator.pop(context)),
          Expanded(
            child: SingleChildScrollView(
              child: ResponsiveBody(
                maxWidth: SehatiTheme.maxAuthWidth,
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Lupa kata sandi?', style: SehatiTheme.pageTitle),
                      const SizedBox(height: 6),
                      Text(
                        'Tenang, kami bantu Anda masuk kembali. Tautan pemulihan dikirim melalui surel terdaftar.',
                        style: SehatiTheme.caption,
                      ),
                      const SizedBox(height: 18),
                      if (_statusMsg != null) ...[
                        InfoBanner(
                          icon: _isError
                              ? Icons.error_outline_rounded
                              : Icons.check_circle_outline_rounded,
                          text: _statusMsg!,
                          foreground: _isError
                              ? SehatiColors.errorFg
                              : SehatiColors.successFg,
                          background: _isError
                              ? SehatiColors.errorBg
                              : SehatiColors.successBg,
                        ),
                        const SizedBox(height: 14),
                      ],
                      SehatiFormField(
                        label: 'Alamat surel terdaftar',
                        child: TextFormField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            hintText: 'subartini@gmail.com',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          validator: (v) {
                            final t = v?.trim() ?? '';
                            if (t.isEmpty || !t.contains('@')) {
                              return 'Masukkan alamat surel terdaftar';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 18),
                      FilledButton(
                        onPressed: _send,
                        child: const Text('Kirim tautan pemulihan'),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Masuk ke akun'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
