import 'package:flutter/material.dart';

import '../../data/models/enums.dart';
import '../../data/models/report.dart';
import '../../data/models/report_attachment.dart';
import '../theme/app_colors.dart';
import '../theme/app_gradients.dart';
import '../utils/formatters.dart';
import 'motion.dart';
import 'visuals.dart';

class AppCard extends StatelessWidget {
  const AppCard(
      {super.key,
      required this.child,
      this.onTap,
      this.padding = 16,
      this.color});

  final Widget child;
  final VoidCallback? onTap;
  final double padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(20);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(
              color: Color(0x0F233B30), blurRadius: 18, offset: Offset(0, 6)),
        ],
      ),
      child: Material(
        color: color ?? AppColors.porcelain,
        shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: const BorderSide(color: AppColors.border)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: EdgeInsets.all(padding), child: child),
        ),
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool busy;

  @override
  Widget build(BuildContext context) => Pressable(
        child: SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: busy ? null : onPressed,
            child: busy
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.5))
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, size: 20),
                        const SizedBox(width: 8)
                      ],
                      Flexible(child: Text(label, textAlign: TextAlign.center)),
                    ],
                  ),
          ),
        ),
      );
}

class Pill extends StatelessWidget {
  const Pill(
      {super.key,
      required this.label,
      required this.fill,
      required this.ink,
      this.icon});

  final String label;
  final Color fill;
  final Color ink;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
            color: fill, borderRadius: BorderRadius.circular(999)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: ink),
              const SizedBox(width: 4)
            ],
            Flexible(
              child: Text(label,
                  style: TextStyle(
                      color: ink, fontSize: 12, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      );
}

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});

  final ReportStatus status;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: Pill(
          key: ValueKey(status),
          label: status.label,
          icon: status.icon,
          fill: status.tone.fill,
          ink: status.tone.ink,
        ),
      );
}

class CategoryIcon extends StatelessWidget {
  const CategoryIcon(this.category, {super.key, this.size = 46});

  final ReportCategory? category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = category ?? ReportCategory.other;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
          color: c.tone.fill, borderRadius: BorderRadius.circular(size / 3)),
      child: Icon(c.icon,
          color: c.tone.ink, size: size * 0.52, semanticLabel: c.label),
    );
  }
}

class ReportCard extends StatelessWidget {
  const ReportCard(this.report,
      {super.key, required this.onTap, this.showPriority = false});

  final Report report;
  final VoidCallback onTap;
  final bool showPriority;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Pressable(
        child: AppCard(
          onTap: onTap,
          padding: 14,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CategoryIcon(report.category),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(report.displayTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleMedium),
                    Text(
                      '${report.location ?? 'Lokasi belum diisi'} · ${formatRelative(report.createdAt)}',
                      style: text.bodySmall,
                    ),
                    Text(
                      [
                        report.category?.label ?? 'Tanpa kategori',
                        if (report.code != null) report.code!
                      ].join(' · '),
                      style: text.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        StatusBadge(report.status),
                        if (showPriority &&
                            report.priority == ReportPriority.urgent)
                          const Pill(
                            label: 'Mendesak',
                            icon: Icons.priority_high_rounded,
                            fill: Color(0xFFF7EAE7),
                            ink: Color(0xFF914C43),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StatTile extends StatelessWidget {
  const StatTile(
      {super.key,
      required this.label,
      required this.value,
      required this.status,
      this.onTap});

  final String label;
  final int value;
  final ReportStatus status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AppCard(
        onTap: onTap,
        padding: 12,
        color: status.tone.fill,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(status.icon, color: status.tone.ink, size: 20),
            const SizedBox(height: 6),
            CountUp(value,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(color: status.tone.ink)),
            Text(label,
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(color: status.tone.ink, fontSize: 12.5)),
          ],
        ),
      );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 10),
        child: Row(
          children: [
            Expanded(
                child:
                    Text(title, style: Theme.of(context).textTheme.titleLarge)),
            if (action != null)
              TextButton(onPressed: onAction, child: Text(action!)),
          ],
        ),
      );
}

class MessageView extends StatelessWidget {
  const MessageView({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.inbox_rounded,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: AppGradients.sageMist),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 44, color: AppColors.celadon),
          const SizedBox(height: 10),
          Text(title, style: text.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(message, style: text.bodySmall, textAlign: TextAlign.center),
          if (actionLabel != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}

class NoticeBox extends StatelessWidget {
  const NoticeBox(this.message, {super.key, this.warning = false});

  final String message;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final ink = warning ? const Color(0xFF914C43) : AppColors.hinoki;
    return Semantics(
      liveRegion: warning,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: warning ? const Color(0xFFF7EAE7) : AppColors.sage,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
                warning
                    ? Icons.error_outline_rounded
                    : Icons.info_outline_rounded,
                size: 20,
                color: ink),
            const SizedBox(width: 8),
            Expanded(child: Text(message, style: TextStyle(color: ink))),
          ],
        ),
      ),
    );
  }
}

