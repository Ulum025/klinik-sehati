import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../state/klinik_controller.dart';
import '../../widgets/sehati_widgets.dart';
import 'admin_home_screen.dart';
import 'admin_master_screens.dart';
import 'admin_reservasi_antrean.dart';

/// Navigasi utama Admin (5 tab bawah sesuai Figma):
/// Beranda · Dokter · Jadwal · Reservasi · Lainnya
class AdminShell extends StatefulWidget {
  const AdminShell({super.key, required this.controller});

  final KlinikController controller;

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;

  void _goToTab(int idx) => setState(() => _index = idx);

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final titles = [
      'Klinik Sehati',
      'Data dokter',
      'Jadwal praktik',
      'Data reservasi',
      'Kelola klinik',
    ];
    final alertCount = c.pendingVerificationCount + c.pendingCashCount;

    final pages = [
      AdminHomeScreen(controller: c, onSwitchTab: _goToTab),
      AdminDokterScreen(controller: c),
      AdminJadwalScreen(controller: c),
      AdminReservasiScreen(controller: c),
      AdminMenuScreen(controller: c, onSwitchTab: _goToTab),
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
            icon: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: c.isBusy ? SehatiColors.warningFg : SehatiColors.leafGreen,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: SehatiColors.leafGreen.withValues(alpha: 0.35),
                    blurRadius: 6,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
            onPressed: () async {
              await c.refreshFromDb();
              if (!context.mounted) return;
              showSehatiSnackBar(context, 'Data SQLite disegarkan.');
            },
          ),
          IconButton(
            tooltip: 'Notifikasi admin',
            icon: Badge(
              isLabelVisible: alertCount > 0,
              label: Text('$alertCount'),
              backgroundColor: SehatiColors.errorFg,
              child: const Icon(Icons.notifications_outlined),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AdminNotifikasiScreen(controller: c),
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
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _goToTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.medical_services_outlined),
            selectedIcon: Icon(Icons.medical_services_rounded),
            label: 'Dokter',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Jadwal',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment_rounded),
            label: 'Reservasi',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Lainnya',
          ),
        ],
      ),
    );
  }
}
