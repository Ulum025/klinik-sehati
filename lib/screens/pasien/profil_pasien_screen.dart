import 'package:flutter/material.dart';

import '../../config/app_config.dart';
import '../../config/app_theme.dart';
import '../../services/formatters.dart';
import '../../state/klinik_controller.dart';
import '../../widgets/sehati_widgets.dart';
import 'antrean_screen.dart';
import 'pembayaran_screen.dart';

/// P23 · Profil pasien, P24 · Ubah profil, P37 · Pengaturan, P25 · Bantuan.
class ProfilPasienScreen extends StatelessWidget {
  const ProfilPasienScreen({
    super.key,
    required this.controller,
    required this.onOpenRiwayat,
    required this.onOpenAntrean,
  });

  final KlinikController controller;
  final VoidCallback onOpenRiwayat;
  final VoidCallback onOpenAntrean;

  @override
  Widget build(BuildContext context) {
    final user = controller.currentUser;
    final profile = controller.currentPasienProfile;
    final billCount = controller.myActionableTagihan.length;

    return SingleChildScrollView(
      child: ResponsiveBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: SehatiColors.softMint,
                      foregroundColor: SehatiColors.leafGreen,
                      child: Text(
                        (user?.nama ?? 'P').substring(0, 1).toUpperCase(),
                        style: SehatiTheme.pageTitle
                            .copyWith(color: SehatiColors.leafGreen),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user?.nama ?? '-',
                              style: SehatiTheme.sectionTitle),
                          Text(
                            profile != null
                                ? 'No. ${profile.nomorRm}'
                                : 'Pasien Klinik Sehati',
                            style: SehatiTheme.label.copyWith(
                              color: SehatiColors.leafGreen,
                              fontSize: 12.5,
                            ),
                          ),
                          Text(user?.email ?? '-', style: SehatiTheme.caption),
                          Text(user?.telepon ?? '-',
                              style: SehatiTheme.caption),
                          if (profile?.tanggalLahir != null)
                            Text(
                              '${SehatiFormat.ageYears(profile!.tanggalLahir)} tahun · ${profile.jenisKelamin}',
                              style: SehatiTheme.caption,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text('AKUN', style: SehatiTheme.eyebrow),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  SehatiMenuTile(
                    icon: Icons.edit_outlined,
                    title: 'Ubah data pribadi',
                    subtitle: 'Nama, kontak, dan alamat',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            UbahProfilPasienScreen(controller: controller),
                      ),
                    ),
                  ),
                  const Divider(),
                  SehatiMenuTile(
                    icon: Icons.history_rounded,
                    title: 'Riwayat kunjungan',
                    subtitle: 'Catatan kunjungan Anda',
                    onTap: onOpenRiwayat,
                  ),
                  const Divider(),
                  SehatiMenuTile(
                    icon: Icons.receipt_long_outlined,
                    title: 'Tagihan saya',
                    subtitle: 'Lihat rincian & status pembayaran',
                    trailingBadge: billCount > 0
                        ? StatusBadge.warning('$billCount')
                        : null,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            DaftarTagihanPasienScreen(controller: controller),
                      ),
                    ),
                  ),
                  const Divider(),
                  SehatiMenuTile(
                    icon: Icons.notifications_active_outlined,
                    title: 'Pengingat kunjungan',
                    subtitle: 'Jadwal dan pengingat lokal perangkat',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            PengingatKunjunganScreen(controller: controller),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text('PREFERENSI & BANTUAN', style: SehatiTheme.eyebrow),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  SehatiMenuTile(
                    icon: Icons.settings_outlined,
                    title: 'Pengaturan',
                    subtitle: 'Preferensi akun & info database SQLite',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            PengaturanPasienScreen(controller: controller),
                      ),
                    ),
                  ),
                  const Divider(),
                  SehatiMenuTile(
                    icon: Icons.help_outline_rounded,
                    title: 'Bantuan dan kontak',
                    subtitle: 'Hubungi Klinik Sehati',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const BantuanKlinikScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: SehatiColors.errorFg,
                side: const BorderSide(color: SehatiColors.errorFg),
              ),
              onPressed: () async {
                final ok = await showSehatiConfirmDialog(
                  context: context,
                  title: 'Keluar dari akun?',
                  message:
                      'Anda perlu masuk kembali untuk mengakses data reservasi.',
                  confirmLabel: 'Keluar',
                  destructive: true,
                );
                if (ok) await controller.logout();
              },
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Keluar dari akun'),
            ),
          ],
        ),
      ),
    );
  }
}

