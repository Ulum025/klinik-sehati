import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../state/klinik_controller.dart';
import '../../widgets/sehati_widgets.dart';
import 'antrean_screen.dart';
import 'pasien_home_screen.dart';
import 'profil_pasien_screen.dart';
import 'reservasi_flow_screen.dart';
import 'riwayat_screen.dart';

/// Navigasi utama Pasien persis Figma (`Navigasi pasien`, 5 tab floating):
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

  static const _navItems = [
    SehatiNavItem(label: 'Beranda', svgAsset: 'assets/images/nav_home.svg'),
    SehatiNavItem(
        label: 'Reservasi', svgAsset: 'assets/images/nav_calendar.svg'),
    SehatiNavItem(label: 'Antrean', svgAsset: 'assets/images/nav_clock.svg'),
    SehatiNavItem(label: 'Riwayat', svgAsset: 'assets/images/nav_history.svg'),
    SehatiNavItem(label: 'Profil', svgAsset: 'assets/images/nav_user.svg'),
  ];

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
        onOpenProfil: () => _goToTab(4),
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
      backgroundColor: SehatiColors.ivory,
      body: Column(
        children: [
          SehatiAppHeader(
            onBack: _index == 0 ? null : () => _goToTab(0),
            onBell: _index == 0
                ? () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PengingatKunjunganScreen(controller: c),
                      ),
                    );
                  }
                : null,
            hasUnread: activeReminders > 0 || c.myActiveReservasi.isNotEmpty,
            bellTooltip: 'Pengingat kunjungan',
            loading: c.isBusy,
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutCubic,
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: child,
              ),
              child: KeyedSubtree(
                key: ValueKey('pasien-tab-$_index'),
                child: ColoredBox(
                  color: SehatiColors.ivory,
                  child: pages[_index],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SehatiFloatingNavBar(
        items: _navItems,
        selectedIndex: _index,
        onSelected: (i) => _goToTab(i),
      ),
    );
  }
}
