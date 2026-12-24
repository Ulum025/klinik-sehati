import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../models/klinik_models.dart';
import '../../services/formatters.dart';
import '../../state/klinik_controller.dart';
import '../../widgets/sehati_widgets.dart';

/// P11–P19 & P28 · Alur Reservasi 6 langkah:
/// 1. Status pasien (Baru / Lama + Verifikasi RM)
/// 2. Pilih Poli
/// 3. Pilih Dokter (pencarian F4)
/// 4. Pilih Jadwal & Jam (validasi kuota)
/// 5. Pilih Penjamin (Umum / BPJS Kesehatan)
/// 6. Konfirmasi & Tiket Nomor Antrean (P19)
class ReservasiFlowScreen extends StatefulWidget {
  const ReservasiFlowScreen({
    super.key,
    required this.controller,
    this.initialPoliId,
    this.initialDokterId,
    required this.onCompleted,
    required this.onBackHome,
  });

  final KlinikController controller;
  final String? initialPoliId;
  final String? initialDokterId;
  final VoidCallback onCompleted;
  final VoidCallback onBackHome;

  @override
  State<ReservasiFlowScreen> createState() => _ReservasiFlowScreenState();
}

class _ReservasiFlowScreenState extends State<ReservasiFlowScreen> {
  int _step = 1; // 1..6, 7 = tiket berhasil
  String _patientMode = ''; // 'baru' | 'lama' | ''
  PasienProfile? _verifiedPasien;

  final _baruKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _nikCtrl = TextEditingController();
  final _alamatCtrl = TextEditingController();
  DateTime _tglLahir = DateTime(1990, 5, 11);
  String _gender = 'Perempuan';

  final _rmCtrl = TextEditingController();
  String? _rmMessage;
  bool _rmError = false;

  String? _poliId;
  Dokter? _selectedDokter;
  String _dokterQuery = '';
  JadwalPraktik? _selectedJadwal;
  String _selectedJam = '08.00';
  PenjaminType _penjamin = PenjaminType.umum;
  final _keluhanCtrl = TextEditingController();

  Reservasi? _created;
  String? _submitError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _poliId = widget.initialPoliId;
    if (widget.initialDokterId != null) {
      final doc = widget.controller.dokterById(widget.initialDokterId!);
      if (doc != null) {
        _selectedDokter = doc;
        _poliId ??= doc.poliId;
        final jList = widget.controller.activeJadwalList
            .where((j) => j.dokterId == doc.dokterId)
            .toList();
        if (jList.isNotEmpty) {
          _selectedJadwal = jList.first;
          _selectedJam = _slotsForJadwal(jList.first).first;
        }
      }
    }

