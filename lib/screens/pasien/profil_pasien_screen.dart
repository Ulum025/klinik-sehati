import 'package:flutter/material.dart';

import '../../config/app_config.dart';
import '../../config/app_theme.dart';
import '../../services/formatters.dart';
import '../../state/klinik_controller.dart';
import '../../widgets/sehati_widgets.dart';
import 'antrean_screen.dart';
import 'pembayaran_screen.dart';

/// P23 · Profil pasien persis Figma (`Pasien / 23 / Profil pasien`, node 2111:7656).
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
            Text('Profil saya', style: SehatiTheme.pageTitle),
            const SizedBox(height: 4),
            Text(
              'Kelola informasi dan preferensi Anda.',
              style: SehatiTheme.body.copyWith(fontSize: 14),
            ),
            const SizedBox(height: 16),

            // Kartu profil dengan foto Subiartini asli dari Figma
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SehatiUserAvatar(
                          nama: user?.nama ?? 'Pasien',
                          fotoPath: user?.fotoPath,
                          size: 64,
                          onTapEdit: () async {
                            final picked = await showSehatiPhotoPicker(
                              context,
                              hasCustomPhoto: user?.fotoPath != null,
                            );
                            if (picked == null || !context.mounted) return;
                            final res = await controller.updateCurrentPhoto(
                              picked.removed ? null : picked.dataUrl,
                            );
                            if (!context.mounted) return;
                            showSehatiSnackBar(context, res.message,
                                isError: !res.isOk);
                          },
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(user?.nama ?? '-',
                                  style: SehatiTheme.sectionTitle),
                              const SizedBox(height: 2),
                              Text(
                                profile != null
                                    ? 'No. ${profile.nomorRm}'
                                    : 'Pasien Klinik Sehati',
                                style: SehatiTheme.caption.copyWith(
                                  color: SehatiColors.forestInk,
                                ),
                              ),
                              if (profile?.tanggalLahir != null)
                                Text(
                                  '${SehatiFormat.ageYears(profile!.tanggalLahir)} tahun : ${profile.jenisKelamin}',
                                  style: SehatiTheme.caption.copyWith(
                                    color: SehatiColors.slateGreen,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 20),
                    Row(
                      children: [
                        Text('DATA REKAM MEDIS', style: SehatiTheme.eyebrow),
                        const Spacer(),
                        if (profile != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: SehatiColors.softMint,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              profile.nomorRm,
                              style: SehatiTheme.caption.copyWith(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: SehatiColors.leafGreen,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (profile?.nik.isNotEmpty == true)
                      KeyValueRow(label: 'NIK', value: profile!.nik),
                    if (profile?.tanggalLahir != null)
                      KeyValueRow(
                        label: 'Tanggal lahir',
                        value:
                            '${SehatiFormat.dateLong(profile!.tanggalLahir!)} (${SehatiFormat.ageYears(profile.tanggalLahir)} thn)',
                      ),
                    if (profile != null)
                      KeyValueRow(
                        label: 'Jenis kelamin',
                        value: profile.jenisKelamin,
                      ),
                    KeyValueRow(
                      label: 'Nomor ponsel',
                      value: (profile?.telepon.isNotEmpty == true)
                          ? profile!.telepon
                          : (user?.telepon ?? '-'),
                    ),
                    KeyValueRow(
                      label: 'Alamat surel',
                      value: user?.email ?? '-',
                    ),
                    KeyValueRow(
                      label: 'Alamat domisili',
                      value: (profile?.alamat.isNotEmpty == true)
                          ? profile!.alamat
                          : '-',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text('AKUN', style: SehatiTheme.eyebrow),
            const SizedBox(height: 8),
            _ProfileCardTile(
              icon: Icons.person_outline_rounded,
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
            const SizedBox(height: 10),
            _ProfileCardTile(
              icon: Icons.history_rounded,
              title: 'Riwayat kunjungan',
              subtitle: 'Catatan kunjungan Anda',
              onTap: onOpenRiwayat,
            ),
            const SizedBox(height: 10),
            _ProfileCardTile(
              icon: Icons.calendar_today_outlined,
              title: 'Pengingat kunjungan',
              subtitle: 'Jadwal dan pengingat berobat',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      PengingatKunjunganScreen(controller: controller),
                ),
              ),
            ),
            const SizedBox(height: 10),
            _ProfileCardTile(
              icon: Icons.receipt_long_outlined,
              title: 'Tagihan saya',
              subtitle: 'Lihat rincian & status pembayaran',
              trailingBadge:
                  billCount > 0 ? StatusBadge.warning('$billCount') : null,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      DaftarTagihanPasienScreen(controller: controller),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text('PREFERENSI & BANTUAN', style: SehatiTheme.eyebrow),
            const SizedBox(height: 8),
            _ProfileCardTile(
              icon: Icons.settings_outlined,
              title: 'Pengaturan',
              subtitle: 'Preferensi akun dan pengingat',
              showChevron: true,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      PengaturanPasienScreen(controller: controller),
                ),
              ),
            ),
            const SizedBox(height: 10),
            _ProfileCardTile(
              icon: Icons.mail_outline_rounded,
              title: 'Bantuan dan kontak',
              subtitle: 'Hubungi Klinik Sehati',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const BantuanKlinikScreen(),
                ),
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

class _ProfileCardTile extends StatelessWidget {
  const _ProfileCardTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailingBadge,
    this.showChevron = false,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailingBadge;
  final bool showChevron;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(SehatiTheme.radiusCard),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: SehatiColors.softMint,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 22, color: SehatiColors.leafGreen),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: SehatiTheme.bodyStrong),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: SehatiTheme.caption.copyWith(
                        color: SehatiColors.forestInk,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailingBadge != null) ...[
                trailingBadge!,
                const SizedBox(width: 6),
              ],
              if (showChevron)
                const Icon(Icons.chevron_right_rounded,
                    color: SehatiColors.forestInk),
            ],
          ),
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
          backgroundColor: SehatiColors.ivory,
          body: Column(
            children: [
              SehatiAppHeader(onBack: () => Navigator.pop(context)),
              Expanded(
                child: bills.isEmpty
                    ? const EmptyStateView(
                        icon: Icons.receipt_long_outlined,
                        title: 'Belum ada tagihan',
                        message:
                            'Tagihan pasien Umum terbit otomatis setelah pemeriksaan selesai.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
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
                                    leading: const Icon(
                                        Icons.receipt_long_rounded,
                                        color: SehatiColors.leafGreen),
                                    title: Text(b.nomorTagihan,
                                        style: SehatiTheme.bodyStrong),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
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
                                    trailing:
                                        const Icon(Icons.chevron_right_rounded),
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
              ),
            ],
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
  String? _fotoPath;
  bool _clearFoto = false;

  @override
  void initState() {
    super.initState();
    final u = widget.controller.currentUser;
    final p = widget.controller.currentPasienProfile;
    _namaCtrl.text = u?.nama ?? '';
    _hpCtrl.text = u?.telepon ?? '';
    _emailCtrl.text = u?.email ?? '';
    _alamatCtrl.text = p?.alamat ?? '';
    _fotoPath = u?.fotoPath;
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _hpCtrl.dispose();
    _emailCtrl.dispose();
    _alamatCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picked = await showSehatiPhotoPicker(
      context,
      hasCustomPhoto: _fotoPath != null,
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (picked.removed) {
        _fotoPath = null;
        _clearFoto = true;
      } else {
        _fotoPath = picked.dataUrl;
        _clearFoto = false;
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final res = await widget.controller.updateCurrentProfile(
      nama: _namaCtrl.text,
      email: _emailCtrl.text,
      telepon: _hpCtrl.text,
      alamat: _alamatCtrl.text,
      fotoPath: _fotoPath,
      clearFoto: _clearFoto,
    );
    if (!mounted) return;
    showSehatiSnackBar(context, res.message, isError: !res.isOk);
    if (res.isOk) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.controller.currentPasienProfile;
    final u = widget.controller.currentUser;
    return Scaffold(
      backgroundColor: SehatiColors.ivory,
      body: Column(
        children: [
          SehatiAppHeader(onBack: () => Navigator.pop(context)),
          Expanded(
            child: SingleChildScrollView(
              child: ResponsiveBody(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Ubah data pribadi', style: SehatiTheme.pageTitle),
                    const SizedBox(height: 14),
                    Center(
                      child: Column(
                        children: [
                          SehatiUserAvatar(
                            nama: _namaCtrl.text.isNotEmpty
                                ? _namaCtrl.text
                                : (u?.nama ?? 'Pasien'),
                            fotoPath: _clearFoto ? null : _fotoPath,
                            size: 84,
                            onTapEdit: _pickPhoto,
                          ),
                          const SizedBox(height: 6),
                          TextButton.icon(
                            onPressed: _pickPhoto,
                            icon: const Icon(Icons.photo_camera_outlined,
                                size: 18),
                            label: const Text('Ubah foto profil'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Card(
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
                                  decoration: const InputDecoration(
                                      hintText: 'Nama lengkap'),
                                  validator: (v) =>
                                      (v == null || v.trim().length < 3)
                                          ? 'Minimal 3 karakter'
                                          : null,
                                ),
                              ),
                              const SizedBox(height: 14),
                              SehatiFormField(
                                label: 'Nomor rekam medis',
                                helperText:
                                    'Nomor rekam medis bersifat permanen.',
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
                                  decoration: const InputDecoration(
                                      hintText: '0812 3456 7890'),
                                  validator: (v) {
                                    final digits = (v ?? '')
                                        .replaceAll(RegExp(r'\D'), '');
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
                                  decoration: const InputDecoration(
                                      hintText: 'nama@gmail.com'),
                                  validator: (v) =>
                                      (v == null || !v.contains('@'))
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
                  ],
                ),
              ),
            ),
          ),
        ],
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
          backgroundColor: SehatiColors.ivory,
          body: Column(
            children: [
              SehatiAppHeader(onBack: () => Navigator.pop(context)),
              Expanded(
                child: SingleChildScrollView(
                  child: ResponsiveBody(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Pengaturan', style: SehatiTheme.pageTitle),
                        const SizedBox(height: 14),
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
                        const Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: SehatiColors.softMint,
                              child: Icon(Icons.verified_outlined,
                                  color: SehatiColors.leafGreen),
                            ),
                            title: Text('Klinik Sehati',
                                style: TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Text('Versi aplikasi 1.0.0'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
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
      backgroundColor: SehatiColors.ivory,
      body: Column(
        children: [
          SehatiAppHeader(onBack: () => Navigator.pop(context)),
          Expanded(
            child: SingleChildScrollView(
              child: ResponsiveBody(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Ada yang bisa dibantu?',
                        style: SehatiTheme.pageTitle),
                    Text('Tim kami siap mendampingi Anda.',
                        style: SehatiTheme.caption),
                    const SizedBox(height: 16),
                    const SehatiClinicMapCard(),
                    const SizedBox(height: 14),
                    Card(
                      child: Column(
                        children: [
                          ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: SehatiColors.softMint,
                              child: Icon(Icons.call_outlined,
                                  color: SehatiColors.leafGreen),
                            ),
                            title: const Text('Telepon klinik',
                                style: TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: const Text(AppConfig.clinicPhone),
                            trailing: const Icon(Icons.open_in_new_rounded,
                                size: 18, color: SehatiColors.leafGreen),
                            onTap: () => launchClinicPhone(context),
                          ),
                          const Divider(),
                          ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: SehatiColors.softMint,
                              child: Icon(Icons.mail_outline_rounded,
                                  color: SehatiColors.leafGreen),
                            ),
                            title: const Text('Surel klinik',
                                style: TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: const Text(AppConfig.clinicEmail),
                            trailing: const Icon(Icons.open_in_new_rounded,
                                size: 18, color: SehatiColors.leafGreen),
                            onTap: () => launchClinicEmail(context),
                          ),
                          const Divider(),
                          const ListTile(
                            leading: CircleAvatar(
                              backgroundColor: SehatiColors.softMint,
                              child: Icon(Icons.access_time_rounded,
                                  color: SehatiColors.leafGreen),
                            ),
                            title: Text('Jam operasional',
                                style: TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Text(AppConfig.clinicHours),
                          ),
                        ],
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
          ),
        ],
      ),
    );
  }
}
