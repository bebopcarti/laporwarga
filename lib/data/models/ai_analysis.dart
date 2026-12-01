import 'enums.dart';

/// Mengikuti kontrak JSON di blueprint 8.5 dan 8.6.
class AiAnalysis {
  const AiAnalysis({
    required this.title,
    required this.description,
    required this.category,
    required this.summary,
    required this.priority,
    this.observations = const [],
    this.possibleIssue,
    this.limitations,
    this.nextStep,
    this.missingInformation = const [],
  });

  final String title;
  final String description;
  final ReportCategory category;
  final String summary;
  final ReportPriority priority;
  final List<String> observations;
  final String? possibleIssue;
  final String? limitations;
  final String? nextStep;
  final List<String> missingInformation;
}
