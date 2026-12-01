import 'dart:async';
import 'dart:math';

import '../app_exception.dart';
import '../models/enums.dart';
import '../models/profile.dart';
import '../models/report.dart';
import '../models/report_update.dart';
import 'report_repository.dart';
import 'seed_reports.dart';

/// Meniru aturan akses yang nantinya ditegakkan oleh RLS.
class MockReportRepository implements ReportRepository {
  MockReportRepository({this.delay = const Duration(milliseconds: 350)}) {
    for (final r in seedReports(DateTime.now())) {
      _reports[r.id] = r;
    }
  }

  final Duration delay;
  final Map<String, Report> _reports = {};
  final _changes = StreamController<void>.broadcast();
  final _random = Random();

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<List<Report>> fetchVisible(Profile viewer) async {
    await Future<void>.delayed(delay);
    return _reports.values
        .where((r) =>
            r.communityId == viewer.communityId &&
            (r.status != ReportStatus.draft || r.createdBy == viewer.id))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<Report> saveDraft(Report draft, Profile actor) async {
    await Future<void>.delayed(delay);
    final existing = _reports[draft.id];
    if (draft.createdBy != actor.id || draft.communityId != actor.communityId) {
      throw const AppException('Kamu tidak memiliki akses ke draft ini.');
    }
    if (existing != null && existing.status != ReportStatus.draft) {
      throw const AppException('Laporan yang sudah dikirim tidak bisa diubah.');
    }
    return _store(
        draft.copyWith(status: ReportStatus.draft, updatedAt: DateTime.now()));
  }

  @override
  Future<Report> submit(String reportId, Profile actor) async {
    await Future<void>.delayed(delay);
    final r = _own(reportId, actor);
    if (r.status != ReportStatus.draft)
      return r; // kirim ulang tidak membuat duplikat
    if (r.description.trim().isEmpty || r.category == null) {
      throw const AppException(
          'Deskripsi dan kategori wajib diisi sebelum mengirim.');
    }
    final now = DateTime.now();
    final hex = _random
        .nextInt(0x7FFFFFFF)
        .toRadixString(16)
        .toUpperCase()
        .padLeft(8, '0');
    return _store(r.copyWith(
      code: 'LW-$hex',
      status: ReportStatus.submitted,
      createdAt: now,
      updatedAt: now,
      updates: [
        ReportUpdate(
            status: ReportStatus.submitted,
            note: 'Laporan dikirim.',
            changedBy: 'Warga',
            at: now),
      ],
    ));
  }

  @override
  Future<void> deleteDraft(String reportId, Profile actor) async {
    await Future<void>.delayed(delay);
    if (_own(reportId, actor).status != ReportStatus.draft) {
      throw const AppException('Hanya draft yang bisa dihapus.');
    }
    _reports.remove(reportId);
    _changes.add(null);
  }

  @override
  Future<Report> updateStatus(
      String reportId, ReportStatus status, String note, Profile actor,
      {ReportPriority? priority}) async {
    await Future<void>.delayed(delay);
    final r = _managed(reportId, actor);
    if (!r.status.nextAllowed.contains(status)) {
      throw AppException(
          'Status "${r.status.label}" tidak bisa diubah ke "${status.label}".');
    }
    return _appendUpdate(r, status, note, actor, priority);
  }

  @override
  Future<Report> addNote(String reportId, String note, Profile actor,
      {ReportPriority? priority}) async {
    await Future<void>.delayed(delay);
    final r = _managed(reportId, actor);
    return _appendUpdate(r, r.status, note, actor, priority);
  }

  Report _appendUpdate(Report r, ReportStatus status, String note,
      Profile actor, ReportPriority? priority) {
    if (note.trim().isEmpty)
      throw const AppException('Catatan tindak lanjut wajib diisi.');
    final now = DateTime.now();
    return _store(r.copyWith(
      status: status,
      priority: priority,
      updatedAt: now,
      updates: [
        ...r.updates,
        ReportUpdate(
            status: status,
            note: note.trim(),
            changedBy: actor.displayName,
            at: now),
      ],
    ));
  }

  Report _own(String id, Profile actor) {
    final r = _reports[id];
    if (r == null || r.createdBy != actor.id) {
      throw const AppException('Laporan tidak ditemukan atau bukan milikmu.');
    }
    return r;
  }

  Report _managed(String id, Profile actor) {
    final r = _reports[id];
    if (!actor.isAdmin ||
        r == null ||
        r.communityId != actor.communityId ||
        r.status == ReportStatus.draft) {
      throw const AppException(
          'Hanya pengurus lingkungan ini yang bisa mengubah laporan.');
    }
    return r;
  }

  Report _store(Report r) {
    _reports[r.id] = r;
    _changes.add(null);
    return r;
  }
}
