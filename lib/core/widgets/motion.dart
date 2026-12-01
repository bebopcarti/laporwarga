import 'package:flutter/material.dart';

import '../../state/app_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_gradients.dart';

bool reduceMotion(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// Gradasi bergerak yang ringan: tanpa blur dan tanpa shader khusus.
/// Hanya lapisan latar yang dilukis ulang; [child] tidak ikut rebuild.
class LivingGradient extends StatefulWidget {
  const LivingGradient({
    super.key,
    required this.child,
    this.colors = AppGradients.dawn,
    this.radius = 22,
    this.orbs = true,
  });

  final Widget child;
  final List<Color> colors;
  final double radius;
  final bool orbs;

  @override
  State<LivingGradient> createState() => _LivingGradientState();
}

class _LivingGradientState extends State<LivingGradient>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(seconds: 9));
  ValueNotifier<bool>? _motion;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = AppScope.of(context).motion;
    if (motion != _motion) {
      _motion?.removeListener(_sync);
      _motion = motion..addListener(_sync);
    }
    _sync();
  }

  void _sync() {
    final enabled = (_motion?.value ?? true) && !reduceMotion(context);
    if (enabled && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!enabled) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _motion?.removeListener(_sync);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),
      child: Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => CustomPaint(
                  painter: _GradientPainter(
                    Curves.easeInOut.transform(_controller.value),
                    widget.colors,
                    widget.orbs,
                  ),
                ),
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _GradientPainter extends CustomPainter {
  _GradientPainter(this.t, this.colors, this.orbs);

  final double t;
  final List<Color> colors;
  final bool orbs;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final gradient = LinearGradient(
      begin: Alignment(-1 + t * 0.8, -1),
      end: Alignment(1, 1 - t * 1.2),
      colors: colors,
    );
    canvas.drawRect(rect, Paint()..shader = gradient.createShader(rect));
    if (!orbs) return;
    // Lingkaran transparan di sisi kanan, jauh dari teks.
    void orb(Offset center, double r, Color color) =>
        canvas.drawCircle(center, r, Paint()..color = color);
    orb(Offset(size.width * (0.92 - t * 0.08), size.height * (0.12 + t * 0.14)),
        54, AppColors.warning.withValues(alpha: 0.24));
    orb(Offset(size.width * (0.80 + t * 0.10), size.height * (0.95 - t * 0.12)),
        38, AppColors.danger.withValues(alpha: 0.22));
    orb(Offset(size.width * (0.99 - t * 0.04), size.height * (0.62 - t * 0.10)),
        22, AppColors.ink.withValues(alpha: 0.30));
  }

  @override
  bool shouldRepaint(_GradientPainter old) =>
      old.t != t || old.colors != colors || old.orbs != orbs;
}

/// Fade + geser 10 px saat muncul (blueprint 6.6).
class FadeSlideIn extends StatelessWidget {
  const FadeSlideIn({super.key, required this.child, this.order = 0});

  final Widget child;
  final int order;

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return child;
    final delay = order.clamp(0, 6) * 40;
    final total = 220 + delay;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delay / total, 1, curve: Curves.easeOutCubic),
      builder: (context, v, child) => Opacity(
        opacity: v,
        child:
            Transform.translate(offset: Offset(0, 10 * (1 - v)), child: child),
      ),
      child: child,
    );
  }
}

/// Mengecil sedikit saat ditekan.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child});

  final Widget child;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) => setState(() => _down = v);

  @override
  Widget build(BuildContext context) => Listener(
        onPointerDown: (_) => _set(true),
        onPointerUp: (_) => _set(false),
        onPointerCancel: (_) => _set(false),
        child: AnimatedScale(
          scale: _down && !reduceMotion(context) ? 0.98 : 1,
          duration: const Duration(milliseconds: 120),
          child: widget.child,
        ),
      );
}

/// Angka ringkasan yang menghitung naik satu kali.
class CountUp extends StatelessWidget {
  const CountUp(this.value, {super.key, this.style});

  final int value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.toDouble()),
        duration: Duration(milliseconds: reduceMotion(context) ? 0 : 500),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => Text('${v.round()}', style: style),
      );
}
