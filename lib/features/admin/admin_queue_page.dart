import 'package:flutter/material.dart';

import '../../core/widgets/components.dart';
import '../../data/models/enums.dart';
import '../../state/app_scope.dart';
import '../../state/reports_controller.dart';
import '../shared/report_results.dart';
import '../shared/tab_shell.dart';

class AdminQueuePage extends StatefulWidget {
  const AdminQueuePage({super.key, this.initialStatus});

  final ReportStatus? initialStatus;

  @override
  State<AdminQueuePage> createState() => _AdminQueuePageState();
}

class _AdminQueuePageState extends State<AdminQueuePage> {
  static const _page = 10;
  late ReportStatus? _status = widget.initialStatus;
  ReportCategory? _category;
  ReportPriority? _priority;
  bool _newestFirst = true;
  int _limit = _page;

  void _filter(VoidCallback change) => setState(() {
        change();
        _limit = _page;
      });

  @override
  Widget build(BuildContext context) {
    final reports = AppScope.of(context).reports;
    return ListenableBuilder(
      listenable: reports,
      builder: (context, _) {
        var items = ReportFilter(
                status: _status, category: _category, priority: _priority)
            .apply(reports.published);
        if (!_newestFirst) items = items.reversed.toList();
        return PageList(
          onRefresh: reports.refresh,
          children: [
            Text('Antrean', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            FilterMenu<ReportStatus>(
              label: 'Status',
              value: _status,
              values: ReportStatus.values.sublist(1),
              labelOf: (s) => s.label,
              onChanged: (v) => _filter(() => _status = v),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: FilterMenu<ReportCategory>(
                    label: 'Kategori',
                    value: _category,
                    values: ReportCategory.values,
                    labelOf: (c) => c.label,
                    onChanged: (v) => _filter(() => _category = v),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilterMenu<ReportPriority>(
                    label: 'Prioritas',
                    value: _priority,
                    values: ReportPriority.values,
                    labelOf: (p) => p.label,
                    onChanged: (v) => _filter(() => _priority = v),
                  ),
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => _filter(() => _newestFirst = !_newestFirst),
                icon: const Icon(Icons.swap_vert_rounded),
                label: Text(_newestFirst ? 'Terbaru dulu' : 'Terlama dulu'),
              ),
            ),
            ...reportResults(context, reports, items,
                limit: _limit,
                showPriority: true,
                onMore: () => setState(() => _limit += _page)),
          ],
        );
      },
    );
  }
}
