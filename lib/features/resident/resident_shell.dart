import 'package:flutter/material.dart';

import '../profile/profile_page.dart';
import '../shared/navigation.dart';
import '../shared/tab_shell.dart';
import 'report_list_page.dart';
import 'resident_home_page.dart';

class ResidentShell extends StatefulWidget {
  const ResidentShell({super.key});

  @override
  State<ResidentShell> createState() => _ResidentShellState();
}

class _ResidentShellState extends State<ResidentShell> {
  int _index = 0;

  void _go(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) => TabShell(
        index: _index,
        onChanged: _go,
        items: const [
          (icon: Icons.home_rounded, label: 'Beranda'),
          (icon: Icons.receipt_long_rounded, label: 'Laporan'),
          (icon: Icons.person_rounded, label: 'Profil'),
        ],
        pages: [
          ResidentHomePage(onSeeAll: () => _go(1)),
          const ReportListPage(),
          const ProfilePage(),
        ],
        floating: _index == 1
            ? FloatingActionButton.extended(
                onPressed: () => openCreateReport(context),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Buat Laporan'),
              )
            : null,
      );
}
