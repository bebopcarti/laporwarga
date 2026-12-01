import 'package:flutter/material.dart';

import '../../core/theme/app_gradients.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/components.dart';
import '../../data/models/ai_analysis.dart';
import '../../data/models/enums.dart';
import '../../state/report_form_controller.dart';
import 'ai_insight.dart';
import 'create_report_page.dart';

/// Review sebelum kirim, dipakai untuk jalur AI maupun manual.
class ReviewReportPage extends StatefulWidget {
  const ReviewReportPage({super.key, required this.controller});

  final ReportFormController controller;

  @override
  State<ReviewReportPage> createState() => _ReviewReportPageState();
}

class _ReviewReportPageState extends State<ReviewReportPage> {
  final _form = GlobalKey<FormState>();

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final report = await widget.controller.submit();
    if (report != null && mounted) showSubmitSuccess(context, report);
  }

  @override
  Widget build(BuildContext context) {
    final form = widget.controller;
    return Scaffold(
      appBar: AppBar(title: const Text('Periksa Laporan')),
      body: ListenableBuilder(
        listenable: form,
        builder: (context, _) {
          final AiAnalysis? ai = form.analysis;
          return Form(
            key: _form,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NoticeBox(ai != null
                      ? 'Ini hanya saran AI. Periksa dan ubah sesuai kenyataan.'
                      : 'Mode manual. Pastikan isinya sudah benar.'),
                  if (form.photos.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [for (final p in form.photos) PhotoTile(p)],
                    ),
                  ],
                  const SizedBox(height: 16),
                  TextFormField(
                    key: ValueKey(('title', ai)),
                    initialValue: form.title,
                    onChanged: (v) => form.title = v,
                    maxLength: 80,
                    decoration: const InputDecoration(labelText: 'Judul'),
                  ),
                  TextFormField(
                    initialValue: form.description,
                    onChanged: (v) => form.description = v,
                    minLines: 3,
                    maxLines: 8,
                    maxLength: Validators.maxDescription,
                    decoration: const InputDecoration(labelText: 'Deskripsi'),
                    validator: Validators.description,
                  ),
                  TextFormField(
                    initialValue: form.location,
                    onChanged: (v) => form.location = v,
                    decoration:
                        const InputDecoration(labelText: 'Lokasi singkat'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<ReportCategory>(
                    key: ValueKey(('category', form.category)),
                    initialValue: form.category,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Kategori *'),
                    items: [
                      for (final c in ReportCategory.values)
                        DropdownMenuItem(value: c, child: Text(c.label)),
                    ],
                    onChanged: form.setCategory,
                    validator: (v) => v == null ? 'Pilih kategori' : null,
                  ),
                  const SizedBox(height: 12),
                  Text('Prioritas yang disarankan',
                      style: Theme.of(context).textTheme.titleSmall),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final p in ReportPriority.values)
                        ChoiceChip(
                          label: Text(p.label),
                          selected: form.priority == p,
                          onSelected: (_) => form.setPriority(p),
                        ),
                    ],
                  ),
                  Text('Keputusan akhir ada di pengurus.',
                      style: Theme.of(context).textTheme.bodySmall),
                  if (ai != null) ...[
                    const SizedBox(height: 16),
                    AiInsight(ai, colors: AppGradients.sageMist),
                    TextButton.icon(
                      onPressed: () {
                        form.discardAnalysis();
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text(
                                    'Saran AI dibuang. Silakan isi manual.')));
                      },
                      icon: const Icon(Icons.thumb_down_alt_outlined),
                      label: const Text('Hasil AI kurang tepat'),
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: form.confirmed,
                      onChanged: (v) => form.setConfirmed(v ?? false),
                      title: const Text(
                          'Saya sudah memeriksa dan isi laporan ini benar.'),
                    ),
                  ],
                  const SizedBox(height: 12),
                  if (form.error != null) ...[
                    NoticeBox(form.error!, warning: true),
                    const SizedBox(height: 12),
                  ],
                  PrimaryButton(
                    label: 'Kirim Laporan',
                    icon: Icons.send_rounded,
                    busy: form.saving,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
