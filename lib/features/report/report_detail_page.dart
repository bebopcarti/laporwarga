import 'package:flutter/material.dart';

import '../../core/theme/app_gradients.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/components.dart';
import '../../data/models/enums.dart';
import '../../state/affected_reports.dart';
import '../../state/app_scope.dart';
import '../admin/status_update_panel.dart';
import 'ai_insight.dart';
import 'timeline.dart';

/// Detail untuk warga; pengurus mendapat panel tindak lanjut tambahan.
class ReportDetailPage extends StatelessWidget {
  const ReportDetailPage({super.key, required this.reportId});

  final String reportId;

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final text = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: deps.reports,
      builder: (context, _) {
        final r = deps.reports.byId(reportId);
        final isAdmin = deps.auth.user?.isAdmin ?? false;
        return Scaffold(
          appBar:
          AppBar(title: Text(isAdmin ? 'Tindak Lanjut' : 'Detail Laporan')),
          body: r == null
              ? Center(
            child: deps.reports.loading
                ? const CircularProgressIndicator()
                : const MessageView(
                title: 'Laporan tidak ditemukan',
                message:
                'Mungkin sudah dihapus atau kamu tidak punya akses.'),
          )
              : SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectableText(r.code ?? 'Draft', style: text.bodySmall),
                Text(r.displayTitle, style: text.headlineSmall),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    StatusBadge(r.status),
                    Pill(
                        label: 'Prioritas ${r.priority.label}',
                        fill: const Color(0xFFE6EDF2), // Soft Copenhagen Blue
                        ink: const Color(0xFF3F5668)),
                  ],
                ),
                const SizedBox(height: 14),
                AppCard(
                  child: Row(
                    children: [
                      CategoryIcon(r.category),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.category?.label ?? 'Tanpa kategori',
                                style: text.titleSmall),
                            Text(r.location ?? 'Lokasi belum diisi'),
                            Text(
                                'Dilaporkan oleh Warga · ${formatDateTime(r.createdAt)}',
                                style: text.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (r.attachments.isNotEmpty) ...[
                  const SectionTitle('Foto'),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final p in r.attachments) PhotoTile(p)
                    ],
                  ),
                ],
                const SectionTitle('Deskripsi'),
                Text(r.description),
                if (!isAdmin && r.status != ReportStatus.draft) ...[
                  const SizedBox(height: 16),
                  ListenableBuilder(
                    listenable: AffectedReports.instance,
                    builder: (context, _) {
                      final store = AffectedReports.instance;
                      return AffectedButton(
                        supported: store.isSupported(r.id),
                        count: store.countOf(r.id),
                        onTap: () => store.toggle(r.id),
                      );
                    },
                  ),
                ],
                if (r.ai != null) ...[
                  const SizedBox(height: 16),
                  AiInsight(r.ai!, colors: AppGradients.sageMist),
                ],
                if (isAdmin && r.status != ReportStatus.draft) ...[
                  const SectionTitle('Perbarui laporan'),
                  // Kunci per status agar pilihan di panel ikut direset.
                  StatusUpdatePanel(report: r, key: ValueKey(r.status)),
                ],
                const SectionTitle('Timeline'),
                for (var i = 0; i < r.updates.length; i++)
                  TimelineEntry(r.updates[i],
                      last: i == r.updates.length - 1),
              ],
            ),
          ),
        );
      },
    );
  }
}