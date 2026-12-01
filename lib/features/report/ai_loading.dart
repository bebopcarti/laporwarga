import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_gradients.dart';
import '../../core/widgets/motion.dart';

/// Progress dengan teks tahap yang bergantian.
class AiLoading extends StatefulWidget {
  const AiLoading({super.key, required this.hasPhoto});

  final bool hasPhoto;

  @override
  State<AiLoading> createState() => _AiLoadingState();
}

class _AiLoadingState extends State<AiLoading> {
  late final List<String> _stages = [
    if (widget.hasPhoto) 'Membaca foto…' else 'Membaca keluhan…',
    'Mengenali kategori…',
    'Menyusun ringkasan…',
  ];
  late final Timer _timer;
  int _stage = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 700), (_) {
      if (_stage < _stages.length - 1) setState(() => _stage++);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LivingGradient(
        colors: AppGradients.sageMist,
        orbs: false,
        child: Semantics(
          liveRegion: true,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Text(_stages[_stage],
                      key: ValueKey(_stage),
                      style: Theme.of(context).textTheme.titleSmall),
                ),
                const SizedBox(height: 10),
                const LinearProgressIndicator(),
              ],
            ),
          ),
        ),
      );
}
