import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/motion.dart';
import '../../data/models/enums.dart';
import '../../state/app_scope.dart';
import '../../state/reports_controller.dart';
import '../shared/navigation.dart';
import '../shared/report_results.dart';
import '../shared/tab_shell.dart';

class ResidentHomePage extends StatefulWidget {
  const ResidentHomePage({super.key, required this.onSeeAll});

  final VoidCallback onSeeAll;

  @override
  State<ResidentHomePage> createState() => _ResidentHomePageState();
}

class _ResidentHomePageState extends State<ResidentHomePage> {
  ReportStatus? _status;
  ReportCategory? _category;

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final reports = deps.reports;
    final text = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: reports,
      builder: (context, _) {
        final latest = ReportFilter(status: _status, category: _category)
            .apply(reports.published);
        return PageList(
          onRefresh: reports.refresh,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Halo, ${deps.auth.user?.displayName ?? 'Warga'}!',
                          style: text.headlineSmall),
                      Text('Ada yang perlu diperbaiki di sekitar kita?',
                          style: text.bodySmall),
                    ],
                  ),
                ),
                const CircleAvatar(
                  backgroundColor: AppColors.apricot,
                  foregroundColor: AppColors.ink,
                  child: Icon(Icons.person_rounded),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FadeSlideIn(
              child: LivingGradient(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Bantu lingkungan jadi\nlebih nyaman.',
                          style: TextStyle(
                              fontFamily: AppFonts.display,
                              fontSize: 25,
                              fontWeight: FontWeight.w700,
                              height: 1.25,
                              color: Colors.white)),
                      const SizedBox(height: 16),
                      Pressable(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.celadonDeep),
                          onPressed: () => openCreateReport(context),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Buat Laporan'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            FadeSlideIn(
              order: 2,
              child: Row(
                children: [
                  Expanded(
                    child: StatTile(
                        label: 'Total',
                        value: reports.published.length,
                        status: ReportStatus.submitted),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatTile(
                        label: 'Diproses',
                        value: reports.count(ReportStatus.inProgress),
                        status: ReportStatus.inProgress),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatTile(
                        label: 'Selesai',
                        value: reports.count(ReportStatus.resolved),
                        status: ReportStatus.resolved),
                  ),
                ],
              ),
            ),
            SectionTitle('Laporan terbaru',
                action: 'Lihat semua', onAction: widget.onSeeAll),
            Row(
              children: [
                Expanded(
                  child: FilterMenu<ReportStatus>(
                    label: 'Status',
                    value: _status,
                    values: ReportStatus.values.sublist(1),
                    labelOf: (s) => s.label,
                    onChanged: (v) => setState(() => _status = v),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilterMenu<ReportCategory>(
                    label: 'Kategori',
                    value: _category,
                    values: ReportCategory.values,
                    labelOf: (c) => c.label,
                    onChanged: (v) => setState(() => _category = v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...reportResults(context, reports, latest.take(4).toList(),
                limit: 4, onMore: widget.onSeeAll),
          ],
        );
      },
    );
  }
}
