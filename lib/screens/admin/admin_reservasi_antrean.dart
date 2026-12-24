import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../models/klinik_models.dart';
import '../../services/formatters.dart';
import '../../state/klinik_controller.dart';
import '../../widgets/sehati_widgets.dart';
import 'admin_pembayaran_obat.dart';

/// A10 · Data reservasi (tab Reservasi admin — dengan pencarian & filter status).
class AdminReservasiScreen extends StatefulWidget {
  const AdminReservasiScreen({super.key, required this.controller});

  final KlinikController controller;

  @override
  State<AdminReservasiScreen> createState() => _AdminReservasiScreenState();
}

class _AdminReservasiScreenState extends State<AdminReservasiScreen> {
  String _query = '';
  AntreanStatus? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final kata = _query.trim().toLowerCase();
    final all = widget.controller.visibleReservasi;
    final list = all.where((r) {
      if (_statusFilter != null && r.status != _statusFilter) return false;
      if (kata.isEmpty) return true;
      final pasien =
          widget.controller.pasienById(r.pasienId)?.nama.toLowerCase() ?? '';
      final poli =
          widget.controller.poliForReservasi(r)?.nama.toLowerCase() ?? '';
      return r.nomorAntrean.toLowerCase().contains(kata) ||
          pasien.contains(kata) ||
          poli.contains(kata);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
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
                        child: TextField(
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.search_rounded),
                            hintText: 'Cari nomor, pasien, atau poli',
                            suffixIcon: _query.isNotEmpty
                                ? IconButton(
                                    tooltip: 'Hapus pencarian',
                                    icon: const Icon(Icons.close_rounded),
                                    onPressed: () =>
                                        setState(() => _query = ''),
                                  )
                                : null,
                          ),
                          onChanged: (v) => setState(() => _query = v),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 50),
                        ),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AdminAntreanScreen(
                                controller: widget.controller),
                          ),
                        ),
                        icon: const Icon(Icons.queue_rounded, size: 18),
                        label: const Text('Antrean'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          selected: _statusFilter == null,
                          selectedColor: SehatiColors.softMint,
                          label: Text('Semua (${all.length})'),
                          onSelected: (_) =>
                              setState(() => _statusFilter = null),
                        ),
                        const SizedBox(width: 8),
                        ...AntreanStatus.values.map((st) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                selected: _statusFilter == st,
                                selectedColor: SehatiColors.softMint,
                                label: Text(
                                    '${st.label} (${widget.controller.countByStatus(st)})'),
                                onSelected: (_) =>
                                    setState(() => _statusFilter = st),
                              ),
                            )),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? EmptyStateView(
                  icon: Icons.assignment_outlined,
                  title: all.isEmpty
                      ? 'Belum ada reservasi'
                      : 'Reservasi tidak ditemukan',
                  message: all.isEmpty
                      ? 'Reservasi yang dibuat pasien akan muncul di sini.'
                      : 'Ubah kata kunci atau reset filter status.',
                  actionLabel: all.isEmpty ? null : 'Reset filter',
                  onAction: all.isEmpty
                      ? null
                      : () => setState(() {
                            _query = '';
                            _statusFilter = null;
                          }),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final r = list[i];
                    final pasien = widget.controller.pasienById(r.pasienId);
                    final poli = widget.controller.poliForReservasi(r);
                    final doc = widget.controller.dokterForReservasi(r);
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
                              leading: Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: SehatiColors.softMint,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  r.nomorAntrean,
                                  style: SehatiTheme.bodyStrong.copyWith(
                                    color: SehatiColors.leafGreen,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              title: Text(pasien?.nama ?? '-',
                                  style: SehatiTheme.bodyStrong),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${poli?.nama ?? '-'} · ${doc?.nama ?? '-'}',
                                    style: SehatiTheme.caption,
                                  ),
                                  Text(
                                    '${SehatiFormat.dateCompact(r.tanggal)} · ${r.jam} · ${r.penjamin.shortLabel}',
                                    style: SehatiTheme.caption,
                                  ),
                                  const SizedBox(height: 6),
                                  StatusBadge.antrean(r.status),
                                ],
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AdminDetailReservasiScreen(
                                    controller: widget.controller,
                                    reservasiId: r.reservasiId,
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

/// A17 · Detail reservasi admin.
class AdminDetailReservasiScreen extends StatelessWidget {
  const AdminDetailReservasiScreen({
    super.key,
    required this.controller,
    required this.reservasiId,
  });

  final KlinikController controller;
  final String reservasiId;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final found = controller.reservasiList
            .where((r) => r.reservasiId == reservasiId)
            .toList();
        if (found.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail reservasi')),
            body: const EmptyStateView(
              icon: Icons.error_outline_rounded,
              title: 'Tidak ditemukan',
              message: 'Reservasi tidak tersedia.',
            ),
          );
        }
        final r = found.first;
        final pasien = controller.pasienById(r.pasienId);
        final poli = controller.poliForReservasi(r);
        final doc = controller.dokterForReservasi(r);
        final tagihan = controller.tagihanForReservasi(r.reservasiId);

        return Scaffold(
          appBar: AppBar(title: const Text('Detail reservasi')),
          body: SingleChildScrollView(
            child: ResponsiveBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('DETAIL : AKSES ADMIN', style: SehatiTheme.eyebrow),
                  const SizedBox(height: 6),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(r.nomorAntrean,
                                  style: SehatiTheme.pageTitle.copyWith(
                                      color: SehatiColors.leafGreen)),
                              StatusBadge.antrean(r.status),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SehatiQueueStepper(status: r.status),
                          const Divider(height: 24),
                          KeyValueRow(
                              label: 'Pasien', value: pasien?.nama ?? '-'),
                          KeyValueRow(
                              label: 'No. RM', value: pasien?.nomorRm ?? '-'),
                          KeyValueRow(label: 'Poli', value: poli?.nama ?? '-'),
                          KeyValueRow(
                              label: 'Dokter', value: doc?.nama ?? '-'),
                          KeyValueRow(
                            label: 'Tanggal',
                            value: SehatiFormat.dateLong(r.tanggal),
                          ),
                          KeyValueRow(label: 'Jam', value: r.jam),
                          KeyValueRow(
                              label: 'Penjamin', value: r.penjamin.label),
                          KeyValueRow(
                            label: 'Keluhan',
                            value: r.keluhan.isEmpty ? '-' : r.keluhan,
                          ),
                          KeyValueRow(
                              label: 'Status obat',
                              value: r.statusObat.label),
                          if (r.sudahDitutup)
                            KeyValueRow(
                              label: 'Ditutup pada',
                              value: SehatiFormat.dateTimeShort(r.ditutupAt!),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (r.status.next != null)
                    FilledButton.icon(
                      onPressed: () async {
                        final res = await controller
                            .advanceAntreanStatus(r.reservasiId);
                        if (!context.mounted) return;
                        showSehatiSnackBar(context, res.message,
                            isError: !res.isOk);
                      },
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: Text(
                        '${r.status.actionLabel} → ${r.status.next!.label}',
                      ),
                    )
                  else if (tagihan != null) ...[
                    FilledButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AdminTransaksiScreen(
                            controller: controller,
                            focusTagihanId: tagihan.tagihanId,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.receipt_long_rounded),
                      label: const Text('Kelola pembayaran & obat'),
                    ),
                  ],
                  const SizedBox(height: 10),
                  const InfoBanner(
                    icon: Icons.info_outline_rounded,
                    text:
                        'Status antrean hanya maju 1 tahap: Terdaftar → Dipanggil → Selesai. Verifikasi pembayaran tidak mengubah status antrean.',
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

/// A12 · Antrean admin + Dialog Filter A28–A31 (poli, dokter, tanggal).
class AdminAntreanScreen extends StatefulWidget {
  const AdminAntreanScreen({super.key, required this.controller});

  final KlinikController controller;

  @override
  State<AdminAntreanScreen> createState() => _AdminAntreanScreenState();
}

class _AdminAntreanScreenState extends State<AdminAntreanScreen> {
  String? _filterPoliId;
  String? _filterDokterId;
  DateTime? _filterDate;

  Future<void> _openFilterDialog() async {
    String? tempPoli = _filterPoliId;
    String? tempDoc = _filterDokterId;
    DateTime? tempDate = _filterDate;

    final applied = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Filter antrean'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SehatiFormField(
                label: 'Poli',
                child: DropdownButtonFormField<String?>(
                  initialValue: tempPoli,
                  items: [
                    const DropdownMenuItem(
                        value: null, child: Text('Semua poli')),
                    ...widget.controller.poliList.map(
                      (p) => DropdownMenuItem(
                        value: p.poliId,
                        child: Text(p.nama),
                      ),
                    ),
                  ],
                  onChanged: (v) => setLocal(() => tempPoli = v),
                ),
              ),
              const SizedBox(height: 12),
              SehatiFormField(
                label: 'Dokter',
                child: DropdownButtonFormField<String?>(
                  initialValue: tempDoc,
                  items: [
                    const DropdownMenuItem(
                        value: null, child: Text('Semua dokter')),
                    ...widget.controller.dokterList.map(
                      (d) => DropdownMenuItem(
                        value: d.dokterId,
                        child: Text(d.nama),
                      ),
                    ),
                  ],
                  onChanged: (v) => setLocal(() => tempDoc = v),
                ),
              ),
              const SizedBox(height: 12),
              SehatiFormField(
                label: 'Tanggal',
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: tempDate ?? DateTime.now(),
                      firstDate: DateTime(2025),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) setLocal(() => tempDate = picked);
                  },
                  icon: const Icon(Icons.calendar_today_outlined, size: 16),
                  label: Text(tempDate == null
                      ? 'Semua tanggal'
                      : SehatiFormat.dateLong(tempDate!)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                tempPoli = null;
                tempDoc = null;
                tempDate = null;
                Navigator.pop(ctx, true);
              },
              child: const Text('Atur ulang'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Terapkan'),
            ),
          ],
        ),
      ),
    );
    if (applied == true && mounted) {
      setState(() {
        _filterPoliId = tempPoli;
        _filterDokterId = tempDoc;
        _filterDate = tempDate;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final list = widget.controller.visibleReservasi.where((r) {
          if (_filterPoliId != null &&
              widget.controller.poliForReservasi(r)?.poliId != _filterPoliId) {
            return false;
          }
          if (_filterDokterId != null &&
              widget.controller.dokterForReservasi(r)?.dokterId !=
                  _filterDokterId) {
            return false;
          }
          if (_filterDate != null &&
              !SehatiFormat.isSameDay(r.tanggal, _filterDate!)) {
            return false;
          }
          return true;
        }).toList();

        return Scaffold(
          backgroundColor: SehatiColors.ivory,
          body: Column(
            children: [
              SehatiAppHeader(
                onBack: () => Navigator.pop(context),
                trailingActionLabel: 'Filter',
                onTrailingAction: _openFilterDialog,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Antrean admin', style: SehatiTheme.pageTitle),
                    const SizedBox(height: 2),
                    Text(
                      '${widget.controller.currentUser?.nama ?? 'Rani'} · Admin Klinik Sehati',
                      style: SehatiTheme.caption,
                    ),
                    const SizedBox(height: 12),
                    Material(
                      color: SehatiColors.softMint,
                      borderRadius:
                          BorderRadius.circular(SehatiTheme.radiusControl),
                      child: InkWell(
                        borderRadius:
                            BorderRadius.circular(SehatiTheme.radiusControl),
                        onTap: _openFilterDialog,
                        child: Container(
                          height: 46,
                          alignment: Alignment.center,
                          child: Text(
                            (_filterPoliId != null ||
                                    _filterDokterId != null ||
                                    _filterDate != null)
                                ? 'Filter aktif · ${list.length} antrean'
                                : 'Filter poli, dokter, tanggal',
                            style: SehatiTheme.label.copyWith(
                              color: SehatiColors.leafGreen,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: list.isEmpty
                    ? EmptyStateView(
                        icon: Icons.queue_outlined,
                        title: 'Tidak ada antrean cocok',
                        message:
                            'Ubah filter atau tunggu reservasi baru dari pasien.',
                        actionLabel: 'Atur ulang filter',
                        onAction: () => setState(() {
                          _filterPoliId = null;
                          _filterDokterId = null;
                          _filterDate = null;
                        }),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                        itemCount: list.length,
                        itemBuilder: (context, i) {
                          final r = list[i];
                          final pasien = widget.controller.pasienById(r.pasienId);
                          final doc = widget.controller.dokterForReservasi(r);
                          final poli = widget.controller.poliForReservasi(r);
                          return Align(
                            alignment: Alignment.topCenter,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                  maxWidth: SehatiTheme.maxContentWidth),
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 14),
                                child: Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Text('Nomor',
                                            style: SehatiTheme.caption),
                                        Text(
                                          r.nomorAntrean,
                                          style: SehatiTheme.pageTitle.copyWith(
                                            fontSize: 30,
                                            height: 1.15,
                                            color: SehatiColors.forestInk,
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        KeyValueRow(
                                          label: 'Pasien',
                                          value: pasien?.nama ?? '-',
                                        ),
                                        KeyValueRow(
                                          label: 'Poli / dokter',
                                          value:
                                              '${poli?.nama ?? '-'} · ${doc?.nama ?? '-'}',
                                        ),
                                        KeyValueRow(
                                          label: 'Jadwal',
                                          value: r.jam,
                                        ),
                                        KeyValueRow(
                                          label: 'Status',
                                          value: r.status.label,
                                          valueColor:
                                              r.status == AntreanStatus.selesai
                                                  ? SehatiColors.leafGreen
                                                  : r.status ==
                                                          AntreanStatus
                                                              .dipanggil
                                                      ? SehatiColors.warningFg
                                                      : SehatiColors.infoFg,
                                        ),
                                        if (r.status.next != null) ...[
                                          const SizedBox(height: 12),
                                          FilledButton(
                                            style: FilledButton.styleFrom(
                                              minimumSize:
                                                  const Size.fromHeight(48),
                                            ),
                                            onPressed: () async {
                                              final res = await widget
                                                  .controller
                                                  .advanceAntreanStatus(
                                                      r.reservasiId);
                                              if (!context.mounted) return;
                                              showSehatiSnackBar(
                                                  context, res.message,
                                                  isError: !res.isOk);
                                            },
                                            child: Text(
                                                r.status.actionLabel ??
                                                    'Lanjutkan'),
                                          ),
                                        ],
                                      ],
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
