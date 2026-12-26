import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../models/klinik_models.dart';
import '../../services/formatters.dart';
import '../../state/klinik_controller.dart';
import '../../widgets/sehati_widgets.dart';
import 'riwayat_screen.dart';

/// P11–P19 & P28 · Alur Reservasi 6 langkah terintegrasi:
/// Indikator progres **selalu tersemat di bagian paling atas** halaman.
/// 1. Identitas pasien (Baru / Lama + Verifikasi RM)
/// 2. Pilih Poli
/// 3. Pilih Dokter (foto besar, jadwal, tarif "Mulai dari...")
/// 4. Pilih Tahun, Bulan, Tanggal & Jam (dari jadwal DB, sembunyikan slot penuh)
/// 5. Pilih Penjamin (Umum / BPJS Kesehatan — tanpa nominal obat fiktif)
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
  static const _stepNames = [
    'Pasien',
    'Poli',
    'Dokter',
    'Jadwal',
    'Penjamin',
    'Konfirmasi',
  ];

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
  int? _filterYear;
  int? _filterMonth;
  JadwalPraktik? _selectedJadwal;
  String? _selectedJam;
  PenjaminType _penjamin = PenjaminType.umum;
  final _keluhanCtrl = TextEditingController();

  Reservasi? _created;
  String? _stepError;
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
        final jList = _availableSchedulesForDoctor(doc.dokterId);
        if (jList.isNotEmpty) {
          _applySelectedJadwal(jList.first);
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

  List<JadwalPraktik> _availableSchedulesForDoctor(String? dokterId) {
    final c = widget.controller;
    return c.activeJadwalList.where((j) {
      if (dokterId != null && j.dokterId != dokterId) return false;
      return c.availableSlotsForJadwal(j).isNotEmpty;
    }).toList()
      ..sort((a, b) {
        final d = a.tanggal.compareTo(b.tanggal);
        return d != 0 ? d : a.jamMulai.compareTo(b.jamMulai);
      });
  }

  void _applySelectedJadwal(JadwalPraktik j) {
    final slots = widget.controller.availableSlotsForJadwal(j);
    _selectedJadwal = j;
    _filterYear = j.tanggal.year;
    _filterMonth = j.tanggal.month;
    _selectedJam = slots.isNotEmpty ? slots.first : null;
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
        _rmMessage =
            'Nomor rekam medis "$raw" tidak ditemukan. Periksa kembali.';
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
      setState(() => _stepError = 'Lengkapi seluruh kolom identitas wajib.');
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
      setState(() => _stepError = res.message);
      return;
    }
    setState(() {
      _stepError = null;
      _verifiedPasien = widget.controller.currentPasienProfile;
      _step = _selectedDokter != null ? 4 : (_poliId != null ? 3 : 2);
    });
  }

  void _validateAndAdvanceFromStep4() {
    if (_selectedJadwal == null) {
      setState(() => _stepError = 'Pilih tanggal jadwal praktik terlebih dahulu.');
      return;
    }
    final slots = widget.controller.availableSlotsForJadwal(_selectedJadwal!);
    if (slots.isEmpty) {
      setState(() => _stepError =
          'Jadwal ini sudah penuh. Silakan pilih tanggal lain.');
      return;
    }
    if (_selectedJam == null || !slots.contains(_selectedJam)) {
      setState(() => _stepError = 'Pilih jam kunjungan yang tersedia.');
      return;
    }
    setState(() {
      _stepError = null;
      _step = 5;
    });
  }

  Future<void> _confirmReservasi() async {
    final jadwal = _selectedJadwal;
    final jam = _selectedJam;
    if (_verifiedPasien == null) {
      setState(() => _stepError = 'Identitas pasien belum lengkap.');
      return;
    }
    if (jadwal == null || jam == null) {
      setState(() => _stepError = 'Pilih jadwal dan jam kunjungan terlebih dahulu.');
      return;
    }
    setState(() {
      _saving = true;
      _stepError = null;
    });
    final res = await widget.controller.createReservasi(
      jadwal: jadwal,
      tanggal: jadwal.tanggal,
      jam: jam,
      penjamin: _penjamin,
      keluhan: _keluhanCtrl.text,
      pasienOverride: _verifiedPasien,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (!res.isOk) {
      setState(() => _stepError = res.message);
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
      _stepError = null;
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

    return Column(
      children: [
        // Indikator langkah SELALU berada di bagian paling atas halaman (sticky)
        Container(
          color: SehatiColors.ivory,
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: SehatiTheme.maxContentWidth),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: sehatiCardDecoration(
                  color: SehatiColors.warmWhite,
                  borderColor: SehatiColors.cardBorder,
                  radius: 14,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        if (showBack) ...[
                          SehatiBackButton(onPressed: _goBackStep),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'LANGKAH $_step DARI 6 · ${_stepNames[_step - 1].toUpperCase()}',
                                style: SehatiTheme.eyebrow
                                    .copyWith(fontSize: 11.5),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: List.generate(6, (i) {
                                  final done = i < _step;
                                  return Expanded(
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 260),
                                      margin: EdgeInsets.only(
                                          right: i == 5 ? 0 : 5),
                                      height: 6,
                                      decoration: BoxDecoration(
                                        color: done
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
                  ],
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: ResponsiveBody(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 36),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                switchInCurve: Curves.easeOutCubic,
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.03, 0),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(
                  key: ValueKey('res-step-$_step-$_patientMode'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_stepError != null) ...[
                        InfoBanner(
                          icon: Icons.error_outline_rounded,
                          text: _stepError!,
                          foreground: SehatiColors.errorFg,
                          background: SehatiColors.errorBg,
                        ),
                        const SizedBox(height: 12),
                      ],
                      switch (_step) {
                        1 => _buildStep1Pasien(),
                        2 => _buildStep2Poli(),
                        3 => _buildStep3Dokter(),
                        4 => _buildStep4Jadwal(),
                        5 => _buildStep5Penjamin(),
                        _ => _buildStep6Konfirmasi(),
                      },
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
                      'Nomor rekam medis tetap sama untuk seluruh kunjungan Anda di Klinik Sehati.',
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _saveDataBaru,
                  child: const Text('Simpan dan lanjutkan'),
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
                    ? () => setState(() =>
                        _stepError = 'Verifikasi nomor RM terlebih dahulu.')
                    : () => setState(() {
                          _stepError = null;
                          _step = _selectedDokter != null
                              ? 4
                              : (_poliId != null ? 3 : 2);
                        }),
                child: const Text('Lanjut pilih layanan'),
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
                'Profil aktif: ${_verifiedPasien!.nama} (${_verifiedPasien!.nomorRm}). Data riwayat tersambung otomatis.',
            foreground: SehatiColors.successFg,
            background: SehatiColors.successBg,
          ),
          const SizedBox(height: 12),
        ],
        _ChoiceCard(
          icon: Icons.person_add_alt_1_rounded,
          title: 'Pasien baru',
          subtitle: 'Belum memiliki atau ingin melengkapi data identitas.',
          onTap: () => setState(() {
            _stepError = null;
            _patientMode = 'baru';
          }),
        ),
        const SizedBox(height: 10),
        _ChoiceCard(
          icon: Icons.badge_rounded,
          title: 'Pasien lama',
          subtitle: 'Sudah memiliki nomor rekam medis di Klinik Sehati.',
          onTap: () => setState(() {
            _stepError = null;
            _patientMode = 'lama';
          }),
        ),
        const SizedBox(height: 14),
        const InfoBanner(
          icon: Icons.info_outline_rounded,
          text: 'Setiap kunjungan baru tersimpan sebagai riwayat terpisah dengan nomor RM yang sama.',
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
                  _stepError = null;
                  if (_poliId != p.poliId) {
                    _selectedDokter = null;
                    _selectedJadwal = null;
                    _selectedJam = null;
                  }
                  _poliId = p.poliId;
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
                          color: SehatiColors.leafGreen),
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
          'Dokter berpengalaman sesuai poli pilihan Anda.',
          style: SehatiTheme.caption,
        ),
        const SizedBox(height: 12),
        if (_poliId != null) ...[
          Container(
            height: 42,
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
            final jadwalList = _availableSchedulesForDoctor(d.dokterId);
            final hasSlot = jadwalList.isNotEmpty;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                color: _selectedDokter?.dokterId == d.dokterId
                    ? SehatiColors.softMint
                    : SehatiColors.warmWhite,
                child: InkWell(
                  borderRadius: BorderRadius.circular(SehatiTheme.radiusCard),
                  onTap: !hasSlot
                      ? () => setState(() => _stepError =
                          '${d.nama} belum memiliki jadwal dengan kuota tersedia.')
                      : () => setState(() {
                            _stepError = null;
                            _selectedDokter = d;
                            _applySelectedJadwal(jadwalList.first);
                            _step = 4;
                          }),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SehatiDokterAvatar(
                          nama: d.nama,
                          fotoPath: d.fotoPath,
                          width: 64,
                          height: 78,
                          radius: 14,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(d.nama, style: SehatiTheme.bodyStrong),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    '${d.spesialisasi} · ${d.pengalamanTahun} thn',
                                    style: SehatiTheme.caption
                                        .copyWith(fontSize: 12.5),
                                  ),
                                  SehatiRatingChip(
                                    rating: widget.controller
                                        .avgRatingForDokter(d.dokterId),
                                    count: widget.controller
                                        .ulasanForDokter(d.dokterId)
                                        .length,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                hasSlot
                                    ? '${jadwalList.first.hari} · ${jadwalList.first.rentangJam}'
                                    : 'Jadwal penuh / belum tersedia',
                                style: SehatiTheme.caption.copyWith(
                                  fontSize: 12,
                                  color: hasSlot
                                      ? SehatiColors.forestInk
                                      : SehatiColors.warningFg,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Text(
                                      'Mulai ${SehatiFormat.rupiah(d.biaya)}',
                                      style: SehatiTheme.label.copyWith(
                                        fontSize: 12.5,
                                        color: SehatiColors.leafGreen,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  hasSlot
                                      ? StatusBadge.success(
                                          '${jadwalList.length} jadwal')
                                      : StatusBadge.warning('Penuh'),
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
            );
          }),
      ],
    );
  }

  Widget _buildStep4Jadwal() {
    final doc = _selectedDokter;
    final allAvailable = _availableSchedulesForDoctor(doc?.dokterId);

    // Kumpulkan Tahun & Bulan unik dari jadwal tersedia di database
    final years = allAvailable.map((j) => j.tanggal.year).toSet().toList()
      ..sort();
    final activeYear =
        years.contains(_filterYear) ? _filterYear : (years.isEmpty ? null : years.first);
    final months = allAvailable
        .where((j) => activeYear == null || j.tanggal.year == activeYear)
        .map((j) => j.tanggal.month)
        .toSet()
        .toList()
      ..sort();
    final activeMonth = months.contains(_filterMonth)
        ? _filterMonth
        : (months.isEmpty ? null : months.first);

    final filteredDates = allAvailable.where((j) {
      if (activeYear != null && j.tanggal.year != activeYear) return false;
      if (activeMonth != null && j.tanggal.month != activeMonth) return false;
      return true;
    }).toList();

    final availableSlots = _selectedJadwal != null
        ? widget.controller.availableSlotsForJadwal(_selectedJadwal!)
        : const <String>[];

    const monthNames = [
      '',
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Pilih waktu kunjungan', style: SehatiTheme.pageTitle),
        Text(
          doc != null
              ? '${doc.nama} · hanya menampilkan jadwal & jam yang tersedia.'
              : 'Atur jadwal sesuai ketersediaan praktik.',
          style: SehatiTheme.caption,
        ),
        const SizedBox(height: 14),
        if (allAvailable.isEmpty)
          EmptyStateView(
            icon: Icons.event_busy_outlined,
            title: 'Tidak ada jadwal tersedia',
            message:
                'Seluruh jadwal dokter ini sedang penuh atau belum diaktifkan oleh admin.',
            actionLabel: 'Pilih dokter lain',
            onAction: () => setState(() => _step = 3),
          )
        else ...[
          // Pemilih Tahun & Bulan seragam
          Row(
            children: [
              Expanded(
                child: SehatiFormField(
                  label: 'Tahun',
                  requiredField: true,
                  child: DropdownButtonFormField<int>(
                    initialValue: activeYear,
                    items: years
                        .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
                        .toList(),
                    onChanged: (y) {
                      if (y == null) return;
                      setState(() {
                        _filterYear = y;
                        _filterMonth = null;
                        final match = allAvailable
                            .where((j) => j.tanggal.year == y)
                            .toList();
                        if (match.isNotEmpty) {
                          _applySelectedJadwal(match.first);
                        }
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: SehatiFormField(
                  label: 'Bulan',
                  requiredField: true,
                  child: DropdownButtonFormField<int>(
                    initialValue: activeMonth,
                    items: months
                        .map((m) =>
                            DropdownMenuItem(value: m, child: Text(monthNames[m])))
                        .toList(),
                    onChanged: (m) {
                      if (m == null) return;
                      setState(() {
                        _filterMonth = m;
                        final match = allAvailable
                            .where((j) =>
                                j.tanggal.year == activeYear &&
                                j.tanggal.month == m)
                            .toList();
                        if (match.isNotEmpty) {
                          _applySelectedJadwal(match.first);
                        }
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text('Tanggal praktik tersedia', style: SehatiTheme.label),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: filteredDates.map((j) {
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
                      SehatiFormat.dateLong(j.tanggal),
                      style: SehatiTheme.bodyStrong.copyWith(fontSize: 12.5),
                    ),
                    Text(
                      '${j.rentangJam} · Sisa $sisa kuota',
                      style: SehatiTheme.caption.copyWith(
                        fontSize: 11.5,
                        color: SehatiColors.leafGreen,
                      ),
                    ),
                  ],
                ),
                onSelected: (_) => setState(() {
                  _stepError = null;
                  _applySelectedJadwal(j);
                }),
              );
            }).toList(),
          ),
          if (_selectedJadwal != null) ...[
            const SizedBox(height: 18),
            Text('Pilih jam kunjungan tersedia', style: SehatiTheme.label),
            const SizedBox(height: 8),
            if (availableSlots.isEmpty)
              const InfoBanner(
                icon: Icons.event_busy_outlined,
                text: 'Semua jam pada tanggal ini sudah penuh. Pilih tanggal lain.',
                foreground: SehatiColors.warningFg,
                background: SehatiColors.warningBg,
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: availableSlots.map((slot) {
                  final selected = _selectedJam == slot;
                  return ChoiceChip(
                    selected: selected,
                    selectedColor: SehatiColors.leafGreen,
                    labelStyle: SehatiTheme.button.copyWith(
                      fontSize: 13.5,
                      color: selected
                          ? SehatiColors.warmWhite
                          : SehatiColors.forestInk,
                    ),
                    label: Text(slot),
                    onSelected: (_) => setState(() {
                      _stepError = null;
                      _selectedJam = slot;
                    }),
                  );
                }).toList(),
              ),
            const SizedBox(height: 16),
            SehatiFormField(
              label: 'Keluhan singkat',
              helperText: 'Opsional — membantu petugas menyiapkan pemeriksaan.',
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
              onPressed: _validateAndAdvanceFromStep4,
              child: const Text('Lanjutkan'),
            ),
          ],
        ],
      ],
    );
  }

  Widget _buildStep5Penjamin() {
    final biayaPeriksa = _selectedDokter?.biaya ?? 50000;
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
          subtitle: 'Bayar dengan QRIS atau tunai di loket setelah pemeriksaan.',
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
                  Text('Estimasi tarif pemeriksaan',
                      style: SehatiTheme.sectionTitle),
                  const SizedBox(height: 8),
                  KeyValueRow(
                    label: 'Biaya pemeriksaan mulai dari',
                    value: SehatiFormat.rupiah(biayaPeriksa),
                    valueColor: SehatiColors.leafGreen,
                    strong: true,
                  ),
                  KeyValueRow(
                    label: 'Biaya obat',
                    value: 'Dihitung setelah pemeriksaan',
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
              'Total akhir dihitung berdasarkan pemeriksaan dokter dan obat resep yang benar-benar diberikan.',
        ),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: () => setState(() {
            _stepError = null;
            _step = 6;
          }),
          child: Text('Lanjutkan · ${_penjamin.shortLabel}'),
        ),
      ],
    );
  }

  Widget _buildStep6Konfirmasi() {
    final poli = widget.controller.poliById(_poliId ?? '');
    final doc = _selectedDokter;
    final jadwal = _selectedJadwal;
    final biayaPeriksa = doc?.biaya ?? 50000;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Periksa reservasi', style: SehatiTheme.pageTitle),
        Text('Pastikan data Anda sudah sesuai sebelum konfirmasi.',
            style: SehatiTheme.caption),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_verifiedPasien?.nama ?? '-',
                    style: SehatiTheme.sectionTitle),
                Text(_verifiedPasien?.nomorRm ?? '-',
                    style: SehatiTheme.eyebrow),
                const Divider(height: 22),
                KeyValueRow(label: 'Poli', value: poli?.nama ?? '-'),
                KeyValueRow(label: 'Dokter', value: doc?.nama ?? '-'),
                KeyValueRow(
                  label: 'Tanggal',
                  value: jadwal != null
                      ? SehatiFormat.dateLong(jadwal.tanggal)
                      : '-',
                ),
                KeyValueRow(label: 'Jam', value: _selectedJam ?? '-'),
                KeyValueRow(label: 'Penjamin', value: _penjamin.label),
                if (_keluhanCtrl.text.trim().isNotEmpty)
                  KeyValueRow(
                      label: 'Keluhan', value: _keluhanCtrl.text.trim()),
                const Divider(height: 22),
                KeyValueRow(
                  label: 'Biaya pemeriksaan',
                  value: _penjamin == PenjaminType.bpjs
                      ? 'Rp0 (BPJS)'
                      : 'Mulai ${SehatiFormat.rupiah(biayaPeriksa)}',
                  valueColor: SehatiColors.leafGreen,
                  strong: true,
                ),
                if (_penjamin == PenjaminType.umum)
                  KeyValueRow(
                    label: 'Biaya obat',
                    value: 'Sesuai resep pasca periksa',
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const InfoBanner(
          icon: Icons.notifications_active_outlined,
          text:
              'Nomor antrean diterbitkan per poli & tanggal. Pengingat dijadwalkan otomatis 15 menit sebelum kunjungan.',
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
            const SizedBox(height: 8),
            Center(
              child: Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: SehatiColors.softMint,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Icon(Icons.check_circle_rounded,
                    size: 40, color: SehatiColors.leafGreen),
              ),
            ),
            const SizedBox(height: 12),
            Text('Reservasi berhasil!',
                textAlign: TextAlign.center, style: SehatiTheme.pageTitle),
            Text(
              'Simpan dan tunjukkan nomor antrean Anda saat tiba di klinik.',
              textAlign: TextAlign.center,
              style: SehatiTheme.caption,
            ),
            const SizedBox(height: 18),
            Container(
              decoration: sehatiCardDecoration(),
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text('NOMOR ANTREAN ANDA', style: SehatiTheme.eyebrow),
                  const SizedBox(height: 8),
                  Text(
                    res.nomorAntrean,
                    textAlign: TextAlign.center,
                    style: SehatiTheme.pageTitle.copyWith(
                      fontSize: 54,
                      fontWeight: FontWeight.w700,
                      color: SehatiColors.leafGreen,
                      height: 1.05,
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
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: widget.onCompleted,
              icon: const Icon(Icons.queue_outlined),
              label: const Text('Pantau antrean sekarang'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DetailKunjunganScreen(
                    controller: widget.controller,
                    reservasiId: res.reservasiId,
                    onBuatReservasiLagi: widget.onBackHome,
                  ),
                ),
              ),
              icon: const Icon(Icons.assignment_outlined),
              label: const Text('Lihat detail kunjungan'),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: widget.onBackHome,
              child: const Text('Ke beranda'),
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
          color: selected ? SehatiColors.leafGreen : SehatiColors.cardBorder,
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
