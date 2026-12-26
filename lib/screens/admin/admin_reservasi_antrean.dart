import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../models/klinik_models.dart';
import '../../services/formatters.dart';
import '../../state/klinik_controller.dart';
import '../../widgets/sehati_widgets.dart';
import 'admin_master_screens.dart';
import 'admin_pasien_screens.dart';
import 'admin_pembayaran_obat.dart';

/// A10 · Data reservasi admin (modern, pencarian, filter status terhubung dari Dasbor).
class AdminReservasiScreen extends StatefulWidget {
  const AdminReservasiScreen({
    super.key,
    required this.controller,
    this.initialStatusFilter,
  });

  final KlinikController controller;
  final AntreanStatus? initialStatusFilter;

  @override
  State<AdminReservasiScreen> createState() => _AdminReservasiScreenState();
}

class _AdminReservasiScreenState extends State<AdminReservasiScreen> {
  String _query = '';
  late AntreanStatus? _statusFilter = widget.initialStatusFilter;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final kata = _query.trim().toLowerCase();
    final all = c.visibleReservasi;
    final list = all.where((r) {
      if (_statusFilter != null && r.status != _statusFilter) return false;
      if (kata.isEmpty) return true;
      final pasien = c.pasienById(r.pasienId)?.nama.toLowerCase() ?? '';
      final rm = c.pasienById(r.pasienId)?.nomorRm.toLowerCase() ?? '';
      final poli = c.poliForReservasi(r)?.nama.toLowerCase() ?? '';
      final doc = c.dokterForReservasi(r)?.nama.toLowerCase() ?? '';
      return r.nomorAntrean.toLowerCase().contains(kata) ||
          pasien.contains(kata) ||
          rm.contains(kata) ||
          poli.contains(kata) ||
          doc.contains(kata);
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
                            Text('Data reservasi',
                                style: SehatiTheme.pageTitle),
                            Text(
                              '${list.length} dari ${all.length} reservasi ditampilkan',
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
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                AdminAntreanScreen(controller: c),
                          ),
                        ),
                        icon: const Icon(Icons.queue_rounded, size: 18),
                        label: const Text('Antrean'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search_rounded),
                      hintText: 'Cari nomor, pasien, RM, dokter, atau poli',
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
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          selected: _statusFilter == null,
                          selectedColor: SehatiColors.leafGreen,
                          labelStyle: SehatiTheme.label.copyWith(
                            fontSize: 12.5,
                            color: _statusFilter == null
                                ? SehatiColors.warmWhite
                                : SehatiColors.forestInk,
                          ),
                          label: Text('Semua (${all.length})'),
                          onSelected: (_) =>
                              setState(() => _statusFilter = null),
                        ),
                        const SizedBox(width: 8),
                        ...AntreanStatus.values.map((st) {
                          final active = _statusFilter == st;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              selected: active,
                              selectedColor: SehatiColors.leafGreen,
                              labelStyle: SehatiTheme.label.copyWith(
                                fontSize: 12.5,
                                color: active
                                    ? SehatiColors.warmWhite
                                    : SehatiColors.forestInk,
                              ),
                              label: Text(
                                  '${st.label} (${c.countByStatus(st)})'),
                              onSelected: (_) =>
                                  setState(() => _statusFilter = st),
                            ),
                          );
                        }),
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
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final r = list[i];
                    final pasien = c.pasienById(r.pasienId);
                    final poli = c.poliForReservasi(r);
                    final doc = c.dokterForReservasi(r);
                    return Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                            maxWidth: SehatiTheme.maxContentWidth),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Card(
                            child: InkWell(
                              borderRadius:
                                  BorderRadius.circular(SehatiTheme.radiusCard),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AdminDetailReservasiScreen(
                                    controller: c,
                                    reservasiId: r.reservasiId,
                                  ),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: SehatiColors.softMint,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            r.nomorAntrean,
                                            style: SehatiTheme.bodyStrong
                                                .copyWith(
                                              color: SehatiColors.leafGreen,
                                              fontSize: 13.5,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            '${SehatiFormat.dateCompact(r.tanggal)} · ${r.jam}',
                                            style: SehatiTheme.caption,
                                          ),
                                        ),
                                        StatusBadge.antrean(r.status),
                                      ],
                                    ),
                                    const Divider(height: 18),
                                    Row(
                                      children: [
                                        SehatiUserAvatar(
                                          nama: pasien?.nama ?? 'P',
                                          fotoPath: pasien != null
                                              ? c.fotoPathForPasien(pasien)
                                              : null,
                                          size: 42,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                pasien?.nama ?? '-',
                                                style: SehatiTheme.bodyStrong,
                                              ),
                                              Text(
                                                '${pasien?.nomorRm ?? '-'} · ${r.penjamin.shortLabel}',
                                                style: SehatiTheme.caption
                                                    .copyWith(fontSize: 12),
                                              ),
                                              Text(
                                                '${poli?.nama ?? '-'} · ${doc?.nama ?? '-'}',
                                                style: SehatiTheme.caption
                                                    .copyWith(
                                                  fontSize: 12,
                                                  color: SehatiColors.leafGreen,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Icon(
                                          Icons.chevron_right_rounded,
                                          color: SehatiColors.leafGreen,
                                        ),
                                      ],
                                    ),
                                    if (r.status.next != null) ...[
                                      const SizedBox(height: 10),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: FilledButton.tonalIcon(
                                          style: FilledButton.styleFrom(
                                            backgroundColor:
                                                SehatiColors.softMint,
                                            foregroundColor:
                                                SehatiColors.leafGreen,
                                            minimumSize: const Size(0, 38),
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 14),
                                          ),
                                          onPressed: () async {
                                            final res = await c
                                                .advanceAntreanStatus(
                                                    r.reservasiId);
                                            if (!context.mounted) return;
                                            showSehatiSnackBar(
                                                context, res.message,
                                                isError: !res.isOk);
                                          },
                                          icon: const Icon(
                                              Icons.arrow_forward_rounded,
                                              size: 16),
                                          label: Text(
                                            '${r.status.actionLabel} → ${r.status.next!.label}',
                                            style: SehatiTheme.label.copyWith(
                                              fontSize: 12.5,
                                              color: SehatiColors.leafGreen,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ] else if (c.tagihanForReservasi(
                                            r.reservasiId) !=
                                        null) ...[
                                      const SizedBox(height: 10),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: Builder(builder: (context) {
                                          final trx = c.tagihanForReservasi(
                                              r.reservasiId)!;
                                          return OutlinedButton.icon(
                                            style: OutlinedButton.styleFrom(
                                              minimumSize: const Size(0, 38),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 12),
                                            ),
                                            onPressed: () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    AdminDetailTransaksiScreen(
                                                  controller: c,
                                                  tagihanId: trx.tagihanId,
                                                ),
                                              ),
                                            ),
                                            icon: const Icon(
                                                Icons.receipt_long_rounded,
                                                size: 16),
                                            label: Text(
                                              'Transaksi · ${trx.statusBayar.label}',
                                              style: SehatiTheme.label.copyWith(
                                                fontSize: 12,
                                                color: SehatiColors.leafGreen,
                                              ),
                                            ),
                                          );
                                        }),
                                      ),
                                    ],
                                  ],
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

