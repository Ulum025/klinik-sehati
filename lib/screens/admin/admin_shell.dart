import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../state/klinik_controller.dart';
import '../../widgets/sehati_widgets.dart';
import 'admin_home_screen.dart';
import 'admin_master_screens.dart';
import 'admin_profil_screen.dart';
import 'admin_reservasi_antrean.dart';

/// Navigasi utama Admin persis Figma (`Navigasi admin`, 5 tab floating):
/// Beranda · Dokter · Jadwal · Reservasi · Lainnya
class AdminShell extends StatefulWidget {
  const AdminShell({super.key, required this.controller});

  final KlinikController controller;

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;

  static const _navItems = [
    SehatiNavItem(label: 'Beranda', svgAsset: 'assets/images/nav_home.svg'),
    SehatiNavItem(label: 'Dokter', svgAsset: 'assets/images/nav_user.svg'),
    SehatiNavItem(label: 'Jadwal', svgAsset: 'assets/images/nav_calendar.svg'),
    SehatiNavItem(label: 'Reservasi', svgAsset: 'assets/images/nav_clock.svg'),
    SehatiNavItem(label: 'Lainnya', svgAsset: 'assets/images/nav_history.svg'),
  ];

  void _goToTab(int idx) => setState(() => _index = idx);

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final alertCount = c.pendingVerificationCount + c.pendingCashCount;

    final pages = [
      AdminHomeScreen(controller: c, onSwitchTab: _goToTab),
      AdminDokterScreen(controller: c),
      AdminJadwalScreen(controller: c),
      AdminReservasiScreen(controller: c),
      AdminMenuScreen(controller: c, onSwitchTab: _goToTab),
    ];

    return Scaffold(
      backgroundColor: SehatiColors.ivory,
      body: Column(
        children: [
          SehatiAppHeader(
            trailingActionLabel: _index == 0 ? 'Profil' : 'Menu',
            onTrailingAction: () {
              if (_index == 0) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AdminProfilScreen(controller: c),
                  ),
                );
              } else {
                _goToTab(4);
              }
            },
            onBell: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AdminNotifikasiScreen(controller: c),
                ),
              );
            },
            hasUnread: alertCount > 0 || c.totalReservasi > 0,
            bellTooltip: 'Notifikasi admin',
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
                key: ValueKey('admin-tab-$_index'),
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
        onSelected: _goToTab,
      ),
    );
  }
}
