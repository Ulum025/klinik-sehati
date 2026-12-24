import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../models/klinik_models.dart';
import '../../services/formatters.dart';
import '../../state/klinik_controller.dart';
import '../../widgets/sehati_widgets.dart';

/// A03, A24–A25 (pencarian + empty state) & A18 (detail pasien).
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
    final kata = _query.trim().toLowerCase();
    final all = widget.controller.pasienList;
    final list = all.where((p) {
      if (kata.isEmpty) return true;
      return p.nama.toLowerCase().contains(kata) ||
          p.nomorRm.toLowerCase().contains(kata);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Data pasien')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: SehatiTheme.maxContentWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search_rounded),
                        hintText: 'Cari nama atau nomor RM',
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () => setState(() => _query = ''),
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
                    padding: const EdgeInsets.all(16),
                    itemCount: list.length,
                    itemBuilder: (context, i) {
                      final p = list[i];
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
                                leading: CircleAvatar(
                                  backgroundColor: SehatiColors.softMint,
                                  foregroundColor: SehatiColors.leafGreen,
                                  child: Text(
                                    p.nama.substring(0, 1).toUpperCase(),
                                    style: SehatiTheme.bodyStrong.copyWith(
                                        color: SehatiColors.leafGreen),
                                  ),
                                ),
                                title:
                                    Text(p.nama, style: SehatiTheme.bodyStrong),
                                subtitle: Text(
                                  '${p.nomorRm} · ${p.telepon}',
                                  style: SehatiTheme.caption,
                                ),
                                trailing: TextButton(
                                  onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => AdminDetailPasienScreen(
                                        controller: widget.controller,
                                        pasien: p,
                                      ),
                                    ),
                                  ),
                                  child: const Text('Lihat data'),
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
  }
}

class AdminDetailPasienScreen extends StatelessWidget {
  const AdminDetailPasienScreen({
    super.key,
    required this.controller,
    required this.pasien,
  });

  final KlinikController controller;
  final PasienProfile pasien;

  @override
  Widget build(BuildContext context) {
    final kunjungan = controller.reservasiList
        .where((r) => r.pasienId == pasien.pasienId)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Detail pasien')),
      body: SingleChildScrollView(
        child: ResponsiveBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(pasien.nama, style: SehatiTheme.sectionTitle),
                      Text(pasien.nomorRm, style: SehatiTheme.eyebrow),
                      const Divider(height: 20),
                      KeyValueRow(
                        label: 'Tanggal lahir',
                        value: pasien.tanggalLahir != null
                            ? '${SehatiFormat.dateLong(pasien.tanggalLahir!)} (${SehatiFormat.ageYears(pasien.tanggalLahir)} thn)'
                            : '-',
                      ),
                      KeyValueRow(
                          label: 'Jenis kelamin', value: pasien.jenisKelamin),
                      KeyValueRow(label: 'Ponsel', value: pasien.telepon),
                      KeyValueRow(label: 'Surel', value: pasien.email),
                      KeyValueRow(
                          label: 'Alamat',
                          value:
                              pasien.alamat.isEmpty ? '-' : pasien.alamat),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('Riwayat reservasi (${kunjungan.length})',
                  style: SehatiTheme.sectionTitle),
              const SizedBox(height: 8),
              if (kunjungan.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(18),
                    child: Text('Pasien ini belum memiliki riwayat kunjungan.'),
                  ),
                )
              else
                ...kunjungan.map((r) {
                  final poli = controller.poliForReservasi(r);
                  final doc = controller.dokterForReservasi(r);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        title: Text(
                            '${r.nomorAntrean} · ${poli?.nama ?? '-'}',
                            style: SehatiTheme.bodyStrong),
                        subtitle: Text(
                          '${doc?.nama ?? '-'} · ${SehatiFormat.dateShort(r.tanggal)}',
                          style: SehatiTheme.caption,
                        ),
                        trailing: StatusBadge.antrean(r.status),
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}