    final profile = widget.controller.currentPasienProfile;
    if (profile != null) {
      _verifiedPasien = profile;
      _namaCtrl.text = profile.nama;
      _nikCtrl.text = profile.nik;
      _alamatCtrl.text = profile.alamat;
      _rmCtrl.text = profile.nomorRm;
      if (profile.tanggalLahir != null) _tglLahir = profile.tanggalLahir!;
      _gender = profile.jenisKelamin;
    }
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _nikCtrl.dispose();
    _alamatCtrl.dispose();
    _rmCtrl.dispose();
    _keluhanCtrl.dispose();
    super.dispose();
  }

  List<String> _slotsForJadwal(JadwalPraktik j) {
    final startHour =
        int.tryParse(j.jamMulai.split(RegExp(r'[:.]')).first) ?? 8;
    return List.generate(6, (i) {
      final h = startHour + (i ~/ 2);
      final m = (i % 2) * 30;
      return '${h.toString().padLeft(2, '0')}.${m.toString().padLeft(2, '0')}';
    });
  }

  Future<void> _verifyRm() async {
    final raw = _rmCtrl.text.trim();
    if (raw.isEmpty) {
      setState(() {
        _rmError = true;
        _rmMessage = 'Masukkan nomor rekam medis terlebih dahulu.';
        _verifiedPasien = null;
      });
      return;
    }
    final found = await widget.controller.findPasienByNomorRm(raw);
    if (!mounted) return;
    setState(() {
      if (found == null) {
        _rmError = true;
        _rmMessage = 'Nomor rekam medis "$raw" tidak ditemukan. Periksa kembali.';
        _verifiedPasien = null;
      } else {
        _rmError = false;
        _rmMessage =
            'Data ditemukan: ${found.nama} · ${SehatiFormat.ageYears(found.tanggalLahir)} thn · ${found.jenisKelamin}';
        _verifiedPasien = found;
      }
    });
  }

  Future<void> _saveDataBaru() async {
    if (!_baruKey.currentState!.validate()) {
      showSehatiSnackBar(
        context,
        'Periksa kembali isian yang ditandai merah.',
        isError: true,
      );
      return;
    }
    final res = await widget.controller.updatePasienDataBaru(
      nama: _namaCtrl.text,
      nik: _nikCtrl.text,
      tanggalLahir: _tglLahir,
      jenisKelamin: _gender,
      alamat: _alamatCtrl.text,
    );
    if (!mounted) return;
    if (!res.isOk) {
      showSehatiSnackBar(context, res.message, isError: true);
      return;
    }
    setState(() {
      _verifiedPasien = widget.controller.currentPasienProfile;
      _step = _selectedDokter != null
          ? 4
          : (_poliId != null ? 3 : 2);
    });
  }

  Future<void> _confirmReservasi() async {
    final jadwal = _selectedJadwal;
    if (jadwal == null) {
      setState(() => _submitError = 'Silakan pilih jadwal terlebih dahulu.');
      return;
    }
    setState(() {
      _saving = true;
      _submitError = null;
    });
    final res = await widget.controller.createReservasi(
      jadwal: jadwal,
      tanggal: jadwal.tanggal,
      jam: _selectedJam,
      penjamin: _penjamin,
      keluhan: _keluhanCtrl.text,
      pasienOverride: _verifiedPasien,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (!res.isOk) {
      setState(() => _submitError = res.message);
      showSehatiSnackBar(context, res.message, isError: true);
      return;
    }
    showSehatiSnackBar(context, res.message);
    setState(() {
      _created = res.data;
      _step = 7;
    });
  }

  void _goBackStep() {
    setState(() {
      _submitError = null;
      if (_step == 1 && _patientMode.isNotEmpty) {
        _patientMode = '';
      } else if (_step > 1) {
        _step--;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_step == 7 && _created != null) {
      return _buildSuccessTicket(_created!);
    }

    final showBack = _step > 1 || _patientMode.isNotEmpty;

    return SingleChildScrollView(
      child: ResponsiveBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (showBack)
                  IconButton(
                    tooltip: 'Langkah sebelumnya',
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: _goBackStep,
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('RESERVASI : $_step DARI 6',
                          style: SehatiTheme.eyebrow),
                      const SizedBox(height: 8),
                      Row(
                        children: List.generate(6, (i) {
                          final active = i < _step;
                          return Expanded(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 280),
                              margin: EdgeInsets.only(right: i == 5 ? 0 : 6),
                              height: 6,
                              decoration: BoxDecoration(
                                color: active
                                    ? SehatiColors.leafGreen
                                    : SehatiColors.softMint,
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              switchInCurve: Curves.easeOutCubic,
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.04, 0),
                    end: Offset.zero,
                  ).animate(anim),
                  child: child,
                ),
              ),
              child: KeyedSubtree(
                key: ValueKey('res-step-$_step-$_patientMode'),
                child: switch (_step) {
                  1 => _buildStep1Pasien(),
                  2 => _buildStep2Poli(),
                  3 => _buildStep3Dokter(),
                  4 => _buildStep4Jadwal(),
                  5 => _buildStep5Penjamin(),
                  _ => _buildStep6Konfirmasi(),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1Pasien() {
    if (_patientMode == 'baru') {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Form(
            key: _baruKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Data pasien baru', style: SehatiTheme.sectionTitle),
                Text('Isi data sesuai kartu identitas (KTP/KK).',
                    style: SehatiTheme.caption),
                const SizedBox(height: 16),
                SehatiFormField(
                  label: 'Nama lengkap',
                  requiredField: true,
                  child: TextFormField(
                    controller: _namaCtrl,
                    decoration:
                        const InputDecoration(hintText: 'Contoh: Subiartini'),
                    validator: (v) => (v == null || v.trim().length < 3)
                        ? 'Nama minimal 3 karakter'
                        : null,
                  ),
                ),
                const SizedBox(height: 14),
                SehatiFormField(
                  label: 'NIK',
                  requiredField: true,
                  helperText: 'Harus terdiri dari 16 digit angka sesuai KTP.',
                  child: TextFormField(
                    controller: _nikCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(hintText: '3273015105800004'),
                    validator: (v) {
                      final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                      if (digits.length != 16) return 'NIK harus 16 digit angka';
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 14),
                SehatiFormField(
                  label: 'Tanggal lahir',
                  requiredField: true,
                  child: InkWell(
                    borderRadius:
                        BorderRadius.circular(SehatiTheme.radiusControl),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _tglLahir,
                        firstDate: DateTime(1920),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) setState(() => _tglLahir = picked);
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        suffixIcon:
                            Icon(Icons.calendar_today_outlined, size: 18),
                      ),
                      child: Text(
                        '${SehatiFormat.dateLong(_tglLahir)} (${SehatiFormat.ageYears(_tglLahir)} tahun)',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SehatiFormField(
                  label: 'Jenis kelamin',
                  requiredField: true,
                  child: DropdownButtonFormField<String>(
                    initialValue: _gender,
                    items: const [
                      DropdownMenuItem(
                          value: 'Perempuan', child: Text('Perempuan')),
                      DropdownMenuItem(
                          value: 'Laki-laki', child: Text('Laki-laki')),
                    ],
                    onChanged: (v) =>
                        setState(() => _gender = v ?? 'Perempuan'),
                  ),
                ),
                const SizedBox(height: 14),
                SehatiFormField(
                  label: 'Alamat domisili',
                  requiredField: true,
                  child: TextFormField(
                    controller: _alamatCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                        hintText: 'Jl. Melati No. 12, Solo'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Alamat wajib diisi'
                        : null,
                  ),
                ),
                const SizedBox(height: 14),
                const InfoBanner(
                  icon: Icons.info_outline_rounded,
                  text:
                      'Nomor rekam medis berlaku seumur hidup untuk seluruh kunjungan Anda di Klinik Sehati.',
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _saveDataBaru,
                  child: const Text('Simpan dan lanjutkan'),
                ),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: () => setState(() => _patientMode = ''),
                  child: const Text('Pilih ulang status pasien'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_patientMode == 'lama') {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Pasien lama', style: SehatiTheme.sectionTitle),
              Text('Gunakan nomor rekam medis Anda untuk melanjutkan.',
                  style: SehatiTheme.caption),
              const SizedBox(height: 16),
              SehatiFormField(
                label: 'Nomor rekam medis',
                requiredField: true,
                helperText: 'Contoh: RM-2026-00124',
                child: TextField(
                  controller: _rmCtrl,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    hintText: 'RM-2026-00124',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _verifyRm,
                icon: const Icon(Icons.verified_outlined),
                label: const Text('Verifikasi nomor RM'),
              ),
              if (_rmMessage != null) ...[
                const SizedBox(height: 12),
                InfoBanner(
                  icon: _rmError
                      ? Icons.error_outline_rounded
                      : Icons.check_circle_outline_rounded,
                  text: _rmMessage!,
                  foreground:
                      _rmError ? SehatiColors.errorFg : SehatiColors.successFg,
                  background:
                      _rmError ? SehatiColors.errorBg : SehatiColors.successBg,
                ),
              ],
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _verifiedPasien == null
                    ? null
                    : () => setState(() {
                          _step = _selectedDokter != null
                              ? 4
                              : (_poliId != null ? 3 : 2);
                        }),
                child: const Text('Lanjut pilih layanan'),
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => setState(() => _patientMode = ''),
                child: const Text('Pilih ulang status pasien'),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Siapa yang berobat?', style: SehatiTheme.pageTitle),
        Text('Pilih status pasien untuk melanjutkan reservasi.',
            style: SehatiTheme.caption),
        const SizedBox(height: 16),
        if (_verifiedPasien != null) ...[
          InfoBanner(
            icon: Icons.verified_user_outlined,
            text:
                'Profil aktif: ${_verifiedPasien!.nama} (${_verifiedPasien!.nomorRm}). Pilih Pasien lama untuk langsung melanjutkan.',
            foreground: SehatiColors.successFg,
            background: SehatiColors.successBg,
          ),
          const SizedBox(height: 12),
        ],
        _ChoiceCard(
          icon: Icons.person_add_alt_1_rounded,
          title: 'Pasien baru',
          subtitle: 'Belum memiliki atau ingin melengkapi data identitas.',
          onTap: () => setState(() => _patientMode = 'baru'),
        ),
        const SizedBox(height: 10),
        _ChoiceCard(
          icon: Icons.badge_rounded,
          title: 'Pasien lama',
          subtitle: 'Sudah memiliki nomor rekam medis di Klinik Sehati.',
          onTap: () => setState(() => _patientMode = 'lama'),
        ),
        const SizedBox(height: 14),
        const InfoBanner(
          icon: Icons.info_outline_rounded,
          text: 'Nomor rekam medis berlaku seumur hidup.',
        ),
      ],
    );
  }

  Widget _buildStep2Poli() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Pilih poli', style: SehatiTheme.pageTitle),
        Text('Perawatan tepat untuk kebutuhan Anda.',
            style: SehatiTheme.caption),
        const SizedBox(height: 16),
        ...widget.controller.poliList.map(
          (p) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              color: _poliId == p.poliId
                  ? SehatiColors.softMint
                  : SehatiColors.warmWhite,
              child: InkWell(
                borderRadius: BorderRadius.circular(SehatiTheme.radiusCard),
                onTap: () => setState(() {
                  _poliId = p.poliId;
                  _selectedDokter = null;
                  _selectedJadwal = null;
                  _step = 3;
                }),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: SehatiColors.softMint,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: SehatiPoliIcon(
                          kodeAntrian: p.kodeAntrian,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.nama, style: SehatiTheme.bodyStrong),
                            const SizedBox(height: 2),
                            Text(
                              '${p.deskripsi} · Kode ${p.kodeAntrian}-001',
                              style: SehatiTheme.caption,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded,
                          color: SehatiColors.forestInk),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStep3Dokter() {
    final kata = _dokterQuery.trim().toLowerCase();
    final dokterDiPoli = widget.controller.activeDokterList
        .where((d) =>
            (_poliId == null || d.poliId == _poliId) &&
            (kata.isEmpty ||
                d.nama.toLowerCase().contains(kata) ||
                d.spesialisasi.toLowerCase().contains(kata)))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Pilih dokter', style: SehatiTheme.pageTitle),
        const SizedBox(height: 4),
        Text(
          'Dokter berpengalaman, siap mendampingi.',
          style: SehatiTheme.body.copyWith(fontSize: 14),
        ),
        const SizedBox(height: 12),
        if (_poliId != null) ...[
          Container(
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: SehatiColors.softMint,
              borderRadius: BorderRadius.circular(SehatiTheme.radiusControl),
            ),
            child: Text(
              widget.controller.poliById(_poliId!)?.nama ?? 'Poli pilihan',
              style: SehatiTheme.label.copyWith(
                color: SehatiColors.leafGreen,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        TextField(
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search_rounded),
            hintText: 'Cari nama dokter atau spesialisasi',
            suffixIcon: _dokterQuery.isNotEmpty
                ? IconButton(
                    tooltip: 'Hapus kata kunci',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => setState(() => _dokterQuery = ''),
                  )
                : null,
          ),
          onChanged: (v) => setState(() => _dokterQuery = v),
        ),
        const SizedBox(height: 12),
        if (dokterDiPoli.isEmpty)
          EmptyStateView(
            icon: Icons.search_off_rounded,
            title: 'Dokter tidak ditemukan',
            message: kata.isEmpty
                ? 'Belum ada dokter aktif pada poli ini.'
                : 'Tidak ada dokter dengan kata "$_dokterQuery".',
            actionLabel: kata.isNotEmpty ? 'Reset pencarian' : 'Pilih poli lain',
            onAction: () => kata.isNotEmpty
                ? setState(() => _dokterQuery = '')
                : setState(() => _step = 2),
          )
        else
          ...dokterDiPoli.map((d) {
            final jadwalList = widget.controller.activeJadwalList
                .where((j) => j.dokterId == d.dokterId)
                .toList();
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                color: _selectedDokter?.dokterId == d.dokterId
                    ? SehatiColors.softMint
                    : SehatiColors.warmWhite,
                child: InkWell(
                  borderRadius: BorderRadius.circular(SehatiTheme.radiusCard),
                  onTap: () => setState(() {
                    _selectedDokter = d;
                    if (jadwalList.isNotEmpty) {
                      _selectedJadwal = jadwalList.first;
                      _selectedJam = _slotsForJadwal(jadwalList.first).first;
                    } else {
                      _selectedJadwal = null;
                    }
                    _step = 4;
                  }),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SehatiDokterAvatar(
                          nama: d.nama,
                          fotoPath: d.fotoPath,
                          width: 52,
                          height: 60,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(d.nama, style: SehatiTheme.bodyStrong),
                              const SizedBox(height: 4),
                              Text(
                                '${d.pengalamanTahun} tahun pengalaman · ${jadwalList.isNotEmpty ? '${jadwalList.first.jamMulai}–${jadwalList.first.jamSelesai}' : 'Belum ada jadwal'}',
                                style: SehatiTheme.body.copyWith(
                                  fontSize: 13,
                                  color: SehatiColors.forestInk,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                SehatiFormat.rupiah(d.biaya),
                                style: SehatiTheme.caption,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                jadwalList.isEmpty
                                    ? 'Belum ada jadwal'
                                    : 'Jadwal tersedia',
                                style: SehatiTheme.label.copyWith(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: jadwalList.isEmpty
                                      ? SehatiColors.warningFg
                                      : SehatiColors.leafGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildStep4Jadwal() {
    final doc = _selectedDokter;
    final jadwals = widget.controller.activeJadwalList
        .where((j) => doc == null || j.dokterId == doc.dokterId)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Pilih waktu kunjungan', style: SehatiTheme.pageTitle),
        Text(doc?.nama ?? 'Atur jadwal sesuai kenyamanan Anda.',
            style: SehatiTheme.caption),
        const SizedBox(height: 16),
        if (jadwals.isEmpty)
          EmptyStateView(
            icon: Icons.event_busy_outlined,
            title: 'Jadwal belum tersedia',
            message: 'Dokter ini belum memiliki jadwal praktik aktif.',
            actionLabel: 'Pilih dokter lain',
            onAction: () => setState(() => _step = 3),
          )
        else ...[
          Text('Tanggal praktik tersedia', style: SehatiTheme.label),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: jadwals.map((j) {
              final sisa = widget.controller.remainingKuotaForJadwal(j);
              final selected = _selectedJadwal?.jadwalId == j.jadwalId;
              return ChoiceChip(
                selected: selected,
                selectedColor: SehatiColors.softMint,
                label: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${SehatiFormat.dayShort(j.tanggal)}, ${SehatiFormat.dateCompact(j.tanggal)}',
                      style: SehatiTheme.bodyStrong.copyWith(fontSize: 13),
                    ),
                    Text(
                      sisa == 0
                          ? '${j.rentangJam} · Penuh'
                          : '${j.rentangJam} · Sisa $sisa',
                      style: SehatiTheme.caption.copyWith(
                        fontSize: 11.5,
                        color: sisa == 0
                            ? SehatiColors.errorFg
                            : SehatiColors.slateGreen,
                      ),
                    ),
                  ],
                ),
                onSelected: sisa == 0
                    ? null
                    : (_) => setState(() {
                          _selectedJadwal = j;
                          _selectedJam = _slotsForJadwal(j).first;
                        }),
              );
            }).toList(),
          ),
          if (_selectedJadwal != null) ...[
            const SizedBox(height: 18),
            Text('Pilih jam kunjungan', style: SehatiTheme.label),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _slotsForJadwal(_selectedJadwal!).map((slot) {
                final selected = _selectedJam == slot;
                return ChoiceChip(
                  selected: selected,
                  selectedColor: SehatiColors.leafGreen,
                  labelStyle: SehatiTheme.button.copyWith(
                    color: selected
                        ? SehatiColors.warmWhite
                        : SehatiColors.forestInk,
                  ),
                  label: Text(slot),
                  onSelected: (_) => setState(() => _selectedJam = slot),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            SehatiFormField(
              label: 'Keluhan singkat',
              helperText: 'Opsional — membantu petugas menyiapkan layanan.',
              child: TextField(
                controller: _keluhanCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'Contoh: kontrol rutin, demam ringan sejak kemarin',
                ),
              ),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () => setState(() => _step = 5),
              child: const Text('Lanjutkan'),
            ),
          ],
        ],
      ],
    );
  }

  Widget _buildStep5Penjamin() {
    final biayaPeriksa = _selectedDokter?.biaya ?? 50000;
    const biayaObat = 35000;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Metode penjamin', style: SehatiTheme.pageTitle),
        Text('Pilih penjamin untuk reservasi Anda.',
            style: SehatiTheme.caption),
        const SizedBox(height: 16),
        _ChoiceCard(
          icon: Icons.payments_outlined,
          title: 'Umum',
          subtitle: 'Bayar dengan QRIS atau tunai di loket setelah layanan.',
          selected: _penjamin == PenjaminType.umum,
          onTap: () => setState(() => _penjamin = PenjaminType.umum),
        ),
        const SizedBox(height: 10),
        _ChoiceCard(
          icon: Icons.health_and_safety_outlined,
          title: 'BPJS Kesehatan',
          subtitle: 'Gunakan kepesertaan BPJS aktif (tanpa tagihan loket).',
          selected: _penjamin == PenjaminType.bpjs,
          onTap: () => setState(() => _penjamin = PenjaminType.bpjs),
        ),
        const SizedBox(height: 14),
        if (_penjamin == PenjaminType.umum)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Perkiraan biaya', style: SehatiTheme.sectionTitle),
                  const SizedBox(height: 8),
                  KeyValueRow(
                      label: 'Konsultasi',
                      value: SehatiFormat.rupiah(biayaPeriksa)),
                  KeyValueRow(
                      label: 'Administrasi / Obat',
                      value: SehatiFormat.rupiah(biayaObat)),
                  const Divider(height: 18),
                  KeyValueRow(
                    label: 'Perkiraan total',
                    value: SehatiFormat.rupiah(biayaPeriksa + biayaObat),
                    strong: true,
                  ),
                ],
              ),
            ),
          )
        else
          const InfoBanner(
            icon: Icons.check_circle_outline_rounded,
            text:
                'Jika kepesertaan BPJS aktif dan layanan ditanggung, tidak ada tagihan di loket.',
            foreground: SehatiColors.successFg,
            background: SehatiColors.successBg,
          ),
        const SizedBox(height: 12),
        const InfoBanner(
          icon: Icons.info_outline_rounded,
          text:
              'Tidak perlu membayar saat reservasi. Tagihan terbit otomatis setelah pemeriksaan selesai.',
        ),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: () => setState(() => _step = 6),
          child: Text('Lanjutkan · ${_penjamin.shortLabel}'),
        ),
      ],
    );
  }

  Widget _buildStep6Konfirmasi() {
    final poli = widget.controller.poliById(_poliId ?? '');
    final doc = _selectedDokter;
    final jadwal = _selectedJadwal;
    final biaya =
        _penjamin == PenjaminType.bpjs ? 0 : (doc?.biaya ?? 50000) + 35000;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Periksa reservasi', style: SehatiTheme.pageTitle),
        Text('Pastikan data Anda sudah sesuai sebelum konfirmasi.',
            style: SehatiTheme.caption),
        const SizedBox(height: 16),
        if (_submitError != null) ...[
          InfoBanner(
            icon: Icons.error_outline_rounded,
            text: _submitError!,
            foreground: SehatiColors.errorFg,
            background: SehatiColors.errorBg,
          ),
          const SizedBox(height: 12),
        ],
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_verifiedPasien?.nama ?? '-',
                    style: SehatiTheme.sectionTitle),
                Text(_verifiedPasien?.nomorRm ?? '-',
                    style: SehatiTheme.caption),
                const Divider(height: 22),
                KeyValueRow(label: 'Poli', value: poli?.nama ?? '-'),
                KeyValueRow(label: 'Dokter', value: doc?.nama ?? '-'),
                KeyValueRow(
                  label: 'Tanggal',
                  value: jadwal != null
                      ? SehatiFormat.dateLong(jadwal.tanggal)
                      : '-',
                ),
                KeyValueRow(label: 'Jam', value: _selectedJam),
                KeyValueRow(label: 'Penjamin', value: _penjamin.label),
                if (_keluhanCtrl.text.trim().isNotEmpty)
                  KeyValueRow(
                      label: 'Keluhan', value: _keluhanCtrl.text.trim()),
                const Divider(height: 22),
                KeyValueRow(
                  label: 'Perkiraan biaya',
                  value: _penjamin == PenjaminType.bpjs
                      ? 'Rp0 (BPJS)'
                      : SehatiFormat.rupiah(biaya),
                  strong: true,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const InfoBanner(
          icon: Icons.notifications_active_outlined,
          text:
              'Nomor antrean diterbitkan per poli & tanggal. Pengingat lokal dijadwalkan otomatis 15 menit sebelum kunjungan.',
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: _saving ? null : _confirmReservasi,
          icon: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: SehatiColors.warmWhite,
                  ),
                )
              : const Icon(Icons.check_circle_outline_rounded),
          label: Text(_saving ? 'Menyimpan...' : 'Konfirmasi reservasi'),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: _saving ? null : () => setState(() => _step = 4),
          child: const Text('Ubah jadwal'),
        ),
      ],
    );
  }

  Widget _buildSuccessTicket(Reservasi res) {
    final poli = widget.controller.poliForReservasi(res);
    final doc = widget.controller.dokterForReservasi(res);
    final pasien = widget.controller.pasienById(res.pasienId);

    return SingleChildScrollView(
      child: ResponsiveBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 12),
            Center(
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: SehatiColors.softMint,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(Icons.check_circle_rounded,
                    size: 44, color: SehatiColors.leafGreen),
              ),
            ),
            const SizedBox(height: 16),
            Text('Reservasi berhasil!',
                textAlign: TextAlign.center, style: SehatiTheme.pageTitle),
            Text(
                'Tunjukkan nomor antrean Anda kepada petugas saat tiba di klinik.',
                textAlign: TextAlign.center,
                style: SehatiTheme.caption),
            const SizedBox(height: 20),
            Card(
              color: SehatiColors.warmWhite,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text('NOMOR ANTREAN ANDA', style: SehatiTheme.eyebrow),
                    const SizedBox(height: 6),
                    Text(
                      res.nomorAntrean,
                      style: SehatiTheme.pageTitle.copyWith(
                        fontSize: 42,
                        color: SehatiColors.leafGreen,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    StatusBadge.antrean(res.status),
                    const Divider(height: 26),
                    KeyValueRow(label: 'Pasien', value: pasien?.nama ?? '-'),
                    KeyValueRow(label: 'No. RM', value: pasien?.nomorRm ?? '-'),
                    KeyValueRow(label: 'Poli', value: poli?.nama ?? '-'),
                    KeyValueRow(label: 'Dokter', value: doc?.nama ?? '-'),
                    KeyValueRow(
                      label: 'Tanggal',
                      value: SehatiFormat.dateLong(res.tanggal),
                    ),
                    KeyValueRow(label: 'Jam', value: res.jam),
                    KeyValueRow(label: 'Penjamin', value: res.penjamin.label),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: widget.onCompleted,
              child: const Text('Pantau antrean'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: widget.onBackHome,
              child: const Text('Kembali ke beranda'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: selected ? SehatiColors.softMint : SehatiColors.warmWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SehatiTheme.radiusCard),
        side: BorderSide(
          color: selected ? SehatiColors.leafGreen : SehatiColors.softDivider,
          width: selected ? 1.6 : 1,
        ),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: selected ? SehatiColors.leafGreen : SehatiColors.softMint,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: selected ? SehatiColors.warmWhite : SehatiColors.leafGreen,
          ),
        ),
        title: Text(title, style: SehatiTheme.bodyStrong),
        subtitle: Text(subtitle, style: SehatiTheme.caption),
        trailing: Icon(
          selected ? Icons.check_circle_rounded : Icons.chevron_right_rounded,
          color: selected ? SehatiColors.leafGreen : SehatiColors.slateGreen,
        ),
        onTap: onTap,
      ),
    );
  }
}
