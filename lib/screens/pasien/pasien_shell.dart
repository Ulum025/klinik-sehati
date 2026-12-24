import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../state/klinik_controller.dart';
import '../../widgets/sehati_motion.dart';
import '../../widgets/sehati_widgets.dart';
import 'antrean_screen.dart';
import 'pasien_home_screen.dart';
import 'profil_pasien_screen.dart';
import 'reservasi_flow_screen.dart';
import 'riwayat_screen.dart';

/// Navigasi utama Pasien (5 tab bawah sesuai Figma):
/// Beranda · Reservasi · Antrean · Riwayat · Profil
class PasienShell extends StatefulWidget {
  const PasienShell({super.key, required this.controller});

  final KlinikController controller;

  @override
  State<PasienShell> createState() => _PasienShellState();
}

class _PasienShellState extends State<PasienShell> {
  int _index = 0;
  String? _preselectedPoliId;
  String? _preselectedDokterId;

  void _goToTab(int idx, {String? poliId, String? dokterId}) {
    setState(() {
      _preselectedPoliId = poliId;
      _preselectedDokterId = dokterId;
      _index = idx;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final titles = [
      'Klinik Sehati',
      'Reservasi',
      'Antrean Anda',
      'Riwayat Kunjungan',
      'Profil Saya',
    ];
    final activeReminders = c.myActiveReservasi
        .where((r) => c.pengingatForReservasi(r.reservasiId)?.aktif == true)
        .length;

    final pages = [
      PasienHomeScreen(
        controller: c,
        onStartReservasi: ({String? poliId, String? dokterId}) =>
            _goToTab(1, poliId: poliId, dokterId: dokterId),
        onOpenAntrean: () => _goToTab(2),
        onOpenRiwayat: () => _goToTab(3),
      ),
      ReservasiFlowScreen(
        key: ValueKey(
            'reservasi-${_preselectedPoliId ?? 'all'}-${_preselectedDokterId ?? 'all'}'),
        controller: c,
        initialPoliId: _preselectedPoliId,
        initialDokterId: _preselectedDokterId,
        onCompleted: () => _goToTab(2),
        onBackHome: () => _goToTab(0),
      ),
      AntreanScreen(
        controller: c,
        onOpenRiwayat: () => _goToTab(3),
        onStartReservasi: () => _goToTab(1),
      ),
      RiwayatScreen(
        controller: c,
        onBuatReservasi: () => _goToTab(1),
      ),
      ProfilPasienScreen(
        controller: c,
        onOpenRiwayat: () => _goToTab(3),
        onOpenAntrean: () => _goToTab(2),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: _index == 0
            ? const SehatiWordmark(iconSize: 30, fontSize: 17)
            : Text(titles[_index]),
        actions: [
          IconButton(
            tooltip:
                'SQLite Live · ${c.lastUpdated.hour.toString().padLeft(2, '0')}.${c.lastUpdated.minute.toString().padLeft(2, '0')}',
            icon: SehatiPulseDot(
              color: c.isBusy ? SehatiColors.warningFg : SehatiColors.leafGreen,
              size: 8,
            ),
            onPressed: () async {
              await c.refreshFromDb();
              if (!context.mounted) return;
              showSehatiSnackBar(context, 'Data SQLite disegarkan.');
            },
          ),
          IconButton(
            tooltip: 'Pengingat kunjungan',
            icon: Badge(
              isLabelVisible: activeReminders > 0,
              label: Text('$activeReminders'),
              backgroundColor: SehatiColors.leafGreen,
              child: const Icon(Icons.notifications_outlined),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PengingatKunjunganScreen(controller: c),
                ),
              );
            },
          ),
        ],
        bottom: c.isBusy
            ? const PreferredSize(
                preferredSize: Size.fromHeight(3),
                child: LinearProgressIndicator(
                  minHeight: 3,
                  color: SehatiColors.leafGreen,
                  backgroundColor: SehatiColors.softMint,
                ),
              )
            : null,
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 240),
        switchInCurve: Curves.easeOutCubic,
        transitionBuilder: (child, anim) => FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.015),
              end: Offset.zero,
            ).animate(anim),
            child: child,
          ),
        ),
        child: KeyedSubtree(key: ValueKey('pasien-tab-$_index'), child: pages[_index]),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: SehatiColors.warmWhite,
          boxShadow: [
            BoxShadow(
              color: SehatiColors.cardShadow,
              blurRadius: 18,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => _goToTab(i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_today_outlined),
            selectedIcon: Icon(Icons.calendar_today_rounded),
            label: 'Reservasi',
          ),
          NavigationDestination(
            icon: Icon(Icons.confirmation_number_outlined),
            selectedIcon: Icon(Icons.confirmation_number_rounded),
            label: 'Antrean',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_rounded),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
      ),
    );
  }
}
