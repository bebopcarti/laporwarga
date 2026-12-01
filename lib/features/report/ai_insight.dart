import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/ai_analysis.dart';

class AiInsight extends StatelessWidget {
  const AiInsight(this.ai, {super.key, required this.colors});

  final AiAnalysis ai;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    Widget block(String title, String? body) => body == null || body.isEmpty
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Text(title, style: text.titleSmall), Text(body)],
            ),
          );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome_rounded, color: AppColors.celadon),
              const SizedBox(width: 8),
              Text('Saran AI', style: text.titleMedium),
            ],
          ),
          block('Ringkasan', ai.summary),
          block(
              'Observasi foto', ai.observations.map((o) => '• $o').join('\n')),
          block('Indikasi masalah', ai.possibleIssue),
          block('Keterbatasan', ai.limitations),
          block('Langkah pemeriksaan', ai.nextStep),
          block('Info yang bisa dilengkapi',
              ai.missingInformation.map((o) => '• $o').join('\n')),
        ],
      ),
    );
  }
}
