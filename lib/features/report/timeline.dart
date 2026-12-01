import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/visuals.dart';
import '../../data/models/report_update.dart';

class TimelineEntry extends StatelessWidget {
  const TimelineEntry(this.update,
      {super.key, this.last = false, this.heading, this.onTap});

  final ReportUpdate update;
  final bool last;
  final String? heading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tone = update.status.tone;
    return InkWell(
      onTap: onTap,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: tone.fill,
                  child: Icon(update.status.icon, size: 18, color: tone.ink),
                ),
                if (!last)
                  Expanded(child: Container(width: 2, color: AppColors.border)),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (heading != null)
                      Text(heading!, style: text.titleMedium),
                    Text(update.status.label, style: text.titleSmall),
                    Text(update.note),
                    Text('${update.changedBy} · ${formatDateTime(update.at)}',
                        style: text.bodySmall),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