/// A17 · Detail reservasi terintegrasi (hub Admin):
/// Pasien (tap → Detail Pasien), Dokter (tap → Detail Dokter),
/// Status stepper, input Hasil Pemeriksaan & Obat Resep asli, serta tautan Transaksi.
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
        final r = controller.reservasiById(reservasiId);
        if (r == null) {
          return Scaffold(
            backgroundColor: SehatiColors.ivory,
            body: Column(
              children: [
                SehatiAppHeader(onBack: () => Navigator.pop(context)),
                const Expanded(
                  child: EmptyStateView(
                    icon: Icons.error_outline_rounded,
                    title: 'Tidak ditemukan',
                    message: 'Reservasi tidak tersedia.',
                  ),
                ),
              ],
            ),
          );
        }

        final pasien = controller.pasienById(r.pasienId);
        final poli = controller.poliForReservasi(r);
        final doc = controller.dokterForReservasi(r);
        final tagihan = controller.tagihanForReservasi(r.reservasiId);
        final obatList = controller.obatResepForReservasi(r.reservasiId);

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
                        Text('Detail reservasi', style: SehatiTheme.pageTitle),
                        const SizedBox(height: 12),

                        // Hero status + stepper
                        Container(
                          decoration: sehatiCardDecoration(),
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      r.nomorAntrean,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: SehatiTheme.pageTitle.copyWith(
                                        fontSize: 32,
                                        color: SehatiColors.leafGreen,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    fit: FlexFit.loose,
                                    child: StatusBadge.antrean(r.status),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              SehatiQueueStepper(status: r.status),
                              const Divider(height: 22),
                              KeyValueRow(
                                label: 'Tanggal & jam',
                                value:
                                    '${SehatiFormat.dateLong(r.tanggal)} · ${r.jam}',
                              ),
                              KeyValueRow(
                                  label: 'Penjamin', value: r.penjamin.label),
                              KeyValueRow(
                                label: 'Keluhan',
                                value: r.keluhan.isEmpty ? '-' : r.keluhan,
                              ),
                              KeyValueRow(
                                label: 'Status obat',
                                value: r.statusObat.label,
                              ),
                              if (r.sudahDitutup)
                                KeyValueRow(
                                  label: 'Ditutup pada',
                                  value:
                                      SehatiFormat.dateTimeShort(r.ditutupAt!),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        if (r.status.next != null) ...[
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
                          ),
                          const SizedBox(height: 12),
                        ],

                        // Tautan langsung ke Detail Pasien
                        if (pasien != null)
                          Card(
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(14),
                              leading: SehatiUserAvatar(
                                nama: pasien.nama,
                                fotoPath: controller.fotoPathForPasien(pasien),
                                size: 46,
                              ),
                              title: Text(pasien.nama,
                                  style: SehatiTheme.bodyStrong),
                              subtitle: Text(
                                '${pasien.nomorRm} · Ketuk untuk riwayat lengkap',
                                style: SehatiTheme.caption
                                    .copyWith(fontSize: 12),
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded,
                                  color: SehatiColors.leafGreen),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AdminDetailPasienScreen(
                                    controller: controller,
                                    pasienId: pasien.pasienId,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(height: 10),

                        // Tautan langsung ke Detail Dokter
                        if (doc != null)
                          Card(
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(14),
                              leading: SehatiDokterAvatar(
                                nama: doc.nama,
                                fotoPath: doc.fotoPath,
                                width: 44,
                                height: 52,
                              ),
                              title: Text(doc.nama,
                                  style: SehatiTheme.bodyStrong),
                              subtitle: Text(
                                '${poli?.nama ?? '-'} · ${SehatiFormat.rupiah(doc.biaya)}',
                                style: SehatiTheme.caption
                                    .copyWith(fontSize: 12),
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded,
                                  color: SehatiColors.leafGreen),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AdminDetailDokterScreen(
                                    controller: controller,
                                    dokterId: doc.dokterId,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(height: 14),

                        // Hasil pemeriksaan (editable Admin -> tampil di Pasien!)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Hasil pemeriksaan',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: SehatiTheme.sectionTitle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    TextButton.icon(
                                      style: TextButton.styleFrom(
                                        minimumSize: const Size(0, 36),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8),
                                      ),
                                      onPressed: () =>
                                          _openPemeriksaanDialog(context, r),
                                      icon: const Icon(Icons.edit_outlined,
                                          size: 16),
                                      label: Text(
                                        r.adaHasilPemeriksaan
                                            ? 'Ubah'
                                            : 'Isi hasil',
                                      ),
                                    ),
                                  ],
                                ),
                                if (!r.adaHasilPemeriksaan)
                                  Text(
                                    'Belum ada diagnosis atau catatan pemeriksaan.',
                                    style: SehatiTheme.caption,
                                  )
                                else ...[
                                  if (r.diagnosis.isNotEmpty)
                                    KeyValueRow(
                                      label: 'Diagnosis',
                                      value: r.diagnosis,
                                    ),
                                  if (r.hasilPemeriksaan.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      r.hasilPemeriksaan,
                                      style: SehatiTheme.body
                                          .copyWith(fontSize: 13.5),
                                    ),
                                  ],
                                  if (r.catatanDokter.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      'Catatan: ${r.catatanDokter}',
                                      style: SehatiTheme.caption.copyWith(
                                        color: SehatiColors.leafGreen,
                                      ),
                                    ),
                                  ],
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Obat resep riil (CRUD SQLite v4 -> otomatis sinkron ke tagihan)
                        SehatiObatListSection(
                          items: obatList,
                          initiallyExpanded: obatList.isNotEmpty,
                          onAdd: () => showAddObatResepDialog(
                            context,
                            controller: controller,
                            reservasiId: r.reservasiId,
                          ),
                          onDelete: (o) async {
                            final ok = await showSehatiConfirmDialog(
                              context: context,
                              title: 'Hapus obat?',
                              message:
                                  '${o.namaObat} akan dihapus dari resep dan total tagihan disesuaikan otomatis.',
                              confirmLabel: 'Hapus',
                              destructive: true,
                            );
                            if (!ok || !context.mounted) return;
                            final res =
                                await controller.deleteObatResep(o.obatId);
                            if (!context.mounted) return;
                            showSehatiSnackBar(context, res.message,
                                isError: !res.isOk);
                          },
                        ),
                        const SizedBox(height: 14),

                        if (tagihan != null)
                          FilledButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AdminDetailTransaksiScreen(
                                  controller: controller,
                                  tagihanId: tagihan.tagihanId,
                                ),
                              ),
                            ),
                            icon: const Icon(Icons.receipt_long_rounded),
                            label: Text(
                              'Buka transaksi (${tagihan.statusBayar.label})',
                            ),
                          ),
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
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openPemeriksaanDialog(
    BuildContext context,
    Reservasi r,
  ) async {
    final diagCtrl = TextEditingController(text: r.diagnosis);
    final hasilCtrl = TextEditingController(text: r.hasilPemeriksaan);
    final catCtrl = TextEditingController(text: r.catatanDokter);

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Expanded(
              child: Text('Hasil pemeriksaan', style: SehatiTheme.sectionTitle),
            ),
            SehatiCloseButton(onPressed: () => Navigator.pop(ctx, false)),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SehatiFormField(
                label: 'Diagnosis',
                child: TextField(
                  controller: diagCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Contoh: ISPA ringan / Gastritis',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SehatiFormField(
                label: 'Hasil pemeriksaan',
                child: TextField(
                  controller: hasilCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'Ringkasan tindakan dan kondisi pasien',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SehatiFormField(
                label: 'Catatan dokter',
                child: TextField(
                  controller: catCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    hintText: 'Anjuran istirahat, pola makan, atau jadwal kontrol',
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batalkan'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (saved == true && context.mounted) {
      final res = await controller.updatePemeriksaan(
        reservasiId: r.reservasiId,
        diagnosis: diagCtrl.text,
        hasilPemeriksaan: hasilCtrl.text,
        catatanDokter: catCtrl.text,
      );
      if (context.mounted) {
        showSehatiSnackBar(context, res.message, isError: !res.isOk);
      }
    }
    diagCtrl.dispose();
    hasilCtrl.dispose();
    catCtrl.dispose();
  }
}

/// Dialog tambah obat resep yang dipakai bersama di Detail Reservasi & Transaksi.
Future<void> showAddObatResepDialog(
  BuildContext context, {
  required KlinikController controller,
  required String reservasiId,
}) async {
  final namaCtrl = TextEditingController();
  final dosisCtrl = TextEditingController();
  final aturanCtrl = TextEditingController();
  final jumlahCtrl = TextEditingController(text: '1');
  final hargaCtrl = TextEditingController();
  final formKey = GlobalKey<FormState>();

  final saved = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Row(
        children: [
          Expanded(
            child: Text('Tambah obat resep', style: SehatiTheme.sectionTitle),
          ),
          SehatiCloseButton(onPressed: () => Navigator.pop(ctx, false)),
        ],
      ),
      content: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SehatiFormField(
                label: 'Nama obat',
                requiredField: true,
                child: TextFormField(
                  controller: namaCtrl,
                  decoration:
                      const InputDecoration(hintText: 'Paracetamol 500 mg'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: SehatiFormField(
                      label: 'Jumlah',
                      requiredField: true,
                      child: TextFormField(
                        controller: jumlahCtrl,
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          final n = int.tryParse(v?.trim() ?? '');
                          return (n == null || n < 1) ? '≥ 1' : null;
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: SehatiFormField(
                      label: 'Harga satuan (Rp)',
                      requiredField: true,
                      child: TextFormField(
                        controller: hargaCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(hintText: '15000'),
                        validator: (v) {
                          final n = int.tryParse(v?.trim() ?? '');
                          return (n == null || n < 0) ? '≥ 0' : null;
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SehatiFormField(
                label: 'Dosis / kemasan',
                child: TextFormField(
                  controller: dosisCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Contoh: 1 strip (10 tablet)',
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SehatiFormField(
                label: 'Aturan pakai',
                child: TextFormField(
                  controller: aturanCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Contoh: 3x1 tablet sesudah makan',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batalkan'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: () {
            if (formKey.currentState!.validate()) {
              Navigator.pop(ctx, true);
            }
          },
          child: const Text('Simpan obat'),
        ),
      ],
    ),
  );

  if (saved == true && context.mounted) {
    final obat = ObatResep(
      obatId: SehatiFormat.generateId('ob'),
      reservasiId: reservasiId,
      namaObat: namaCtrl.text.trim(),
      jumlah: int.parse(jumlahCtrl.text.trim()),
      dosis: dosisCtrl.text.trim(),
      aturanPakai: aturanCtrl.text.trim(),
      hargaSatuan: int.parse(hargaCtrl.text.trim()),
      createdAt: DateTime.now(),
    );
    final res = await controller.saveObatResep(obat);
    if (context.mounted) {
      showSehatiSnackBar(context, res.message, isError: !res.isOk);
    }
  }
  namaCtrl.dispose();
  dosisCtrl.dispose();
  aturanCtrl.dispose();
  jumlahCtrl.dispose();
  hargaCtrl.dispose();
}

/// A12 · Antrean admin dengan dialog filter (`X` close icon) & tautan detail pasien/reservasi.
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
          title: Row(
            children: [
              Expanded(
                child: Text('Filter antrean', style: SehatiTheme.sectionTitle),
              ),
              SehatiCloseButton(onPressed: () => Navigator.pop(ctx, false)),
            ],
          ),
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
    final c = widget.controller;
    return AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        final list = c.visibleReservasi.where((r) {
          if (_filterPoliId != null &&
              c.poliForReservasi(r)?.poliId != _filterPoliId) {
            return false;
          }
          if (_filterDokterId != null &&
              c.dokterForReservasi(r)?.dokterId != _filterDokterId) {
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
                      '${c.currentUser?.nama ?? 'Admin'} · Pantau dan panggil antrean pasien.',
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
                          height: 44,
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
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                        itemCount: list.length,
                        itemBuilder: (context, i) {
                          final r = list[i];
                          final pasien = c.pasienById(r.pasienId);
                          final doc = c.dokterForReservasi(r);
                          final poli = c.poliForReservasi(r);
                          return Align(
                            alignment: Alignment.topCenter,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                  maxWidth: SehatiTheme.maxContentWidth),
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 14),
                                child: Card(
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(
                                        SehatiTheme.radiusCard),
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            AdminDetailReservasiScreen(
                                          controller: c,
                                          reservasiId: r.reservasiId,
                                        ),
                                      ),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  r.nomorAntrean,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: SehatiTheme.pageTitle
                                                      .copyWith(
                                                    fontSize: 34,
                                                    height: 1.1,
                                                    color:
                                                        SehatiColors.leafGreen,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Flexible(
                                                fit: FlexFit.loose,
                                                child: StatusBadge.antrean(
                                                    r.status),
                                              ),
                                            ],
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
                                            value:
                                                '${SehatiFormat.dateCompact(r.tanggal)} · ${r.jam}',
                                          ),
                                          if (r.status.next != null) ...[
                                            const SizedBox(height: 12),
                                            FilledButton(
                                              style: FilledButton.styleFrom(
                                                minimumSize:
                                                    const Size.fromHeight(46),
                                              ),
                                              onPressed: () async {
                                                final res = await c
                                                    .advanceAntreanStatus(
                                                        r.reservasiId);
                                                if (!context.mounted) return;
                                                showSehatiSnackBar(
                                                    context, res.message,
                                                    isError: !res.isOk);
                                              },
                                              child: Text(
                                                  '${r.status.actionLabel ?? 'Lanjutkan'} → ${r.status.next!.label}'),
                                            ),
                                          ] else if (c.tagihanForReservasi(
                                                  r.reservasiId) !=
                                              null) ...[
                                            const SizedBox(height: 12),
                                            Builder(builder: (context) {
                                              final trx =
                                                  c.tagihanForReservasi(
                                                      r.reservasiId)!;
                                              return OutlinedButton.icon(
                                                style: OutlinedButton.styleFrom(
                                                  minimumSize:
                                                      const Size.fromHeight(44),
                                                ),
                                                onPressed: () => Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        AdminDetailTransaksiScreen(
                                                      controller: c,
                                                      tagihanId: trx.tagihanId,
                                                    ),
                                                  ),
                                                ),
                                                icon: const Icon(
                                                    Icons.receipt_long_rounded,
                                                    size: 18),
                                                label: Text(
                                                  'Transaksi & obat · ${trx.statusBayar.label}',
                                                ),
                                              );
                                            }),
                                          ],
                                        ],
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
