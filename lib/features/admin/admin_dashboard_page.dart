import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/motion.dart';
import '../../data/models/enums.dart';
import '../../state/app_scope.dart';
import '../shared/report_results.dart';
import '../shared/tab_shell.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key, required this.onOpenQueue});

  final ValueChanged<ReportStatus?> onOpenQueue;

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final reports = deps.reports;
    return ListenableBuilder(
      listenable: reports,
      builder: (context, _) {
        final waiting = reports.published
            .where((r) => r.status == ReportStatus.submitted)
            .toList();
        Widget tile(ReportStatus s) => Expanded(
              child: StatTile(
                  label: s.label,
                  value: reports.count(s),
                  status: s,
                  onTap: () => onOpenQueue(s)),
            );
        return PageList(
          onRefresh: reports.refresh,
          children: [
            LivingGradient(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(deps.auth.user?.communityName ?? '',
                          style: const TextStyle(color: Colors.white)),
                      Text(
                          waiting.isEmpty
                              ? 'Semua laporan baru\nsudah ditinjau.'
                              : '${waiting.length} laporan menunggu\nditinjau.',
                          style: const TextStyle(
                              fontFamily: AppFonts.display,
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: Colors.white)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(children: [
              tile(ReportStatus.submitted),
              const SizedBox(width: 10),
              tile(ReportStatus.inProgress),
              const SizedBox(width: 10),
              tile(ReportStatus.resolved),
            ]),
            const SectionTitle('Filter cepat'),
            Wrap(
              spacing: 8,
              children: [
                ActionChip(
                    label: const Text('Semua'),
                    onPressed: () => onOpenQueue(null)),
                for (final s in ReportStatus.values.sublist(1))
                  ActionChip(
                      label: Text(s.label), onPressed: () => onOpenQueue(s)),
              ],
            ),
            const SectionTitle('Perlu ditinjau'),
            ...reportResults(context, reports, waiting,
                limit: 3,
                onMore: () => onOpenQueue(ReportStatus.submitted),
                showPriority: true,
                emptyTitle: 'Antrean baru kosong',
                emptyMessage: 'Belum ada laporan yang menunggu.'),
            const SectionTitle('Laporan terbaru'),
            ...reportResults(context, reports, reports.published,
                limit: 3, onMore: () => onOpenQueue(null), showPriority: true),
          ],
        );
      },
    );
  }
}
