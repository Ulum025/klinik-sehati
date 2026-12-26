import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../models/klinik_models.dart';
import '../../state/klinik_controller.dart';
import '../../widgets/sehati_widgets.dart';
import 'admin_home_screen.dart';
import 'admin_master_screens.dart';
import 'admin_profil_screen.dart';
import 'admin_reservasi_antrean.dart';

/// Navigasi utama Admin (5 tab floating) dengan dukungan perpindahan
/// lintas-tab berfilter langsung dari Dasbor, Diagram, maupun Menu.
class AdminShell extends StatefulWidget {
  const AdminShell({super.key, required this.controller});

  final KlinikController controller;

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;
  AntreanStatus? _reservasiStatusFilter;
  int _reservasiFilterVersion = 0;

  static const _navItems = [
    SehatiNavItem(label: 'Beranda', svgAsset: 'assets/images/nav_home.svg'),
    SehatiNavItem(label: 'Dokter', svgAsset: 'assets/images/nav_user.svg'),
    SehatiNavItem(label: 'Jadwal', svgAsset: 'assets/images/nav_calendar.svg'),
    SehatiNavItem(label: 'Reservasi', svgAsset: 'assets/images/nav_clock.svg'),
    SehatiNavItem(label: 'Lainnya', svgAsset: 'assets/images/nav_history.svg'),
  ];

  void _goToTab(int idx, {AntreanStatus? statusFilter, bool resetFilter = false}) {
    setState(() {
      _index = idx;
      if (idx == 3 && (statusFilter != null || resetFilter)) {
        _reservasiStatusFilter = resetFilter ? null : statusFilter;
        _reservasiFilterVersion++;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final unread = c.unreadNotifikasiCount;

    final pages = [
      AdminHomeScreen(
        controller: c,
        onSwitchTab: _goToTab,
        onOpenReservasiStatus: (status) =>
            _goToTab(3, statusFilter: status, resetFilter: status == null),
      ),
      AdminDokterScreen(controller: c),
      AdminJadwalScreen(controller: c),
      AdminReservasiScreen(
        key: ValueKey('adm-res-$_reservasiFilterVersion'),
        controller: c,
        initialStatusFilter: _reservasiStatusFilter,
      ),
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
            unreadCount: unread,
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
        onSelected: (i) => _goToTab(i, resetFilter: i == 3),
      ),
    );
  }
}
