import 'package:flutter/foundation.dart';

import '../core/utils/validators.dart';
import '../data/app_exception.dart';
import '../data/models/ai_analysis.dart';
import '../data/models/enums.dart';
import '../data/models/profile.dart';
import '../data/models/report.dart';
import '../data/models/report_attachment.dart';
import '../data/repositories/report_repository.dart';
import '../data/services/ai_service.dart';
import '../data/services/photo_service.dart';

enum AiState { idle, analyzing, success, unavailable }

/// Logic alur Buat Laporan -> Review AI -> Kirim.
class ReportFormController extends ChangeNotifier {
  ReportFormController({
    required this.repository,
    required this.aiService,
    required this.photoService,
    required this.user,
    Report? draft,
  })  : id = draft?.id ?? 'report-${DateTime.now().microsecondsSinceEpoch}',
        _createdAt = draft?.createdAt ?? DateTime.now(),
        title = draft?.title ?? '',
        description = draft?.description ?? '',
        location = draft?.location ?? '',
        category = draft?.category,
        priority = draft?.priority ?? ReportPriority.normal,
        photos = [...?draft?.attachments],
        analysis = draft?.ai;

  static const maxPhotos = 3;

  final ReportRepository repository;
  final AiService aiService;
  final PhotoService photoService;
  final Profile user;

  /// Tetap sama selama form hidup, jadi kirim ulang tidak menggandakan laporan.
  final String id;
  final DateTime _createdAt;

  String title;
  String description;
  String location;
  ReportCategory? category;
  ReportPriority priority;
  final List<ReportAttachment> photos;
  AiAnalysis? analysis;
  AiState aiState = AiState.idle;
  String? aiMessage;
  bool confirmed = false;
  bool saving = false;
  String? error;
  bool _disposed = false;

  bool get busy => saving || aiState == AiState.analyzing;
  bool get canAddPhoto => photos.length < maxPhotos;

  void setCategory(ReportCategory? value) {
    category = value;
    _notify();
  }

  void setPriority(ReportPriority value) {
    priority = value;
    _notify();
  }

  void setConfirmed(bool value) {
    confirmed = value;
    _notify();
  }

  Future<void> addPhoto(PhotoSource source) async {
    if (!canAddPhoto) return;
    try {
      final photo = await photoService.pick(source);
      if (photo != null && canAddPhoto) photos.add(photo);
    } catch (_) {
      error = 'Foto gagal diambil. Coba lagi.';
    }
    _notify();
  }

  void removePhoto(String photoId) {
    photos.removeWhere((p) => p.id == photoId);
    _notify();
  }

  Future<bool> analyze() async {
    if (busy || Validators.description(description) != null) return false;
    aiState = AiState.analyzing;
    aiMessage = null;
    confirmed = false;
    _notify();
    try {
      final result = await aiService
          .analyze(
              reportId: id, description: description, photos: List.of(photos))
          .timeout(const Duration(seconds: 30));
      analysis = result;
      title = result.title;
      description = result.description;
      category = result.category;
      priority = result.priority;
      aiState = AiState.success;
      _notify();
      return true;
    } on AppException catch (e) {
      aiMessage = e.message;
    } catch (_) {
      aiMessage = 'Analisis AI tidak tersedia, laporan tetap dapat dikirim.';
    }
    aiState = AiState.unavailable;
    _notify();
    return false;
  }

  /// Warga menolak saran AI dan melanjutkan manual.
  void discardAnalysis() {
    analysis = null;
    title = '';
    aiState = AiState.idle;
    confirmed = false;
    _notify();
  }

  Future<bool> saveDraft() => _guard(() async {
        if (description.trim().isEmpty) {
          throw const AppException(
              'Isi deskripsi dulu sebelum menyimpan draft.');
        }
        await repository.saveDraft(_build(), user);
      });

  Future<Report?> submit() async {
    Report? sent;
    await _guard(() async {
      final problem = Validators.description(description);
      if (problem != null) throw AppException(problem);
      if (category == null) throw const AppException('Pilih kategori laporan.');
      if (analysis != null && !confirmed) {
        throw const AppException(
            'Centang konfirmasi bahwa isi laporan sudah benar.');
      }
      await repository.saveDraft(_build(), user);
      sent = await repository.submit(id, user);
    });
    return sent;
  }

  Report _build() {
    final text = description.trim();
    final fallbackTitle =
        text.length > 48 ? '${text.substring(0, 45)}...' : text;
    return Report(
      id: id,
      communityId: user.communityId,
      createdBy: user.id,
      title: title.trim().isEmpty ? fallbackTitle : title.trim(),
      description: text,
      category: category,
      priority: priority,
      status: ReportStatus.draft,
      location: location.trim().isEmpty ? null : location.trim(),
      attachments: List.unmodifiable(photos),
      ai: analysis,
      humanConfirmedAi: analysis != null && confirmed,
      createdAt: _createdAt,
      updatedAt: DateTime.now(),
    );
  }

  Future<bool> _guard(Future<void> Function() action) async {
    if (busy) return false;
    saving = true;
    error = null;
    _notify();
    try {
      await action();
      return true;
    } on AppException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Gagal menyimpan. Coba lagi.';
    } finally {
      saving = false;
      _notify();
    }
    return false;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
