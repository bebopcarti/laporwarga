import 'package:flutter/material.dart';

import '../../core/widgets/components.dart';
import '../../data/models/report.dart';
import '../../state/affected_reports.dart';
import '../../state/reports_controller.dart';
import 'navigation.dart';
import 'tab_shell.dart';

/// Daftar kartu dengan loading, error, kosong, dan "muat lebih banyak".
List<Widget> reportResults(
    BuildContext context,
    ReportsController reports,
    List<Report> items, {
      required int limit,
      required VoidCallback onMore,
      bool showPriority = false,
      String emptyTitle = 'Belum ada laporan',
      String emptyMessage = 'Laporan yang cocok akan muncul di sini.',
    }) =>
    asyncContent(
      loading: reports.loading,
      error: reports.error,
      isEmpty: items.isEmpty,
      onRetry: reports.refresh,
      emptyView: MessageView(title: emptyTitle, message: emptyMessage),
      errorView: (message, retry) => MessageView(
        title: 'Belum bisa memuat',
        message: message,
        icon: Icons.wifi_off_rounded,
        actionLabel: 'Coba lagi',
        onAction: retry,
      ),
      builder: () => [
        for (final r in items.take(limit))
          Column(
            key: ValueKey(r.id),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ReportCard(
                r,
                showPriority: showPriority,
                onTap: () => openReport(context, r),
              ),
              ListenableBuilder(
                listenable: AffectedReports.instance,
                builder: (context, _) {
                  final store = AffectedReports.instance;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: AffectedButton(
                        compact: true,
                        supported: store.isSupported(r.id),
                        count: store.countOf(r.id),
                        onTap: () => store.toggle(r.id),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        if (items.length > limit)
          OutlinedButton(
              onPressed: onMore, child: const Text('Muat lebih banyak')),
      ],
    );