class PhotoTile extends StatelessWidget {
  const PhotoTile(this.photo, {super.key, this.onRemove});

  final ReportAttachment photo;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final bytes = photo.bytes;
    return SizedBox.square(
      dimension: 104,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: bytes != null
                  // cacheWidth menjaga memori tetap kecil.
                  ? Image.memory(bytes, fit: BoxFit.cover, cacheWidth: 320)
                  : DecoratedBox(
                      decoration: const BoxDecoration(
                          gradient:
                              LinearGradient(colors: AppGradients.hinokiGlow)),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.image_rounded, color: AppColors.ink),
                          Padding(
                            padding: const EdgeInsets.all(4),
                            child: Text(photo.name,
                                maxLines: 2,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 11)),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
          if (onRemove != null)
            Positioned(
              top: 0,
              right: 0,
              child: IconButton.filledTonal(
                tooltip: 'Hapus foto',
                onPressed: onRemove,
                icon: const Icon(Icons.close_rounded, size: 16),
              ),
            ),
        ],
      ),
    );
  }
}

/// Dropdown filter dengan pilihan "Semua".
class FilterMenu<T> extends StatelessWidget {
  const FilterMenu({
    super.key,
    required this.label,
    required this.value,
    required this.values,
    required this.labelOf,
    required this.onChanged,
  });

  final String label;
  final T? value;
  final List<T> values;
  final String Function(T) labelOf;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) => InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T?>(
            value: value,
            isExpanded: true,
            items: [
              DropdownMenuItem<T?>(value: null, child: const Text('Semua')),
              for (final v in values)
                DropdownMenuItem<T?>(
                    value: v,
                    child: Text(labelOf(v), overflow: TextOverflow.ellipsis)),
            ],
            onChanged: onChanged,
          ),
        ),
      );
}

class AffectedButton extends StatelessWidget {
  const AffectedButton({
    super.key,
    required this.supported,
    required this.count,
    required this.onTap,
    this.compact = false,
  });

  final bool supported;
  final int count;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final activeBg = AppColors.hinoki;
    final idleBg = AppColors.hinoki.withValues(alpha: 0.08);
    final fg = supported ? Colors.white : AppColors.hinoki;

    return Material(
      color: supported ? activeBg : idleBg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 10 : 14,
            vertical: compact ? 7 : 11,
          ),
          child: Row(
            mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                supported
                    ? Icons.front_hand_rounded
                    : Icons.front_hand_outlined,
                size: compact ? 15 : 18,
                color: fg,
              ),
              const SizedBox(width: 6),
              Text(
                supported
                    ? 'Terdampak ($count warga)'
                    : 'Saya Juga Terdampak ($count)',
                style: TextStyle(
                  fontSize: compact ? 12 : 13.5,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}