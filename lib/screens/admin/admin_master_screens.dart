import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../models/klinik_models.dart';
import '../../services/formatters.dart';
import '../../state/klinik_controller.dart';
import '../../widgets/sehati_widgets.dart';

/// A04–A06, A20, Dialog A26 · CRUD Dokter + Pencarian + Hapus aman + Undo.
class AdminDokterScreen extends StatefulWidget {
  const AdminDokterScreen({super.key, required this.controller});

  final KlinikController controller;

  @override
  State<AdminDokterScreen> createState() => _AdminDokterScreenState();
}

class _AdminDokterScreenState extends State<AdminDokterScreen> {
  String _query = '';

  Future<void> _openForm([Dokter? existing]) async {
    final saved = await Navigator.push<Dokter>(
      context,
      MaterialPageRoute(
        builder: (_) => DokterFormScreen(
          controller: widget.controller,
          dokter: existing,
        ),
      ),
    );
    if (saved == null || !mounted) return;
    final res = await widget.controller.saveDokter(saved);
    if (!mounted) return;
    showSehatiSnackBar(context, res.message, isError: !res.isOk);
  }

  Future<void> _deleteWithConfirm(Dokter dokter) async {
    final referenced = widget.controller.isDokterReferenced(dokter.dokterId);
    final ok = await showSehatiConfirmDialog(
      context: context,
      title: referenced ? 'Nonaktifkan dokter?' : 'Hapus data dokter?',
      message: referenced
          ? '${dokter.nama} memiliki riwayat kunjungan sehingga akan dinonaktifkan agar catatan medis tetap utuh.'
          : '${dokter.nama} akan dihapus permanen dari daftar dokter.',
      confirmLabel: referenced ? 'Nonaktifkan' : 'Ya, hapus dokter',
      destructive: true,
    );
    if (!ok || !mounted) return;
    final idx = widget.controller.dokterList.indexOf(dokter);
    final res = await widget.controller.deleteDokter(dokter.dokterId);
    if (!mounted) return;
    showSehatiSnackBar(
      context,
      res.message,
      isError: !res.isOk,
      action: SnackBarAction(
        label: 'Batal',
        onPressed: () => widget.controller.restoreDokter(dokter, idx),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kata = _query.trim().toLowerCase();
    final all = widget.controller.dokterList;
    final list = all.where((d) {
      if (kata.isEmpty) return true;
      final poli =
          widget.controller.poliById(d.poliId)?.nama.toLowerCase() ?? '';
      return d.nama.toLowerCase().contains(kata) ||
          d.spesialisasi.toLowerCase().contains(kata) ||
          poli.contains(kata);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: SehatiTheme.maxContentWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Data dokter', style: SehatiTheme.pageTitle),
                            Text(
                              '${list.length} dokter · ketuk untuk detail & jadwal',
                              style: SehatiTheme.caption,
                            ),
                          ],
                        ),
                      ),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                        ),
                        onPressed: () => _openForm(),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Tambah'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search_rounded),
                      hintText: 'Cari nama dokter atau poli',
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              tooltip: 'Hapus pencarian',
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () => setState(() => _query = ''),
                            )
                          : null,
                    ),
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? EmptyStateView(
                  icon: Icons.medical_services_outlined,
                  title: all.isEmpty
                      ? 'Belum ada data dokter'
                      : 'Dokter tidak ditemukan',
                  message: all.isEmpty
                      ? 'Tekan Tambah untuk mendaftarkan dokter pertama.'
                      : 'Tidak ada dokter yang cocok dengan "$_query".',
                  actionLabel:
                      all.isEmpty ? 'Tambah dokter' : 'Tampilkan semua',
                  onAction: () =>
                      all.isEmpty ? _openForm() : setState(() => _query = ''),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 36),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final d = list[i];
                    final poli = widget.controller.poliById(d.poliId);
                    final jadwals =
                        widget.controller.jadwalForDokter(d.dokterId);
                    return Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                            maxWidth: SehatiTheme.maxContentWidth),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Dismissible(
                            key: ValueKey(d.dokterId),
                            direction: DismissDirection.endToStart,
                            confirmDismiss: (_) async {
                              await _deleteWithConfirm(d);
                              return false;
                            },
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              decoration: BoxDecoration(
                                color: SehatiColors.errorBg,
                                borderRadius: BorderRadius.circular(
                                    SehatiTheme.radiusCard),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.delete_outline_rounded,
                                      color: SehatiColors.errorFg),
                                  SizedBox(width: 6),
                                  Text(
                                    'Hapus',
                                    style: TextStyle(
                                      color: SehatiColors.errorFg,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            child: Card(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(
                                    SehatiTheme.radiusCard),
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AdminDetailDokterScreen(
                                      controller: widget.controller,
                                      dokterId: d.dokterId,
                                    ),
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      SehatiDokterAvatar(
                                        nama: d.nama,
                                        fotoPath: d.fotoPath,
                                        width: 68,
                                        height: 82,
                                        radius: 14,
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    d.nama,
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: SehatiTheme
                                                        .bodyStrong
                                                        .copyWith(fontSize: 15),
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                Flexible(
                                                  fit: FlexFit.loose,
                                                  child: d.aktif
                                                      ? StatusBadge.success(
                                                          'Aktif')
                                                      : StatusBadge.warning(
                                                          'Nonaktif'),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${d.spesialisasi} · ${poli?.nama ?? '-'}',
                                              style: SehatiTheme.caption
                                                  .copyWith(
                                                color: SehatiColors.leafGreen,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              '${d.pengalamanTahun} thn · Mulai ${SehatiFormat.rupiah(d.biaya)}',
                                              style: SehatiTheme.caption
                                                  .copyWith(fontSize: 12.5),
                                            ),
                                            const SizedBox(height: 6),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    '${jadwals.where((j) => j.aktif).length} jadwal aktif',
                                                    style: SehatiTheme.label
                                                        .copyWith(
                                                      fontSize: 12,
                                                      color: SehatiColors
                                                          .slateGreen,
                                                    ),
                                                  ),
                                                ),
                                                TextButton(
                                                  style: TextButton.styleFrom(
                                                    minimumSize:
                                                        const Size(0, 32),
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 10),
                                                  ),
                                                  onPressed: () => _openForm(d),
                                                  child: const Text('Ubah'),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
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
    );
  }
}

/// Detail dokter terhubung: identitas + foto besar + kelola jadwal praktik langsung.
class AdminDetailDokterScreen extends StatelessWidget {
  const AdminDetailDokterScreen({
    super.key,
    required this.controller,
    required this.dokterId,
  });

  final KlinikController controller;
  final String dokterId;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final d = controller.dokterById(dokterId);
        if (d == null) {
          return Scaffold(
            backgroundColor: SehatiColors.ivory,
            body: Column(
              children: [
                SehatiAppHeader(onBack: () => Navigator.pop(context)),
                const Expanded(
                  child: EmptyStateView(
                    icon: Icons.error_outline_rounded,
                    title: 'Dokter tidak ditemukan',
                    message: 'Data dokter ini tidak lagi tersedia.',
                  ),
                ),
              ],
            ),
          );
        }
        final poli = controller.poliById(d.poliId);
        final jadwals = controller.jadwalForDokter(d.dokterId);

        Future<void> openJadwalForm([JadwalPraktik? existing]) async {
          final saved = await Navigator.push<JadwalPraktik>(
            context,
            MaterialPageRoute(
              builder: (_) => JadwalFormScreen(
                controller: controller,
                jadwal: existing,
                initialDokterId: d.dokterId,
              ),
            ),
          );
          if (saved == null || !context.mounted) return;
          final res = await controller.saveJadwal(saved);
          if (!context.mounted) return;
          showSehatiSnackBar(context, res.message, isError: !res.isOk);
        }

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
                        Text('Detail dokter', style: SehatiTheme.pageTitle),
                        const SizedBox(height: 12),
                        Container(
                          decoration: sehatiCardDecoration(),
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SehatiDokterAvatar(
                                    nama: d.nama,
                                    fotoPath: d.fotoPath,
                                    width: 78,
                                    height: 94,
                                    radius: 16,
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(d.nama,
                                            style: SehatiTheme.sectionTitle),
                                        Text(
                                          '${d.spesialisasi} · ${poli?.nama ?? '-'}',
                                          style: SehatiTheme.caption.copyWith(
                                            color: SehatiColors.leafGreen,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 4,
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          children: [
                                            d.aktif
                                                ? StatusBadge.success(
                                                    'Praktik aktif')
                                                : StatusBadge.warning(
                                                    'Nonaktif'),
                                            SehatiRatingChip(
                                              rating: controller
                                                  .avgRatingForDokter(
                                                      d.dokterId),
                                              count: controller
                                                  .ulasanForDokter(d.dokterId)
                                                  .length,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 24),
                              KeyValueRow(label: 'Nomor SIP', value: d.nomorSip),
                              KeyValueRow(
                                label: 'Pengalaman',
                                value: '${d.pengalamanTahun} tahun',
                              ),
                              KeyValueRow(
                                label: 'Tarif pemeriksaan',
                                value: SehatiFormat.rupiah(d.biaya),
                                strong: true,
                              ),
                              KeyValueRow(
                                label: 'Telepon',
                                value: d.telepon.isEmpty ? '-' : d.telepon,
                              ),
                              KeyValueRow(
                                label: 'Surel',
                                value: d.email.isEmpty ? '-' : d.email,
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                onPressed: () async {
                                  final saved = await Navigator.push<Dokter>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => DokterFormScreen(
                                        controller: controller,
                                        dokter: d,
                                      ),
                                    ),
                                  );
                                  if (saved == null || !context.mounted) return;
                                  final res =
                                      await controller.saveDokter(saved);
                                  if (!context.mounted) return;
                                  showSehatiSnackBar(context, res.message,
                                      isError: !res.isOk);
                                },
                                icon: const Icon(Icons.edit_outlined, size: 18),
                                label: const Text('Ubah data & foto dokter'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        SectionHeader(
                          title: 'Jadwal praktik (${jadwals.length})',
                          actionLabel: '+ Tambah jadwal',
                          onAction: () => openJadwalForm(),
                        ),
                        const SizedBox(height: 8),
                        if (jadwals.isEmpty)
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                children: [
                                  const Text(
                                      'Belum ada jadwal praktik untuk dokter ini.'),
                                  const SizedBox(height: 10),
                                  FilledButton.icon(
                                    onPressed: () => openJadwalForm(),
                                    icon: const Icon(Icons.add_rounded),
                                    label: const Text('Tambah jadwal'),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          ...jadwals.map((j) {
                            final sisa =
                                controller.remainingKuotaForJadwal(j);
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Card(
                                child: ListTile(
                                  contentPadding: const EdgeInsets.all(14),
                                  leading: Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: SehatiColors.softMint,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.calendar_today_rounded,
                                      color: SehatiColors.leafGreen,
                                      size: 20,
                                    ),
                                  ),
                                  title: Text(
                                    '${SehatiFormat.dateLong(j.tanggal)} · ${j.rentangJam}',
                                    style: SehatiTheme.bodyStrong
                                        .copyWith(fontSize: 13.5),
                                  ),
                                  subtitle: Text(
                                    '${j.hari} · Kuota ${j.kuota} (Sisa $sisa)${j.aktif ? '' : ' · Nonaktif'}',
                                    style: SehatiTheme.caption,
                                  ),
                                  trailing: const Icon(
                                    Icons.edit_outlined,
                                    color: SehatiColors.leafGreen,
                                  ),
                                  onTap: () => openJadwalForm(j),
                                ),
                              ),
                            );
                          }),
                        if (controller.ulasanForDokter(d.dokterId).isNotEmpty) ...[
                          const SizedBox(height: 18),
                          Text(
                            'Ulasan pasien (${controller.ulasanForDokter(d.dokterId).length})',
                            style: SehatiTheme.sectionTitle,
                          ),
                          const SizedBox(height: 8),
                          ...controller.ulasanForDokter(d.dokterId).map((u) {
                            final p = controller.pasienById(u.pasienId);
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: SehatiUlasanCard(
                                ulasan: u,
                                namaPasien: p?.nama ?? 'Pasien',
                                fotoPath: p != null
                                    ? controller.fotoPathForPasien(p)
                                    : null,
                              ),
                            );
                          }),
                        ],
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

/// A05 / A06 · Formulir tambah & ubah dokter (semua input berlabel + hint + validasi).
class DokterFormScreen extends StatefulWidget {
  const DokterFormScreen({
    super.key,
    required this.controller,
    this.dokter,
  });

  final KlinikController controller;
  final Dokter? dokter;

  @override
  State<DokterFormScreen> createState() => _DokterFormScreenState();
}

class _DokterFormScreenState extends State<DokterFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _sipCtrl = TextEditingController();
  final _spesCtrl = TextEditingController();
  final _hpCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _biayaCtrl = TextEditingController();
  final _expCtrl = TextEditingController();
  String _poliId = 'poli-umum';
  bool _aktif = true;
  String? _fotoPath;
  bool _clearFoto = false;

  @override
  void initState() {
    super.initState();
    final d = widget.dokter;
    if (d != null) {
      _namaCtrl.text = d.nama;
      _sipCtrl.text = d.nomorSip;
      _spesCtrl.text = d.spesialisasi;
      _hpCtrl.text = d.telepon;
      _emailCtrl.text = d.email;
      _biayaCtrl.text = '${d.biaya}';
      _expCtrl.text = '${d.pengalamanTahun}';
      _poliId = d.poliId;
      _aktif = d.aktif;
      _fotoPath = d.fotoPath;
    } else {
      _poliId = widget.controller.poliList.first.poliId;
      _biayaCtrl.text = '50000';
      _expCtrl.text = '5';
    }
  }

  Future<void> _pickDoctorPhoto() async {
    final picked = await showSehatiPhotoPicker(
      context,
      hasCustomPhoto: _fotoPath != null,
      title: 'Ubah foto dokter',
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

  @override
  void dispose() {
    _namaCtrl.dispose();
    _sipCtrl.dispose();
    _spesCtrl.dispose();
    _hpCtrl.dispose();
    _emailCtrl.dispose();
    _biayaCtrl.dispose();
    _expCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      showSehatiSnackBar(
        context,
        'Periksa kembali isian yang ditandai merah.',
        isError: true,
      );
      return;
    }
    final result = Dokter(
      dokterId: widget.dokter?.dokterId ?? SehatiFormat.generateId('dr'),
      poliId: _poliId,
      nama: _namaCtrl.text.trim(),
      spesialisasi: _spesCtrl.text.trim(),
      nomorSip: _sipCtrl.text.trim(),
      pengalamanTahun: int.parse(_expCtrl.text.trim()),
      telepon: _hpCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      biaya: int.parse(_biayaCtrl.text.trim()),
      fotoPath: _clearFoto ? null : _fotoPath,
      aktif: _aktif,
    );
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.dokter != null;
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
                    Text(isEdit ? 'Ubah dokter' : 'Tambah dokter',
                        style: SehatiTheme.pageTitle),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: _pickDoctorPhoto,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                SehatiDokterAvatar(
                                  nama: _namaCtrl.text.isNotEmpty
                                      ? _namaCtrl.text
                                      : (widget.dokter?.nama ?? 'Dokter'),
                                  fotoPath: _clearFoto ? null : _fotoPath,
                                  width: 78,
                                  height: 90,
                                  radius: 16,
                                ),
                                Positioned(
                                  right: -6,
                                  bottom: -6,
                                  child: Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      color: SehatiColors.leafGreen,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                          color: SehatiColors.warmWhite,
                                          width: 2),
                                    ),
                                    child: const Icon(
                                      Icons.camera_alt_rounded,
                                      size: 14,
                                      color: SehatiColors.warmWhite,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextButton.icon(
                            onPressed: _pickDoctorPhoto,
                            icon: const Icon(Icons.photo_camera_outlined,
                                size: 18),
                            label: const Text('Ubah foto dokter'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    SehatiFormField(
                      label: 'Nama lengkap dan gelar',
                      requiredField: true,
                      child: TextFormField(
                        controller: _namaCtrl,
                        decoration:
                            const InputDecoration(hintText: 'dr. Maya Lestari'),
                        validator: (v) => (v == null || v.trim().length < 3)
                            ? 'Nama minimal 3 huruf'
                            : null,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SehatiFormField(
                      label: 'Nomor SIP',
                      requiredField: true,
                      helperText: 'Contoh: SIP-3273-2026-001',
                      child: TextFormField(
                        controller: _sipCtrl,
                        decoration: const InputDecoration(
                            hintText: 'SIP-3273-2026-001'),
                        validator: (v) => (v == null || v.trim().length < 4)
                            ? 'Nomor SIP wajib diisi'
                            : null,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SehatiFormField(
                      label: 'Poli layanan',
                      requiredField: true,
                      child: DropdownButtonFormField<String>(
                        initialValue: _poliId,
                        items: widget.controller.poliList
                            .map((p) => DropdownMenuItem(
                                  value: p.poliId,
                                  child: Text(p.nama),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _poliId = v);
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    SehatiFormField(
                      label: 'Spesialisasi',
                      requiredField: true,
                      child: TextFormField(
                        controller: _spesCtrl,
                        decoration:
                            const InputDecoration(hintText: 'Dokter Umum'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Spesialisasi wajib diisi'
                            : null,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: SehatiFormField(
                            label: 'Pengalaman (thn)',
                            requiredField: true,
                            child: TextFormField(
                              controller: _expCtrl,
                              keyboardType: TextInputType.number,
                              decoration:
                                  const InputDecoration(hintText: '5'),
                              validator: (v) {
                                final n = int.tryParse(v?.trim() ?? '');
                                if (n == null || n < 0) return 'Angka ≥ 0';
                                return null;
                              },
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SehatiFormField(
                            label: 'Tarif (Rp)',
                            requiredField: true,
                            child: TextFormField(
                              controller: _biayaCtrl,
                              keyboardType: TextInputType.number,
                              decoration:
                                  const InputDecoration(hintText: '50000'),
                              validator: (v) {
                                final n = int.tryParse(v?.trim() ?? '');
                                if (n == null || n < 0) return 'Angka ≥ 0';
                                return null;
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SehatiFormField(
                      label: 'Nomor ponsel',
                      helperText: 'Opsional — minimal 9 digit bila diisi.',
                      child: TextFormField(
                        controller: _hpCtrl,
                        keyboardType: TextInputType.phone,
                        decoration:
                            const InputDecoration(hintText: '0812 8888 1200'),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return null;
                          final digits = v.replaceAll(RegExp(r'\D'), '');
                          if (digits.length < 9) {
                            return 'Minimal 9 digit angka';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    SehatiFormField(
                      label: 'Alamat surel',
                      helperText: 'Opsional.',
                      child: TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration:
                            const InputDecoration(hintText: 'maya@klinikku.id'),
                        validator: (v) {
                          final t = v?.trim() ?? '';
                          if (t.isEmpty) return null;
                          if (!t.contains('@') || !t.contains('.')) {
                            return 'Format surel belum valid';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('Status praktik aktif',
                          style: SehatiTheme.label),
                      subtitle: Text(
                        'Dokter nonaktif tidak muncul di alur reservasi pasien.',
                        style: SehatiTheme.caption.copyWith(fontSize: 12),
                      ),
                      value: _aktif,
                      activeTrackColor: SehatiColors.leafGreen,
                      onChanged: (v) => setState(() => _aktif = v),
                    ),
                    const SizedBox(height: 16),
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

/// A07–A08, A21, Dialog A27 · CRUD Jadwal Praktik + Pencarian + Hapus aman.
class AdminJadwalScreen extends StatefulWidget {
  const AdminJadwalScreen({super.key, required this.controller});

  final KlinikController controller;

  @override
  State<AdminJadwalScreen> createState() => _AdminJadwalScreenState();
}

class _AdminJadwalScreenState extends State<AdminJadwalScreen> {
  String _query = '';

  Future<void> _openForm([JadwalPraktik? existing]) async {
    if (widget.controller.dokterList.isEmpty) {
      showSehatiSnackBar(context, 'Tambahkan dokter terlebih dahulu.',
          isError: true);
      return;
    }
    final saved = await Navigator.push<JadwalPraktik>(
      context,
      MaterialPageRoute(
        builder: (_) => JadwalFormScreen(
          controller: widget.controller,
          jadwal: existing,
        ),
      ),
    );
    if (saved == null || !mounted) return;
    final res = await widget.controller.saveJadwal(saved);
    if (!mounted) return;
    showSehatiSnackBar(context, res.message, isError: !res.isOk);
  }

  Future<void> _deleteWithConfirm(JadwalPraktik jadwal) async {
    final doc = widget.controller.dokterById(jadwal.dokterId);
    final referenced = widget.controller.isJadwalReferenced(jadwal.jadwalId);
    final ok = await showSehatiConfirmDialog(
      context: context,
      title: referenced ? 'Nonaktifkan jadwal?' : 'Hapus jadwal praktik?',
      message: referenced
          ? 'Jadwal ${doc?.nama ?? ''} (${jadwal.rentangJam}) sudah memiliki reservasi sehingga dinonaktifkan agar riwayat tetap utuh.'
          : 'Jadwal ${doc?.nama ?? ''} (${jadwal.rentangJam}) akan dihapus permanen.',
      confirmLabel: referenced ? 'Nonaktifkan' : 'Ya, hapus jadwal',
      destructive: true,
    );
    if (!ok || !mounted) return;
    final idx = widget.controller.jadwalList.indexOf(jadwal);
    final res = await widget.controller.deleteJadwal(jadwal.jadwalId);
    if (!mounted) return;
    showSehatiSnackBar(
      context,
      res.message,
      isError: !res.isOk,
      action: SnackBarAction(
        label: 'Batal',
        onPressed: () => widget.controller.restoreJadwal(jadwal, idx),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kata = _query.trim().toLowerCase();
    final all = widget.controller.jadwalList;
    final list = all.where((j) {
      if (kata.isEmpty) return true;
      final doc = widget.controller.dokterById(j.dokterId);
      final poli = doc != null ? widget.controller.poliById(doc.poliId) : null;
      return (doc?.nama.toLowerCase().contains(kata) ?? false) ||
          (poli?.nama.toLowerCase().contains(kata) ?? false) ||
          j.hari.toLowerCase().contains(kata);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: SehatiTheme.maxContentWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Jadwal praktik',
                                style: SehatiTheme.pageTitle),
                            Text(
                              '${list.length} jadwal · sinkron langsung ke reservasi pasien',
                              style: SehatiTheme.caption,
                            ),
                          ],
                        ),
                      ),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                        ),
                        onPressed: () => _openForm(),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Tambah'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search_rounded),
                      hintText: 'Cari dokter, poli, atau hari',
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              tooltip: 'Hapus pencarian',
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () => setState(() => _query = ''),
                            )
                          : null,
                    ),
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? EmptyStateView(
                  icon: Icons.event_busy_outlined,
                  title: all.isEmpty
                      ? 'Belum ada jadwal praktik'
                      : 'Jadwal tidak ditemukan',
                  message: all.isEmpty
                      ? 'Tekan Tambah untuk membuat jadwal baru.'
                      : 'Tidak ada jadwal yang cocok dengan "$_query".',
                  actionLabel:
                      all.isEmpty ? 'Tambah jadwal' : 'Tampilkan semua',
                  onAction: () =>
                      all.isEmpty ? _openForm() : setState(() => _query = ''),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 36),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final j = list[i];
                    final doc = widget.controller.dokterById(j.dokterId);
                    final poli = widget.controller.poliForJadwal(j);
                    final sisa = widget.controller.remainingKuotaForJadwal(j);
                    return Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                            maxWidth: SehatiTheme.maxContentWidth),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Dismissible(
                            key: ValueKey(j.jadwalId),
                            direction: DismissDirection.endToStart,
                            confirmDismiss: (_) async {
                              await _deleteWithConfirm(j);
                              return false;
                            },
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              decoration: BoxDecoration(
                                color: SehatiColors.errorBg,
                                borderRadius: BorderRadius.circular(
                                    SehatiTheme.radiusCard),
                              ),
                              child: const Icon(Icons.delete_outline_rounded,
                                  color: SehatiColors.errorFg),
                            ),
                            child: Card(
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(14),
                                leading: Container(
                                  width: 46,
                                  height: 46,
                                  decoration: BoxDecoration(
                                    color: SehatiColors.softMint,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.calendar_today_rounded,
                                    color: SehatiColors.leafGreen,
                                    size: 20,
                                  ),
                                ),
                                title: Text(doc?.nama ?? '-',
                                    style: SehatiTheme.bodyStrong),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${poli?.nama ?? '-'} · ${SehatiFormat.dateShort(j.tanggal)}',
                                      style: SehatiTheme.caption,
                                    ),
                                    Text(
                                      '${j.hari} · ${j.rentangJam}',
                                      style: SehatiTheme.caption,
                                    ),
                                    const SizedBox(height: 6),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 4,
                                      children: [
                                        StatusBadge.info(
                                            'Kuota ${j.kuota} · Sisa $sisa'),
                                        if (!j.aktif)
                                          StatusBadge.warning('Nonaktif'),
                                      ],
                                    ),
                                  ],
                                ),
                                trailing: IconButton(
                                  tooltip: 'Hapus jadwal',
                                  icon: const Icon(Icons.delete_outline_rounded,
                                      color: SehatiColors.errorFg),
                                  onPressed: () => _deleteWithConfirm(j),
                                ),
                                onTap: () => _openForm(j),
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
    );
  }
}

/// A08 · Formulir tambah & ubah jadwal praktik.
class JadwalFormScreen extends StatefulWidget {
  const JadwalFormScreen({
    super.key,
    required this.controller,
    this.jadwal,
    this.initialDokterId,
  });

  final KlinikController controller;
  final JadwalPraktik? jadwal;
  final String? initialDokterId;

  @override
  State<JadwalFormScreen> createState() => _JadwalFormScreenState();
}

class _JadwalFormScreenState extends State<JadwalFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _hariCtrl = TextEditingController();
  final _mulaiCtrl = TextEditingController();
  final _selesaiCtrl = TextEditingController();
  final _kuotaCtrl = TextEditingController();
  late String _dokterId;
  DateTime _tanggal = DateTime.now();
  bool _aktif = true;

  @override
  void initState() {
    super.initState();
    final j = widget.jadwal;
    if (j != null) {
      _dokterId = j.dokterId;
      _hariCtrl.text = j.hari;
      _mulaiCtrl.text = j.jamMulai;
      _selesaiCtrl.text = j.jamSelesai;
      _kuotaCtrl.text = '${j.kuota}';
      _tanggal = j.tanggal;
      _aktif = j.aktif;
    } else {
      _dokterId = widget.initialDokterId ??
          widget.controller.dokterList.first.dokterId;
      _hariCtrl.text = 'Senin–Sabtu';
      _mulaiCtrl.text = '08.00';
      _selesaiCtrl.text = '12.00';
      _kuotaCtrl.text = '24';
    }
  }

  @override
  void dispose() {
    _hariCtrl.dispose();
    _mulaiCtrl.dispose();
    _selesaiCtrl.dispose();
    _kuotaCtrl.dispose();
    super.dispose();
  }

  bool _isValidTime(String raw) =>
      RegExp(r'^([01]\d|2[0-3])[.:][0-5]\d$').hasMatch(raw.trim());

  int _minutesOf(String raw) {
    final parts = raw.trim().split(RegExp(r'[.:]'));
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      showSehatiSnackBar(
        context,
        'Periksa kembali isian yang ditandai merah.',
        isError: true,
      );
      return;
    }
    if (_minutesOf(_selesaiCtrl.text) <= _minutesOf(_mulaiCtrl.text)) {
      showSehatiSnackBar(
        context,
        'Jam selesai harus lebih akhir daripada jam mulai.',
        isError: true,
      );
      return;
    }
    final res = JadwalPraktik(
      jadwalId: widget.jadwal?.jadwalId ?? SehatiFormat.generateId('j'),
      dokterId: _dokterId,
      hari: _hariCtrl.text.trim(),
      tanggal: DateTime(_tanggal.year, _tanggal.month, _tanggal.day),
      jamMulai: _mulaiCtrl.text.trim(),
      jamSelesai: _selesaiCtrl.text.trim(),
      kuota: int.parse(_kuotaCtrl.text.trim()),
      aktif: _aktif,
    );
    Navigator.pop(context, res);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.jadwal != null;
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
                    Text(isEdit ? 'Ubah jadwal' : 'Tambah jadwal',
                        style: SehatiTheme.pageTitle),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SehatiFormField(
                      label: 'Dokter',
                      requiredField: true,
                      child: DropdownButtonFormField<String>(
                        initialValue: _dokterId,
                        items: widget.controller.dokterList
                            .map((d) => DropdownMenuItem(
                                  value: d.dokterId,
                                  child: Text(d.nama),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _dokterId = v);
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    SehatiFormField(
                      label: 'Hari praktik',
                      requiredField: true,
                      helperText: 'Contoh: Senin–Sabtu atau Senin',
                      child: TextFormField(
                        controller: _hariCtrl,
                        decoration:
                            const InputDecoration(hintText: 'Senin–Sabtu'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Hari wajib diisi'
                            : null,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SehatiFormField(
                      label: 'Tanggal praktik',
                      requiredField: true,
                      child: InkWell(
                        borderRadius:
                            BorderRadius.circular(SehatiTheme.radiusControl),
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _tanggal,
                            firstDate: DateTime(2025),
                            lastDate: DateTime(2030),
                          );
                          if (picked != null) setState(() => _tanggal = picked);
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            suffixIcon:
                                Icon(Icons.calendar_today_outlined, size: 18),
                          ),
                          child: Text(SehatiFormat.dateLong(_tanggal)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: SehatiFormField(
                            label: 'Jam mulai',
                            requiredField: true,
                            helperText: 'Format JJ.mm',
                            child: TextFormField(
                              controller: _mulaiCtrl,
                              decoration:
                                  const InputDecoration(hintText: '08.00'),
                              validator: (v) => _isValidTime(v ?? '')
                                  ? null
                                  : 'Contoh 08.00',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SehatiFormField(
                            label: 'Jam selesai',
                            requiredField: true,
                            helperText: 'Format JJ.mm',
                            child: TextFormField(
                              controller: _selesaiCtrl,
                              decoration:
                                  const InputDecoration(hintText: '12.00'),
                              validator: (v) => _isValidTime(v ?? '')
                                  ? null
                                  : 'Contoh 12.00',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SehatiFormField(
                      label: 'Kuota pasien',
                      requiredField: true,
                      helperText: 'Minimal 1 pasien per sesi praktik.',
                      child: TextFormField(
                        controller: _kuotaCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(hintText: '24'),
                        validator: (v) {
                          final n = int.tryParse(v?.trim() ?? '');
                          if (n == null || n < 1) return 'Minimal 1';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('Jadwal aktif', style: SehatiTheme.label),
                      value: _aktif,
                      activeTrackColor: SehatiColors.leafGreen,
                      onChanged: (v) => setState(() => _aktif = v),
                    ),
                    const SizedBox(height: 16),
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

/// A09 · Referensi Data Poli (read-only sesuai F2).
class AdminPoliScreen extends StatelessWidget {
  const AdminPoliScreen({super.key, required this.controller});

  final KlinikController controller;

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
                    Text('Data poli', style: SehatiTheme.pageTitle),
                    const SizedBox(height: 10),
              const InfoBanner(
                icon: Icons.info_outline_rounded,
                text:
                    'Daftar poli layanan aktif di Klinik Sehati. Nomor antrean dimulai ulang setiap tanggal untuk masing-masing poli.',
              ),
              const SizedBox(height: 14),
              ...controller.poliList.map((p) {
                final docCount = controller.dokterList
                    .where((d) => d.poliId == p.poliId && d.aktif)
                    .length;
                final jadwalCount = controller.countJadwalForPoli(p.poliId);
                final visitCount = controller.countReservasiForPoli(p.poliId);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: SehatiColors.softMint,
                            foregroundColor: SehatiColors.leafGreen,
                            child: Text(
                              p.kodeAntrian,
                              style: SehatiTheme.sectionTitle
                                  .copyWith(color: SehatiColors.leafGreen),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.nama, style: SehatiTheme.bodyStrong),
                                Text(p.deskripsi, style: SehatiTheme.caption),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    StatusBadge.info(
                                        'Kode ${p.kodeAntrian}-001'),
                                    StatusBadge.success('$docCount dokter'),
                                    StatusBadge.info('$jadwalCount jadwal'),
                                    StatusBadge.warning(
                                        '$visitCount reservasi'),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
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
