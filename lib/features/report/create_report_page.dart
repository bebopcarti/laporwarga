import 'package:flutter/material.dart';

import '../../core/utils/validators.dart';
import '../../core/widgets/components.dart';
import '../../data/models/enums.dart';
import '../../data/models/report.dart';
import '../../data/services/photo_service.dart';
import '../../state/app_scope.dart';
import '../../state/report_form_controller.dart';
import 'ai_loading.dart';
import 'review_report_page.dart';
import 'submit_success_page.dart';

class CreateReportPage extends StatefulWidget {
  const CreateReportPage({super.key, this.draft});

  final Report? draft;

  @override
  State<CreateReportPage> createState() => _CreateReportPageState();
}

class _CreateReportPageState extends State<CreateReportPage> {
  final _form = GlobalKey<FormState>();
  ReportFormController? _controller;

  /// Naik setiap kembali dari review agar field menampilkan teks terbaru.
  int _revision = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final deps = AppScope.of(context);
    _controller ??= ReportFormController(
      repository: deps.reports.repository,
      aiService: deps.ai,
      photoService: deps.photos,
      user: deps.auth.user!,
      draft: widget.draft,
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _analyze(ReportFormController form) async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    if (await form.analyze() && mounted) _review(form);
  }

  Future<void> _review(ReportFormController form) async {
    if (!_form.currentState!.validate()) return;
    await Navigator.push(
        context,
        MaterialPageRoute<void>(
            builder: (_) => ReviewReportPage(controller: form)));
    if (mounted) setState(() => _revision++);
  }

  Future<void> _saveDraft(ReportFormController form) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    if (await form.saveDraft() && mounted) {
      navigator.pop();
      messenger.showSnackBar(const SnackBar(
          content: Text('Draft disimpan. Lihat di tab Laporan.')));
    }
  }

  Future<void> _delete(ReportFormController form) async {
    final deps = AppScope.of(context);
    final navigator = Navigator.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus draft?'),
        content: const Text('Draft yang dihapus tidak bisa dikembalikan.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await deps.reports.repository.deleteDraft(form.id, form.user);
      if (mounted) navigator.pop();
    } catch (_) {
      messenger.showSnackBar(
          const SnackBar(content: Text('Draft gagal dihapus. Coba lagi.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final form = _controller!;
    return ListenableBuilder(
      listenable: form,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: Text(widget.draft == null ? 'Buat Laporan' : 'Edit Draft'),
          actions: [
            if (widget.draft != null)
              IconButton(
                tooltip: 'Hapus draft',
                onPressed: form.busy ? null : () => _delete(form),
                icon: const Icon(Icons.delete_outline_rounded),
              ),
          ],
        ),
        body: Form(
          key: _form,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  initialValue: form.description,
                  // Teks bisa dirapikan AI; kunci memaksa field memuat ulang.
                  key: ValueKey(('description', form.analysis, _revision)),
                  onChanged: (v) => form.description = v,
                  enabled: !form.busy,
                  minLines: 4,
                  maxLines: 8,
                  maxLength: Validators.maxDescription,
                  decoration: const InputDecoration(
                    labelText: 'Apa masalahnya? *',
                    alignLabelWithHint: true,
                    hintText:
                        'Contoh: Selokan depan Gang 3 penuh sampah, air mulai menggenang.',
                  ),
                  validator: Validators.description,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  key: ValueKey(('location', _revision)),
                  initialValue: form.location,
                  onChanged: (v) => form.location = v,
                  decoration: const InputDecoration(
                    labelText: 'Lokasi singkat (disarankan)',
                    hintText: 'Gang 3 dekat pos ronda',
                    prefixIcon: Icon(Icons.place_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Kategori (opsional)',
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final c in ReportCategory.values)
                      ChoiceChip(
                        label: Text(c.label),
                        selected: form.category == c,
                        onSelected: (on) => form.setCategory(on ? c : null),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                    'Foto (${form.photos.length}/${ReportFormController.maxPhotos})',
                    style: Theme.of(context).textTheme.titleSmall),
                Text(
                    'Potret masalahnya saja. Hindari wajah, plat nomor, dan nomor rumah.',
                    style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final p in form.photos)
                      PhotoTile(p, onRemove: () => form.removePhoto(p.id)),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: form.canAddPhoto
                          ? () => form.addPhoto(PhotoSource.camera)
                          : null,
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: const Text('Kamera'),
                    ),
                    OutlinedButton.icon(
                      onPressed: form.canAddPhoto
                          ? () => form.addPhoto(PhotoSource.gallery)
                          : null,
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Galeri'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (form.aiState == AiState.analyzing) ...[
                  AiLoading(hasPhoto: form.photos.isNotEmpty),
                  const SizedBox(height: 12),
                ],
                if (form.aiState == AiState.unavailable) ...[
                  NoticeBox(form.aiMessage!, warning: true),
                  const SizedBox(height: 12),
                ],
                if (form.error != null) ...[
                  NoticeBox(form.error!, warning: true),
                  const SizedBox(height: 12),
                ],
                PrimaryButton(
                  label: 'Bantu susun dengan AI',
                  icon: Icons.auto_awesome_rounded,
                  onPressed: form.busy ? null : () => _analyze(form),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: form.busy ? null : () => _review(form),
                    child: const Text('Lanjut tanpa AI'),
                  ),
                ),
                Center(
                  child: TextButton.icon(
                    onPressed: form.busy ? null : () => _saveDraft(form),
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Simpan draft'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Dipakai halaman review setelah laporan terkirim.
void showSubmitSuccess(BuildContext context, Report report) {
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute<void>(builder: (_) => SubmitSuccessPage(report: report)),
    (route) => route.isFirst,
  );
}
