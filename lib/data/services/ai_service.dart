import '../models/ai_analysis.dart';
import '../models/report_attachment.dart';

/// Nanti diganti implementasi yang memanggil Edge Function `analyze-report`.
/// API key Gemini tidak boleh ada di aplikasi.
abstract interface class AiService {
  Future<AiAnalysis> analyze({
    required String reportId,
    required String description,
    required List<ReportAttachment> photos,
  });
}
