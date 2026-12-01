import 'package:flutter/material.dart';

import '../../core/utils/formatters.dart';
import '../../core/widgets/components.dart';
import '../../state/app_scope.dart';
import '../report/timeline.dart';
import '../shared/navigation.dart';
import '../shared/tab_shell.dart';

class AdminHistoryPage extends StatefulWidget {
  const AdminHistoryPage({super.key});

  @override
  State<AdminHistoryPage> createState() => _AdminHistoryPageState();
}

class _AdminHistoryPageState extends State<AdminHistoryPage> {
  static const _page = 20;
  DateTimeRange? _range;
  int _limit = _page;

  Future<void> _pickRange() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2025),
      lastDate: DateTime.now(),
      initialDateRange: _range,
    );
    if (range != null && mounted) {
      setState(() {
        _range = range;
        _limit = _page;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final reports = AppScope.of(context).reports;
    return ListenableBuilder(
      listenable: reports,
      builder: (context, _) {
        final range = _range;
        final entries = [
          for (final r in reports.published)
            for (final u in r.updates)
              if (range == null ||
                  (!u.at.isBefore(range.start) &&
                      u.at.isBefore(DateUtils.addDaysToDate(range.end, 1))))
                (report: r, update: u),
        ]..sort((a, b) => b.update.at.compareTo(a.update.at));
        return PageList(
          onRefresh: reports.refresh,
          children: [
            Text('Riwayat', style: Theme.of(context).textTheme.headlineSmall),
            Wrap(
              spacing: 8,
              children: [
                TextButton.icon(
                  onPressed: _pickRange,
                  icon: const Icon(Icons.date_range_rounded),
                  label: Text(range == null
                      ? 'Semua tanggal'
                      : '${formatDate(range.start)} – ${formatDate(range.end)}'),
                ),
                if (range != null)
                  TextButton(
                      onPressed: () => setState(() => _range = null),
                      child: const Text('Reset')),
              ],
            ),
            const SizedBox(height: 8),
            if (entries.isEmpty)
              const MessageView(
                  title: 'Belum ada riwayat',
                  message: 'Tidak ada perubahan pada rentang ini.'),
            for (var i = 0; i < entries.length && i < _limit; i++)
              TimelineEntry(
                entries[i].update,
                heading: entries[i].report.displayTitle,
                last: i == entries.length - 1,
                onTap: () => openReport(context, entries[i].report),
              ),
            if (entries.length > _limit)
              OutlinedButton(
                  onPressed: () => setState(() => _limit += _page),
                  child: const Text('Muat lebih banyak')),
          ],
        );
      },
    );
  }
}
