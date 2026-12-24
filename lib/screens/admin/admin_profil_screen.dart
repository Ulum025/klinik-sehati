import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../state/klinik_controller.dart';
import '../../widgets/sehati_widgets.dart';

/// A14 · Profil admin, A22 · Ubah profil admin, A23 · Pengaturan & Inspeksi SQLite.
class AdminProfilScreen extends StatelessWidget {
  const AdminProfilScreen({super.key, required this.controller});

  final KlinikController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final user = controller.currentUser;
        final counts = controller.tableCounts;
        return Scaffold(
          appBar: AppBar(title: const Text('Profil admin')),
          body: SingleChildScrollView(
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
                            backgroundColor: SehatiColors.leafGreen,
                            foregroundColor: SehatiColors.warmWhite,
                            child: Text(
                              (user?.nama ?? 'A').substring(0, 1).toUpperCase(),
                              style: SehatiTheme.pageTitle
                                  .copyWith(color: SehatiColors.warmWhite),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(user?.nama ?? '-',
                                    style: SehatiTheme.sectionTitle),
                                Text('Admin · Klinik Sehati',
                                    style: SehatiTheme.eyebrow),
                                Text(user?.email ?? '-',
                                    style: SehatiTheme.caption),
                                Text(user?.telepon ?? '-',
                                    style: SehatiTheme.caption),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Column(
                      children: [
                        SehatiMenuTile(
                          icon: Icons.edit_outlined,
                          title: 'Ubah data pribadi',
                          subtitle: 'Nama, surel, dan nomor ponsel',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  _UbahProfilAdminScreen(controller: controller),
                            ),
                          ),
                        ),
                        const Divider(),
                        SehatiMenuTile(
                          icon: Icons.settings_outlined,
                          title: 'Hak akses & penyimpanan',
                          subtitle: controller.storageModeLabel,
                          onTap: () => showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Hak akses akun Admin'),
                              content: Text(
                                'Admin mengelola dokter, jadwal praktik, data reservasi, status antrean, verifikasi pembayaran, obat, dan laporan. Akun disiapkan langsung di database.\n\nMode: ${controller.storageModeLabel}',
                                style: SehatiTheme.body.copyWith(fontSize: 14),
                              ),
                              actions: [
                                FilledButton(
                                  style: FilledButton.styleFrom(
                                      minimumSize: const Size(0, 44)),
                                  onPressed: () => Navigator.pop(ctx),
                                  child: const Text('Mengerti'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (counts.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text('Ringkasan tabel SQLite',
                        style: SehatiTheme.sectionTitle),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: counts.entries
                              .map((e) => KeyValueRow(
                                    label: e.key,
                                    value: '${e.value} baris',
                                  ))
                              .toList(),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final ok = await showSehatiConfirmDialog(
                        context: context,
                        title: 'Pulihkan data demo SQLite?',
                        message:
                            'Seluruh 10 tabel SQLite akan dikembalikan ke data awal Klinik Sehati.',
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
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: SehatiColors.errorFg,
                      side: const BorderSide(color: SehatiColors.errorFg),
                    ),
                    onPressed: () async {
                      final ok = await showSehatiConfirmDialog(
                        context: context,
                        title: 'Keluar dari akun Admin?',
                        message: 'Anda perlu login kembali untuk melanjutkan.',
                        confirmLabel: 'Keluar',
                        destructive: true,
                      );
                      if (ok) {
                        await controller.logout();
                        if (!context.mounted) return;
                        Navigator.of(context)
                            .popUntil((route) => route.isFirst);
                      }
                    },
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Keluar'),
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

class _UbahProfilAdminScreen extends StatefulWidget {
  const _UbahProfilAdminScreen({required this.controller});

  final KlinikController controller;

  @override
  State<_UbahProfilAdminScreen> createState() => _UbahProfilAdminScreenState();
}

class _UbahProfilAdminScreenState extends State<_UbahProfilAdminScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _hpCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final u = widget.controller.currentUser;
    _namaCtrl.text = u?.nama ?? '';
    _emailCtrl.text = u?.email ?? '';
    _hpCtrl.text = u?.telepon ?? '';
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _emailCtrl.dispose();
    _hpCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final res = await widget.controller.updateCurrentProfile(
      nama: _namaCtrl.text,
      email: _emailCtrl.text,
      telepon: _hpCtrl.text,
    );
    if (!mounted) return;
    showSehatiSnackBar(context, res.message, isError: !res.isOk);
    if (res.isOk) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ubah profil admin')),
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
                            const InputDecoration(hintText: 'Rani Permatasari'),
                        validator: (v) => (v == null || v.trim().length < 3)
                            ? 'Minimal 3 karakter'
                            : null,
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
                            const InputDecoration(hintText: 'admin@klinikku.id'),
                        validator: (v) => (v == null || !v.contains('@'))
                            ? 'Format surel belum valid'
                            : null,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SehatiFormField(
                      label: 'Nomor ponsel',
                      child: TextFormField(
                        controller: _hpCtrl,
                        keyboardType: TextInputType.phone,
                        decoration:
                            const InputDecoration(hintText: '0812 9999 1200'),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SehatiFormField(
                      label: 'Peran akun',
                      helperText: 'Ditetapkan langsung di database.',
                      child: TextFormField(
                        initialValue: 'Admin Klinik',
                        enabled: false,
                      ),
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: _save,
                      child: const Text('Simpan perubahan'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Batalkan'),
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
