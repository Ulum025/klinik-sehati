import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../state/klinik_controller.dart';
import '../../widgets/sehati_widgets.dart';

/// A14 · Profil admin & A22 · Ubah profil admin (dengan unggah foto profil).
class AdminProfilScreen extends StatelessWidget {
  const AdminProfilScreen({super.key, required this.controller});

  final KlinikController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final user = controller.currentUser;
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
                        Text('Profil admin', style: SehatiTheme.pageTitle),
                        const SizedBox(height: 4),
                        Text(
                          'Kelola informasi akun dan foto profil Anda.',
                          style: SehatiTheme.caption,
                        ),
                        const SizedBox(height: 16),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Row(
                              children: [
                                SehatiUserAvatar(
                                  nama: user?.nama ?? 'Rani',
                                  fotoPath: user?.fotoPath,
                                  size: 64,
                                  isAdmin: true,
                                  onTapEdit: () async {
                                    final picked = await showSehatiPhotoPicker(
                                      context,
                                      hasCustomPhoto: user?.fotoPath != null,
                                    );
                                    if (picked == null || !context.mounted) {
                                      return;
                                    }
                                    final res =
                                        await controller.updateCurrentPhoto(
                                      picked.removed ? null : picked.dataUrl,
                                    );
                                    if (!context.mounted) return;
                                    showSehatiSnackBar(context, res.message,
                                        isError: !res.isOk);
                                  },
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                subtitle:
                                    'Foto profil, nama, surel, dan nomor ponsel',
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => _UbahProfilAdminScreen(
                                        controller: controller),
                                  ),
                                ),
                              ),
                              const Divider(),
                              SehatiMenuTile(
                                icon: Icons.admin_panel_settings_outlined,
                                title: 'Hak akses admin',
                                subtitle: 'Ringkasan wewenang pengelola klinik',
                                onTap: () => showDialog(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: Row(
                                      children: [
                                        Expanded(
                                          child: Text('Hak akses admin',
                                              style: SehatiTheme.sectionTitle),
                                        ),
                                        SehatiCloseButton(
                                          onPressed: () => Navigator.pop(ctx),
                                        ),
                                      ],
                                    ),
                                    content: Text(
                                      'Admin mengelola data dokter, jadwal praktik, reservasi, antrean, verifikasi pembayaran, obat, dan laporan Klinik Sehati.',
                                      style: SehatiTheme.body
                                          .copyWith(fontSize: 14),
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
                        const SizedBox(height: 18),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: SehatiColors.errorFg,
                            side:
                                const BorderSide(color: SehatiColors.errorFg),
                          ),
                          onPressed: () async {
                            final ok = await showSehatiConfirmDialog(
                              context: context,
                              title: 'Keluar dari akun Admin?',
                              message:
                                  'Anda perlu masuk kembali untuk melanjutkan.',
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
              ),
            ],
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
  String? _fotoPath;
  bool _clearFoto = false;

  @override
  void initState() {
    super.initState();
    final u = widget.controller.currentUser;
    _namaCtrl.text = u?.nama ?? '';
    _emailCtrl.text = u?.email ?? '';
    _hpCtrl.text = u?.telepon ?? '';
    _fotoPath = u?.fotoPath;
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _emailCtrl.dispose();
    _hpCtrl.dispose();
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
      fotoPath: _fotoPath,
      clearFoto: _clearFoto,
    );
    if (!mounted) return;
    showSehatiSnackBar(context, res.message, isError: !res.isOk);
    if (res.isOk) Navigator.pop(context);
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Ubah profil admin', style: SehatiTheme.pageTitle),
                    const SizedBox(height: 14),
                    Center(
                      child: Column(
                        children: [
                          SehatiUserAvatar(
                            nama: _namaCtrl.text.isNotEmpty
                                ? _namaCtrl.text
                                : 'Rani',
                            fotoPath: _clearFoto ? null : _fotoPath,
                            size: 84,
                            isAdmin: true,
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
                                      hintText: 'Rani Permatasari'),
                                  validator: (v) =>
                                      (v == null || v.trim().length < 3)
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
                                  decoration: const InputDecoration(
                                      hintText: 'admin@klinikku.id'),
                                  validator: (v) =>
                                      (v == null || !v.contains('@'))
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
                                  decoration: const InputDecoration(
                                      hintText: '0812 9999 1200'),
                                ),
                              ),
                              const SizedBox(height: 14),
                              SehatiFormField(
                                label: 'Peran akun',
                                helperText: 'Peran tidak dapat diubah.',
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
