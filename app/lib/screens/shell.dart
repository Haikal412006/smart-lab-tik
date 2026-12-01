
import 'package:flutter/material.dart';
import '../state.dart';
import 'home_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import 'reservations_screen.dart';
import 'lab_management_screen.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);

    // Menu Kelola khusus Admin.
    final canManage = s.isAdmin;

    final pages = <Widget>[
      HomeScreen(onOpenNotif: () => setState(() => _i = 2)),
      const ReservationsScreen(),
      const NotificationsScreen(),
      const ProfileScreen(),
      if (canManage) const LabManagementScreen(),
    ];

    final destinations = <NavigationDestination>[
      const NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home_rounded),
        label: 'Beranda',
      ),
      const NavigationDestination(
        icon: Icon(Icons.event_note_outlined),
        selectedIcon: Icon(Icons.event_note_rounded),
        label: 'Reservasi',
      ),
      NavigationDestination(
        icon: Badge(
          isLabelVisible: s.unread > 0,
          label: Text('${s.unread}'),
          child: const Icon(Icons.notifications_outlined),
        ),
        selectedIcon: const Icon(Icons.notifications_rounded),
        label: 'Notifikasi',
      ),
      const NavigationDestination(
        icon: Icon(Icons.person_outline_rounded),
        selectedIcon: Icon(Icons.person_rounded),
        label: 'Profil',
      ),
      if (canManage)
        const NavigationDestination(
          icon: Icon(Icons.admin_panel_settings_outlined),
          selectedIcon: Icon(Icons.admin_panel_settings_rounded),
          label: 'Kelola',
        ),
    ];

    // Pastikan index tetap valid ketika role berubah.
    final selectedIndex = _i < pages.length ? _i : 0;

    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (v) {
          setState(() => _i = v);
        },
        destinations: destinations,
      ),
    );
  }
}
