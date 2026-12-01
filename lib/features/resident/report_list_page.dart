import 'package:flutter/material.dart';

import '../../core/widgets/components.dart';
import '../../data/models/enums.dart';
import '../../state/app_scope.dart';
import '../../state/reports_controller.dart';
import '../shared/report_results.dart';
import '../shared/tab_shell.dart';

class ReportListPage extends StatefulWidget {
  const ReportListPage({super.key});

  @override
  State<ReportListPage> createState() => _ReportListPageState();
}

class _ReportListPageState extends State<ReportListPage> {
  static const _page = 10;
  final _search = TextEditingController();
  ReportStatus? _status;
  ReportCategory? _category;
  int _limit = _page;

  void _filter(VoidCallback change) => setState(() {
        change();
        _limit = _page;
      });

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reports = AppScope.of(context).reports;
    return ListenableBuilder(
      listenable: reports,
      builder: (context, _) {
        final items = ReportFilter(
                query: _search.text, status: _status, category: _category)
            .apply(reports.all);
        return PageList(
          onRefresh: reports.refresh,
          children: [
            Text('Daftar Laporan',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            TextField(
              controller: _search,
              onChanged: (_) => _filter(() {}),
              decoration: const InputDecoration(
                  hintText: 'Cari judul atau kode',
                  prefixIcon: Icon(Icons.search_rounded)),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilterMenu<ReportStatus>(
                    label: 'Status',
                    value: _status,
                    values: ReportStatus.values,
                    labelOf: (s) => s.label,
                    onChanged: (v) => _filter(() => _status = v),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilterMenu<ReportCategory>(
                    label: 'Kategori',
                    value: _category,
                    values: ReportCategory.values,
                    labelOf: (c) => c.label,
                    onChanged: (v) => _filter(() => _category = v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ...reportResults(context, reports, items,
                limit: _limit, onMore: () => setState(() => _limit += _page)),
          ],
        );
      },
    );
  }
}