class DaftarTagihanPasienScreen extends StatelessWidget {
  const DaftarTagihanPasienScreen({super.key, required this.controller});

  final KlinikController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final bills = controller.myTagihan;
        return Scaffold(
          appBar: AppBar(title: const Text('Tagihan saya')),
          body: bills.isEmpty
              ? const EmptyStateView(
                  icon: Icons.receipt_long_outlined,
                  title: 'Belum ada tagihan',
                  message:
                      'Tagihan pasien Umum terbit otomatis setelah pemeriksaan selesai.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: bills.length,
                  itemBuilder: (context, i) {
                    final b = bills[i];
                    return Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                            maxWidth: SehatiTheme.maxContentWidth),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Card(
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(14),
                              leading: const Icon(Icons.receipt_long_rounded,
                                  color: SehatiColors.leafGreen),
                              title: Text(b.nomorTagihan,
                                  style: SehatiTheme.bodyStrong),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    b.total == 0
                                        ? 'Ditanggung BPJS (Rp0)'
                                        : 'Total: ${SehatiFormat.rupiah(b.total)}',
                                    style: SehatiTheme.caption,
                                  ),
                                  const SizedBox(height: 5),
                                  StatusBadge.pembayaran(b.statusBayar),
                                ],
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DetailTagihanScreen(
                                    controller: controller,
                                    reservasiId: b.reservasiId,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}

/// P24 · Ubah profil pasien.
class UbahProfilPasienScreen extends StatefulWidget {
  const UbahProfilPasienScreen({super.key, required this.controller});

  final KlinikController controller;

  @override
  State<UbahProfilPasienScreen> createState() => _UbahProfilPasienScreenState();
}

class _UbahProfilPasienScreenState extends State<UbahProfilPasienScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _hpCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _alamatCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final u = widget.controller.currentUser;
    final p = widget.controller.currentPasienProfile;
    _namaCtrl.text = u?.nama ?? '';
    _hpCtrl.text = u?.telepon ?? '';
    _emailCtrl.text = u?.email ?? '';
    _alamatCtrl.text = p?.alamat ?? '';
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _hpCtrl.dispose();
    _emailCtrl.dispose();
    _alamatCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final res = await widget.controller.updateCurrentProfile(
      nama: _namaCtrl.text,
      email: _emailCtrl.text,
      telepon: _hpCtrl.text,
      alamat: _alamatCtrl.text,
    );
    if (!mounted) return;
    showSehatiSnackBar(context, res.message, isError: !res.isOk);
    if (res.isOk) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.controller.currentPasienProfile;
    return Scaffold(
      appBar: AppBar(title: const Text('Ubah data pribadi')),
      body: SingleChildScrollView(
        child: ResponsiveBody(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SehatiFormField(
                      label: 'Nama lengkap',
                      requiredField: true,
                      child: TextFormField(
                        controller: _namaCtrl,
                        decoration:
                            const InputDecoration(hintText: 'Nama lengkap'),
                        validator: (v) => (v == null || v.trim().length < 3)
                            ? 'Minimal 3 karakter'
                            : null,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SehatiFormField(
                      label: 'Nomor rekam medis',
                      helperText: 'Nomor rekam medis bersifat permanen.',
                      child: TextFormField(
                        initialValue: p?.nomorRm ?? '-',
                        enabled: false,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SehatiFormField(
                      label: 'Nomor ponsel',
                      requiredField: true,
                      child: TextFormField(
                        controller: _hpCtrl,
                        keyboardType: TextInputType.phone,
                        decoration:
                            const InputDecoration(hintText: '0812 3456 7890'),
                        validator: (v) {
                          final digits =
                              (v ?? '').replaceAll(RegExp(r'\D'), '');
                          if (digits.length < 9) {
                            return 'Nomor ponsel tidak valid';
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
                        decoration:
                            const InputDecoration(hintText: 'nama@gmail.com'),
                        validator: (v) => (v == null || !v.contains('@'))
                            ? 'Format surel belum valid'
                            : null,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SehatiFormField(
                      label: 'Alamat',
                      child: TextFormField(
                        controller: _alamatCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                            hintText: 'Jl. Melati No. 12, Solo'),
                      ),
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: _save,
                      child: const Text('Simpan perubahan'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// P37 · Pengaturan pasien (dilengkapi info SQLite).
class PengaturanPasienScreen extends StatelessWidget {
  const PengaturanPasienScreen({super.key, required this.controller});

  final KlinikController controller;

  @override
  Widget build(BuildContext context) {
    final p = controller.currentPasienProfile;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Pengaturan')),
          body: SingleChildScrollView(
            child: ResponsiveBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Column(
                      children: [
                        SehatiMenuTile(
                          icon: Icons.person_outline,
                          title: 'Data akun',
                          subtitle:
                              '${controller.currentUser?.nama ?? '-'} · ${p?.nomorRm ?? '-'}',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => UbahProfilPasienScreen(
                                  controller: controller),
                            ),
                          ),
                        ),
                        const Divider(),
                        SehatiMenuTile(
                          icon: Icons.notifications_outlined,
                          title: 'Pengingat kunjungan',
                          subtitle: 'Atur pengingat jadwal di perangkat',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PengingatKunjunganScreen(
                                  controller: controller),
                            ),
                          ),
                        ),
                        const Divider(),
                        SehatiMenuTile(
                          icon: Icons.info_outline_rounded,
                          title: 'Bantuan dan privasi',
                          subtitle: 'Informasi layanan Klinik Sehati',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const BantuanKlinikScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  InfoBanner(
                    icon: Icons.storage_rounded,
                    text: 'Penyimpanan aktif: ${controller.storageModeLabel}',
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final ok = await showSehatiConfirmDialog(
                        context: context,
                        title: 'Pulihkan data demo?',
                        message:
                            'Seluruh tabel SQLite akan dikembalikan ke data contoh awal Klinik Sehati.',
                        confirmLabel: 'Pulihkan',
                        destructive: true,
                      );
                      if (!ok || !context.mounted) return;
                      final res = await controller.resetDemoData();
                      if (!context.mounted) return;
                      showSehatiSnackBar(context, res.message,
                          isError: !res.isOk);
                    },
                    icon: const Icon(Icons.restore_rounded),
                    label: const Text('Reset data demo SQLite'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// P25 · Bantuan & kontak Klinik Sehati.
class BantuanKlinikScreen extends StatelessWidget {
  const BantuanKlinikScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bantuan')),
      body: SingleChildScrollView(
        child: ResponsiveBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Ada yang bisa dibantu?', style: SehatiTheme.pageTitle),
              Text('Tim kami siap mendampingi Anda.',
                  style: SehatiTheme.caption),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: const [
                      KeyValueRow(
                          label: 'Telepon klinik',
                          value: AppConfig.clinicPhone),
                      KeyValueRow(
                          label: 'Kunjungi klinik',
                          value: AppConfig.clinicAddress),
                      KeyValueRow(
                          label: 'Jam operasional',
                          value: AppConfig.clinicHours),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const InfoBanner(
                icon: Icons.emergency_outlined,
                text:
                    'Kondisi gawat darurat? Segera hubungi ${AppConfig.emergencyNumber}.',
                foreground: SehatiColors.errorFg,
                background: SehatiColors.errorBg,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
