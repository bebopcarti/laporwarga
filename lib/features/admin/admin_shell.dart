import 'package:flutter/material.dart';

import '../../data/models/enums.dart';
import '../profile/profile_page.dart';
import '../shared/tab_shell.dart';
import 'admin_dashboard_page.dart';
import 'admin_history_page.dart';
import 'admin_queue_page.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;
  ReportStatus? _queueStatus;
  int _queueVersion = 0;

  void _openQueue(ReportStatus? status) => setState(() {
        _queueStatus = status;
        _queueVersion++;
        _index = 1;
      });

  @override
  Widget build(BuildContext context) => TabShell(
        index: _index,
        onChanged: (i) => setState(() => _index = i),
        items: const [
          (icon: Icons.dashboard_rounded, label: 'Ringkasan'),
          (icon: Icons.inbox_rounded, label: 'Antrean'),
          (icon: Icons.history_rounded, label: 'Riwayat'),
          (icon: Icons.person_rounded, label: 'Profil'),
        ],
        pages: [
          AdminDashboardPage(onOpenQueue: _openQueue),
          AdminQueuePage(
              key: ValueKey(_queueVersion), initialStatus: _queueStatus),
          const AdminHistoryPage(),
          const ProfilePage(),
        ],
      );
}
