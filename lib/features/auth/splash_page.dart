import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/motion.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: LivingGradient(
          radius: 0,
          child: SizedBox.expand(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FadeSlideIn(
                    child: Icon(Icons.home_work_rounded,
                        size: 72, color: Colors.white)),
                SizedBox(height: 16),
                FadeSlideIn(
                  order: 2,
                  child: Text('LaporWarga',
                      style: TextStyle(
                          fontFamily: AppFonts.display,
                          fontSize: 34,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
                ),
                SizedBox(height: 8),
                FadeSlideIn(
                  order: 4,
                  child: Text('Keluhan tertata. Tindak lanjut terpantau.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ),
      );
}
