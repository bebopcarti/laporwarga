import 'enums.dart';

class ReportUpdate {
  const ReportUpdate({
    required this.status,
    required this.note,
    required this.changedBy,
    required this.at,
  });

  final ReportStatus status;
  final String note;
  final String changedBy;
  final DateTime at;
}
