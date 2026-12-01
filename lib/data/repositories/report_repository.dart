import '../models/enums.dart';
import '../models/profile.dart';
import '../models/report.dart';

/// Kontrak data laporan. UI hanya mengenal kelas ini.
abstract interface class ReportRepository {
  /// Berbunyi setiap data berubah (nantinya dari Supabase Realtime atau refresh).
  Stream<void> get changes;

  /// Laporan yang boleh dilihat [viewer].
  Future<List<Report>> fetchVisible(Profile viewer);

  /// Buat atau perbarui draft. Aman dipanggil berulang dengan id yang sama.
  Future<Report> saveDraft(Report draft, Profile actor);

  Future<Report> submit(String reportId, Profile actor);

  Future<void> deleteDraft(String reportId, Profile actor);

  /// Khusus admin. [note] wajib diisi.
  Future<Report> updateStatus(
      String reportId, ReportStatus status, String note, Profile actor,
      {ReportPriority? priority});

  /// Catatan tindak lanjut tanpa mengubah status.
  Future<Report> addNote(String reportId, String note, Profile actor,
      {ReportPriority? priority});
}
