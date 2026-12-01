import 'package:flutter/foundation.dart';

class AffectedReports extends ChangeNotifier {
  AffectedReports._();
  static final instance = AffectedReports._();

  final Set<String> _supportedIds = {};
  final Map<String, int> _baseCounts = {};

  bool isSupported(String reportId) => _supportedIds.contains(reportId);

  int countOf(String reportId) {
    final base = _baseCounts.putIfAbsent(
      reportId,
          () => (reportId.hashCode.abs() % 7) + 1,
    );
    return base + (_supportedIds.contains(reportId) ? 1 : 0);
  }

  void toggle(String reportId) {
    if (_supportedIds.contains(reportId)) {
      _supportedIds.remove(reportId);
    } else {
      _supportedIds.add(reportId);
    }
    notifyListeners();
  }
}