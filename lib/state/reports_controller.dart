import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/models/enums.dart';
import '../data/models/profile.dart';
import '../data/models/report.dart';
import '../data/repositories/report_repository.dart';

/// Satu sumber data laporan untuk semua layar.
class ReportsController extends ChangeNotifier {
  ReportsController(this.repository) {
    _sub = repository.changes.listen((_) => refresh());
  }

  final ReportRepository repository;
  late final StreamSubscription<void> _sub;
  Profile? _viewer;
  int _request = 0;

  List<Report> all = const [];
  bool loading = false;
  String? error;

  /// Laporan terkirim (tanpa draft).
  List<Report> get published =>
      all.where((r) => r.status != ReportStatus.draft).toList();

  List<Report> get drafts =>
      all.where((r) => r.status == ReportStatus.draft).toList();

  int count(ReportStatus status) => all.where((r) => r.status == status).length;

  Report? byId(String id) {
    for (final r in all) {
      if (r.id == id) return r;
    }
    return null;
  }

  Future<void> setViewer(Profile? viewer) async {
    _viewer = viewer;
    all = const [];
    error = null;
    await refresh();
  }

  Future<void> refresh() async {
    final viewer = _viewer;
    final request = ++_request;
    if (viewer == null) {
      loading = false;
      notifyListeners();
      return;
    }
    loading = true;
    notifyListeners();
    try {
      final result = await repository.fetchVisible(viewer);
      if (request != _request) return; // ada permintaan yang lebih baru
      all = result;
      error = null;
    } catch (_) {
      if (request != _request) return;
      error = 'Gagal memuat laporan. Periksa koneksi lalu coba lagi.';
    }
    loading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

class ReportFilter {
  const ReportFilter(
      {this.query = '', this.status, this.category, this.priority});

  final String query;
  final ReportStatus? status;
  final ReportCategory? category;
  final ReportPriority? priority;

  List<Report> apply(List<Report> input) {
    final q = query.trim().toLowerCase();
    return input
        .where((r) =>
            (status == null || r.status == status) &&
            (category == null || r.category == category) &&
            (priority == null || r.priority == priority) &&
            (q.isEmpty ||
                r.displayTitle.toLowerCase().contains(q) ||
                (r.code ?? '').toLowerCase().contains(q)))
        .toList();
  }
}
