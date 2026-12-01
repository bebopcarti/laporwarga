import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/motion.dart';
import '../../data/models/report.dart';
import 'report_detail_page.dart';

class SubmitSuccessPage extends StatefulWidget {
  const SubmitSuccessPage({super.key, required this.report});

  final Report report;

  @override
  State<SubmitSuccessPage> createState() => _SubmitSuccessPageState();
}

class _SubmitSuccessPageState extends State<SubmitSuccessPage> {
  @override
  void initState() {
    super.initState();
    HapticFeedback.lightImpact();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: reduceMotion(context) ? 1 : 0, end: 1),
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeOutBack,
                  builder: (context, v, child) =>
                      Transform.scale(scale: v, child: child),
                  child: const CircleAvatar(
                    radius: 52,
                    backgroundColor: AppColors.celadon,
                    child: Icon(Icons.check_rounded,
                        size: 60, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 20),
                Text('Laporan terkirim!', style: text.headlineSmall),
                const SizedBox(height: 8),
                SelectableText(widget.report.code ?? '',
                    style: text.titleMedium),
                const Text(
                    'Status: Baru. Pantau perkembangannya di detail laporan.',
                    textAlign: TextAlign.center),
                const SizedBox(height: 24),
                PrimaryButton(
                  label: 'Lihat detail',
                  onPressed: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute<void>(
                        builder: (_) =>
                            ReportDetailPage(reportId: widget.report.id)),
                  ),
                ),
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Kembali ke Beranda')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
