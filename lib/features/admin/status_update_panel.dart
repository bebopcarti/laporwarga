import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/widgets/components.dart';
import '../../data/app_exception.dart';
import '../../data/models/enums.dart';
import '../../data/models/report.dart';
import '../../data/models/report_attachment.dart';
import '../../state/app_scope.dart';
import '../../data/services/photo_service.dart';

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
  ReportAttachment? _proofPhoto;
  bool _saving = false;
  String? _error;

  static const _quickNotes = [
    'Sedang dicek ke lokasi oleh pengurus.',
    'Sudah diteruskan ke petugas kebersihan/teknisi.',
    'Penanganan selesai dan kondisi sudah normal.',
    'Laporan duplikat dengan tiket sebelumnya.',
  ];

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickProofPhoto(PhotoSource source) async {
    final deps = AppScope.of(context);
    try {
      final picked = await deps.photos.pick(source);
      if (picked != null && mounted) {
        setState(() {
          _proofPhoto = picked;
          _error = null;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Gagal mengambil foto bukti.');
      }
    }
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
      final finalNote = (_proofPhoto != null && next == ReportStatus.resolved)
          ? '${_note.text.trim()} [Bukti selesai: ${_proofPhoto!.name}]'
          : _note.text;
      if (next == null) {
        await repo.addNote(widget.report.id, finalNote, user,
            priority: _priority);
      } else {
        await repo.updateStatus(widget.report.id, next, finalNote, user,
            priority: _priority
        );
      }
      messenger.showSnackBar(
          const SnackBar(content: Text('Perubahan tersimpan di timeline.')));
      if (mounted) {
        _note.clear();
        setState(() {
          _proofPhoto = null;
          _next = null;
        });
      }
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
    final isResolving = _next == ReportStatus.resolved;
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
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final template in _quickNotes)
                ActionChip(
                  label: Text(template, style: const TextStyle(fontSize: 12)),
                  onPressed: () {
                    setState(() {
                      _note.text = template;
                    });
                  },
                ),
            ],
          ),

          if (isResolving) ...[
            const SizedBox(height: 12),
            Text('Foto bukti selesai (opsional)', style: text.titleSmall),
            const SizedBox(height: 6),
            if (_proofPhoto != null) ...[
              Row(
                children: [
                  PhotoTile(_proofPhoto!),
                  const SizedBox(width: 10),
                  TextButton.icon(
                    onPressed: _saving
                        ? null
                        : () => setState(() => _proofPhoto = null),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: const Text('Hapus'),
                  ),
                ],
              ),
            ] else ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _saving
                          ? null
                          : () => _pickProofPhoto(PhotoSource.camera),
                      icon: const Icon(Icons.camera_alt_outlined, size: 18),
                      label: const Text('Kamera'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _saving
                          ? null
                          : () => _pickProofPhoto(PhotoSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined, size: 18),
                      label: const Text('Galeri'),
                    ),
                  ),
                ],
              ),
            ],
          ],

          const SizedBox(height: 12),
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