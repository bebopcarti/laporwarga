import 'ai_analysis.dart';
import 'enums.dart';
import 'report_attachment.dart';
import 'report_update.dart';

class Report {
  const Report({
    required this.id,
    required this.communityId,
    required this.createdBy,
    required this.title,
    required this.description,
    required this.category,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.code,
    this.priority = ReportPriority.normal,
    this.location,
    this.attachments = const [],
    this.updates = const [],
    this.ai,
    this.humanConfirmedAi = false,
  });

  final String id;
  final String communityId;
  final String createdBy;

  /// Diberikan saat laporan dikirim, mis. LW-7A31C4F2.
  final String? code;
  final String title;
  final String description;

  /// Null selama draft belum memilih kategori.
  final ReportCategory? category;
  final ReportPriority priority;
  final ReportStatus status;
  final String? location;
  final List<ReportAttachment> attachments;
  final List<ReportUpdate> updates;
  final AiAnalysis? ai;
  final bool humanConfirmedAi;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get displayTitle => title.trim().isNotEmpty ? title : description;

  Report copyWith({
    String? code,
    String? title,
    String? description,
    ReportCategory? category,
    ReportPriority? priority,
    ReportStatus? status,
    String? location,
    List<ReportAttachment>? attachments,
    List<ReportUpdate>? updates,
    AiAnalysis? ai,
    bool? humanConfirmedAi,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      Report(
        id: id,
        communityId: communityId,
        createdBy: createdBy,
        code: code ?? this.code,
        title: title ?? this.title,
        description: description ?? this.description,
        category: category ?? this.category,
        priority: priority ?? this.priority,
        status: status ?? this.status,
        location: location ?? this.location,
        attachments: attachments ?? this.attachments,
        updates: updates ?? this.updates,
        ai: ai ?? this.ai,
        humanConfirmedAi: humanConfirmedAi ?? this.humanConfirmedAi,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}
