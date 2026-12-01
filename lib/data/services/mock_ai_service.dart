import '../app_exception.dart';
import '../models/ai_analysis.dart';
import '../models/enums.dart';
import '../models/report_attachment.dart';
import 'ai_service.dart';

/// Simulasi berbasis kata kunci, BUKAN AI sungguhan. Foto tidak dianalisis.
class MockAiService implements AiService {
  MockAiService({this.delay = const Duration(seconds: 2)});

  final Duration delay;

  /// Untuk menguji jalur fallback manual.
  bool simulateFailure = false;

  static const _keywords = {
    ReportCategory.drainage: [
      'selokan',
      'saluran',
      'got',
      'genang',
      'mampet',
      'banjir'
    ],
    ReportCategory.waste: ['sampah', 'bau', 'plastik'],
    ReportCategory.streetLighting: ['lampu', 'gelap', 'penerangan', 'tiang'],
    ReportCategory.road: ['jalan', 'lubang', 'paving', 'aspal'],
    ReportCategory.publicFacility: [
      'taman',
      'bangku',
      'pos',
      'pagar',
      'fasilitas'
    ],
  };

  static const _titles = {
    ReportCategory.drainage: 'Masalah saluran air',
    ReportCategory.waste: 'Penumpukan sampah',
    ReportCategory.road: 'Kerusakan jalan atau akses',
    ReportCategory.streetLighting: 'Gangguan penerangan jalan',
    ReportCategory.publicFacility: 'Kerusakan fasilitas umum',
    ReportCategory.other: 'Keluhan lingkungan',
  };

  @override
  Future<AiAnalysis> analyze({
    required String reportId,
    required String description,
    required List<ReportAttachment> photos,
  }) async {
    await Future<void>.delayed(delay);
    if (simulateFailure) {
      throw const AppException(
          'Analisis AI tidak tersedia, laporan tetap dapat dikirim.');
    }
    final text = description.trim();
    final words = text.toLowerCase().split(RegExp(r'[^a-z]+'));
    var category = ReportCategory.other;
    var best = 0;
    for (final entry in _keywords.entries) {
      final score = words.where((w) => entry.value.any(w.startsWith)).length;
      if (score > best) {
        best = score;
        category = entry.key;
      }
    }
    final urgent =
        words.any((w) => w == 'bahaya' || w == 'darurat' || w == 'roboh');
    return AiAnalysis(
      title: _titles[category]!,
      description: text,
      category: category,
      summary: text.length > 120 ? '${text.substring(0, 117)}...' : text,
      priority: urgent ? ReportPriority.urgent : ReportPriority.normal,
      observations: photos.isEmpty
          ? const []
          : [
              'Mode simulasi: ${photos.length} foto diterima, isinya belum dianalisis.'
            ],
      possibleIssue: 'Indikasi: ${_titles[category]!.toLowerCase()}.',
      limitations: 'Saran ini hasil simulasi dari teks saja.',
      nextStep: 'Pengurus perlu memeriksa lokasi secara langsung.',
      missingInformation: [
        if (!words.contains('sejak')) 'Sejak kapan masalah ini terjadi?',
        if (!words.contains('dekat') && !words.contains('depan'))
          'Di dekat mana tepatnya?',
      ],
    );
  }
}
