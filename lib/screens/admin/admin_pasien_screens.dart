import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../models/klinik_models.dart';
import '../../services/formatters.dart';
import '../../state/klinik_controller.dart';
import '../../widgets/sehati_widgets.dart';
import 'admin_pembayaran_obat.dart';
import 'admin_reservasi_antrean.dart';

/// A03 · Data pasien terhubung ke akun (`AppUser.fotoPath`) & A18 · Detail pasien lengkap.
class AdminPasienScreen extends StatefulWidget {
  const AdminPasienScreen({super.key, required this.controller});

  final KlinikController controller;

  @override
  State<AdminPasienScreen> createState() => _AdminPasienScreenState();
}

class _AdminPasienScreenState extends State<AdminPasienScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final kata = _query.trim().toLowerCase();
        final all = widget.controller.pasienList;
        final list = all.where((p) {
          if (kata.isEmpty) return true;
          return p.nama.toLowerCase().contains(kata) ||
              p.nomorRm.toLowerCase().contains(kata) ||
              p.email.toLowerCase().contains(kata);
        }).toList();

        return Scaffold(
          backgroundColor: SehatiColors.ivory,
          body: Column(
            children: [
              SehatiAppHeader(onBack: () => Navigator.pop(context)),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 6),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                        maxWidth: SehatiTheme.maxContentWidth),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Data pasien', style: SehatiTheme.pageTitle),
                        Text(
                          '${all.length} pasien terdaftar dengan nomor RM unik.',
                          style: SehatiTheme.caption,
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.search_rounded),
                            hintText: 'Cari nama, nomor RM, atau surel',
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
                        if (kata.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            '${list.length} pasien ditemukan',
                            style: SehatiTheme.caption,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: list.isEmpty
                    ? EmptyStateView(
                        icon: Icons.person_search_outlined,
                        title: 'Pasien tidak ditemukan',
                        message:
                            'Coba nama lain atau periksa kembali nomor rekam medis pasien.',
                        actionLabel: 'Tampilkan semua pasien',
                        onAction: () => setState(() => _query = ''),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                        itemCount: list.length,
                        itemBuilder: (context, i) {
                          final p = list[i];
                          final foto = widget.controller.fotoPathForPasien(p);
                          final visits =
                              widget.controller.reservasiForPasien(p.pasienId);
                          return Align(
                            alignment: Alignment.topCenter,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                  maxWidth: SehatiTheme.maxContentWidth),
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Card(
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(
                                        SehatiTheme.radiusCard),
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => AdminDetailPasienScreen(
                                          controller: widget.controller,
                                          pasienId: p.pasienId,
                                        ),
                                      ),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(14),
                                      child: Row(
                                        children: [
                                          SehatiUserAvatar(
                                            nama: p.nama,
                                            fotoPath: foto,
                                            size: 52,
                                          ),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(p.nama,
                                                    style:
                                                        SehatiTheme.bodyStrong),
                                                Text(
                                                  p.nomorRm,
                                                  style: SehatiTheme.eyebrow
                                                      .copyWith(fontSize: 11.5),
                                                ),
                                                Text(
                                                  '${p.telepon.isEmpty ? '-' : p.telepon} · ${visits.length} kunjungan',
                                                  style: SehatiTheme.caption
                                                      .copyWith(fontSize: 12.5),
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

/// A18 · Detail pasien modern dengan foto akun asli, identitas, RM konsisten,
/// serta 4 tab terintegrasi: Reservasi · Pemeriksaan · Transaksi · Obat.
class AdminDetailPasienScreen extends StatefulWidget {
  const AdminDetailPasienScreen({
    super.key,
    required this.controller,
    required this.pasienId,
  });

  final KlinikController controller;
  final String pasienId;

  @override
  State<AdminDetailPasienScreen> createState() =>
      _AdminDetailPasienScreenState();
}

class _AdminDetailPasienScreenState extends State<AdminDetailPasienScreen> {
  int _tab = 0; // 0: Reservasi, 1: Pemeriksaan, 2: Transaksi, 3: Obat

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        final pasien = c.pasienById(widget.pasienId);
        if (pasien == null) {
          return Scaffold(
            backgroundColor: SehatiColors.ivory,
            body: Column(
              children: [
                SehatiAppHeader(onBack: () => Navigator.pop(context)),
                const Expanded(
                  child: EmptyStateView(
                    icon: Icons.error_outline_rounded,
                    title: 'Pasien tidak ditemukan',
                    message: 'Data pasien ini tidak lagi tersedia.',
                  ),
                ),
              ],
            ),
          );
        }

        final foto = c.fotoPathForPasien(pasien);
        final kunjungan = c.reservasiForPasien(pasien.pasienId);
        final pemeriksaan =
            kunjungan.where((r) => r.adaHasilPemeriksaan).toList();
        final transaksi = c.tagihanForPasien(pasien.pasienId);
        final obatList = c.obatResepForPasien(pasien.pasienId);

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
                        Text('Detail pasien', style: SehatiTheme.pageTitle),
                        const SizedBox(height: 12),

                        // Hero identitas pasien + foto akun asli
                        Container(
                          decoration: sehatiCardDecoration(),
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  SehatiUserAvatar(
                                    nama: pasien.nama,
                                    fotoPath: foto,
                                    size: 68,
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(pasien.nama,
                                            style: SehatiTheme.sectionTitle),
                                        const SizedBox(height: 2),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 9, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: SehatiColors.softMint,
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                          child: Text(
                                            pasien.nomorRm,
                                            style: SehatiTheme.eyebrow
                                                .copyWith(fontSize: 11.5),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          pasien.tanggalLahir != null
                                              ? '${SehatiFormat.ageYears(pasien.tanggalLahir)} tahun · ${pasien.jenisKelamin}'
                                              : pasien.jenisKelamin,
                                          style: SehatiTheme.caption,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 24),
                              KeyValueRow(
                                label: 'Tanggal lahir',
                                value: pasien.tanggalLahir != null
                                    ? SehatiFormat.dateLong(
                                        pasien.tanggalLahir!)
                                    : '-',
                              ),
                              if (pasien.nik.isNotEmpty)
                                KeyValueRow(label: 'NIK', value: pasien.nik),
                              KeyValueRow(
                                label: 'Nomor ponsel',
                                value: pasien.telepon.isEmpty
                                    ? '-'
                                    : pasien.telepon,
                              ),
                              KeyValueRow(
                                label: 'Surel',
                                value:
                                    pasien.email.isEmpty ? '-' : pasien.email,
                              ),
                              KeyValueRow(
                                label: 'Alamat',
                                value: pasien.alamat.isEmpty
                                    ? '-'
                                    : pasien.alamat,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Ringkasan angka terhubung
                        Row(
                          children: [
                            Expanded(
                              child: _SmallCountPill(
                                label: 'Kunjungan',
                                count: kunjungan.length,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _SmallCountPill(
                                label: 'Transaksi',
                                count: transaksi.length,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _SmallCountPill(
                                label: 'Resep obat',
                                count: obatList.length,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // 4 Tab terintegrasi
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final t in [
                                (0, 'Reservasi (${kunjungan.length})'),
                                (1, 'Pemeriksaan (${pemeriksaan.length})'),
                                (2, 'Transaksi (${transaksi.length})'),
                                (3, 'Obat (${obatList.length})'),
                              ])
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    selected: _tab == t.$1,
                                    selectedColor: SehatiColors.leafGreen,
                                    labelStyle: SehatiTheme.label.copyWith(
                                      fontSize: 12.5,
                                      color: _tab == t.$1
                                          ? SehatiColors.warmWhite
                                          : SehatiColors.forestInk,
                                    ),
                                    label: Text(t.$2),
                                    onSelected: (_) =>
                                        setState(() => _tab = t.$1),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        if (_tab == 0)
                          ..._buildReservasiTab(context, c, kunjungan)
                        else if (_tab == 1)
                          ..._buildPemeriksaanTab(context, c, pemeriksaan)
                        else if (_tab == 2)
                          ..._buildTransaksiTab(context, c, transaksi)
                        else
                          _buildObatTab(obatList),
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

  List<Widget> _buildReservasiTab(
    BuildContext context,
    KlinikController c,
    List<Reservasi> kunjungan,
  ) {
    if (kunjungan.isEmpty) {
      return const [
        Card(
          child: Padding(
            padding: EdgeInsets.all(18),
            child: Text('Pasien ini belum memiliki riwayat reservasi.'),
          ),
        ),
      ];
    }
    return kunjungan.map((r) {
      final poli = c.poliForReservasi(r);
      final doc = c.dokterForReservasi(r);
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Card(
          child: ListTile(
            contentPadding: const EdgeInsets.all(14),
            leading: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: SehatiColors.softMint,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                r.nomorAntrean,
                style: SehatiTheme.bodyStrong.copyWith(
                  color: SehatiColors.leafGreen,
                  fontSize: 12.5,
                ),
              ),
            ),
            title: Text(poli?.nama ?? '-', style: SehatiTheme.bodyStrong),
            subtitle: Text(
              '${doc?.nama ?? '-'}\n${SehatiFormat.dateShort(r.tanggal)} · ${r.jam}',
              style: SehatiTheme.caption,
            ),
            isThreeLine: true,
            trailing: StatusBadge.antrean(r.status),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AdminDetailReservasiScreen(
                  controller: c,
                  reservasiId: r.reservasiId,
                ),
              ),
            ),
          ),
        ),
      );
    }).toList();
  }

  List<Widget> _buildPemeriksaanTab(
    BuildContext context,
    KlinikController c,
    List<Reservasi> pemeriksaan,
  ) {
    if (pemeriksaan.isEmpty) {
      return const [
        Card(
          child: Padding(
            padding: EdgeInsets.all(18),
            child: Text(
              'Belum ada catatan hasil pemeriksaan untuk pasien ini. Ketuk kunjungan pada tab Reservasi untuk menambahkan hasil pemeriksaan.',
            ),
          ),
        ),
      ];
    }
    return pemeriksaan.map((r) {
      final poli = c.poliForReservasi(r);
      final doc = c.dokterForReservasi(r);
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(SehatiTheme.radiusCard),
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
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${r.nomorAntrean} · ${poli?.nama ?? '-'}',
                          style: SehatiTheme.bodyStrong),
                      Text(SehatiFormat.dateShort(r.tanggal),
                          style: SehatiTheme.caption),
                    ],
                  ),
                  Text(doc?.nama ?? '-', style: SehatiTheme.caption),
                  const Divider(height: 16),
                  if (r.diagnosis.isNotEmpty)
                    KeyValueRow(label: 'Diagnosis', value: r.diagnosis),
                  if (r.hasilPemeriksaan.isNotEmpty) ...[
                    Text('Hasil pemeriksaan',
                        style: SehatiTheme.caption.copyWith(fontSize: 12)),
                    const SizedBox(height: 2),
                    Text(r.hasilPemeriksaan,
                        style: SehatiTheme.body.copyWith(fontSize: 13.5)),
                  ],
                  if (r.catatanDokter.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text('Catatan dokter: ${r.catatanDokter}',
                        style: SehatiTheme.caption.copyWith(
                          color: SehatiColors.leafGreen,
                        )),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    }).toList();
  }

  List<Widget> _buildTransaksiTab(
    BuildContext context,
    KlinikController c,
    List<Tagihan> transaksi,
  ) {
    if (transaksi.isEmpty) {
      return const [
        Card(
          child: Padding(
            padding: EdgeInsets.all(18),
            child: Text('Belum ada transaksi untuk pasien ini.'),
          ),
        ),
      ];
    }
    return transaksi.map((t) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Card(
          child: ListTile(
            contentPadding: const EdgeInsets.all(14),
            leading: const CircleAvatar(
              backgroundColor: SehatiColors.softMint,
              child:
                  Icon(Icons.receipt_long_rounded, color: SehatiColors.leafGreen),
            ),
            title: Text(t.nomorTagihan, style: SehatiTheme.bodyStrong),
            subtitle: Text(
              '${SehatiFormat.dateShort(t.terbitAt)} · ${t.total == 0 ? 'BPJS (Rp0)' : SehatiFormat.rupiah(t.total)}',
              style: SehatiTheme.caption,
            ),
            trailing: StatusBadge.pembayaran(t.statusBayar),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AdminDetailTransaksiScreen(
                  controller: c,
                  tagihanId: t.tagihanId,
                ),
              ),
            ),
          ),
        ),
      );
    }).toList();
  }

  Widget _buildObatTab(List<ObatResep> obatList) {
    return SehatiObatListSection(
      items: obatList,
      title: 'Riwayat obat pasien',
      initiallyExpanded: true,
      emptyText: 'Belum ada obat resep yang tercatat untuk pasien ini.',
    );
  }
}

class _SmallCountPill extends StatelessWidget {
  const _SmallCountPill({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: sehatiCardDecoration(
        color: SehatiColors.softMint.withValues(alpha: 0.45),
        borderColor: SehatiColors.cardBorder,
        radius: 14,
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: SehatiTheme.sectionTitle.copyWith(
              color: SehatiColors.leafGreen,
              height: 1.1,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SehatiTheme.caption.copyWith(fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}
