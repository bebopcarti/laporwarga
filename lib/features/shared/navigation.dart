import 'package:flutter/material.dart';

import '../../data/models/enums.dart';
import '../../data/models/report.dart';
import '../../state/app_scope.dart';
import '../report/create_report_page.dart';
import '../report/report_detail_page.dart';

/// Draft dibuka di form, laporan terkirim dibuka di detail.
void openReport(BuildContext context, Report report) {
  Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => report.status == ReportStatus.draft &&
              report.createdBy == AppScope.of(context).auth.user?.id
          ? CreateReportPage(draft: report)
          : ReportDetailPage(reportId: report.id),
    ),
  );
}

void openCreateReport(BuildContext context) => Navigator.push(
    context, MaterialPageRoute<void>(builder: (_) => const CreateReportPage()));
