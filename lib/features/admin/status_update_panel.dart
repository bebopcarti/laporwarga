import 'package:flutter/material.dart';

import '../../core/widgets/components.dart';
import '../../data/app_exception.dart';
import '../../data/models/enums.dart';
import '../../data/models/report.dart';
import '../../state/app_scope.dart';

class StatusUpdatePanel extends StatefulWidget {
  const StatusUpdatePanel({super.key, required this.report});

  final Report report;

  @override
  State<StatusUpdatePanel> createState() => _StatusUpdatePanelState();
}

class _StatusUpdatePanelState extends State<StatusUpdatePanel> {
  final _note = TextEditingController();
  ReportStatus? _next;
  late ReportPriority _priority = widget.report.priority;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final deps = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final repo = deps.reports.repository;
    final user = deps.auth.user!;
    final next = _next;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (next == null) {
        await repo.addNote(widget.report.id, _note.text, user,
            priority: _priority);
      } else {
        await repo.updateStatus(widget.report.id, next, _note.text, user,
            priority: _priority);
      }
      messenger.showSnackBar(
          const SnackBar(content: Text('Perubahan tersimpan di timeline.')));
      if (mounted) _note.clear();
    } on AppException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Gagal menyimpan. Coba lagi.';
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final options = widget.report.status.nextAllowed;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Status', style: text.titleSmall),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Tetap'),
                selected: _next == null,
                onSelected: (_) => setState(() => _next = null),
              ),
              for (final s in options)
                ChoiceChip(
                  label: Text(s.label),
                  selected: _next == s,
                  onSelected: (_) => setState(() => _next = s),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text('Prioritas', style: text.titleSmall),
          Wrap(
            spacing: 8,
            children: [
              for (final p in ReportPriority.values)
                ChoiceChip(
                  label: Text(p.label),
                  selected: _priority == p,
                  onSelected: (_) => setState(() => _priority = p),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            minLines: 2,
            maxLines: 4,
            maxLength: 300,
            decoration: const InputDecoration(
                labelText: 'Catatan tindak lanjut *',
                hintText: 'Sudah diteruskan ke petugas kebersihan'),
          ),
          if (_error != null) ...[
            NoticeBox(_error!, warning: true),
            const SizedBox(height: 10),
          ],
          PrimaryButton(label: 'Simpan', busy: _saving, onPressed: _save),
        ],
      ),
    );
  }
}
