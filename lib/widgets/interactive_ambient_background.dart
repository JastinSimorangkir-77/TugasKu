import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Latar belakang interaktif & dinamis yang merespons sentuhan jari,
/// gerakan scroll, serta animasi aurora halus berkinerja tinggi (60fps).
class InteractiveAmbientBackground extends StatefulWidget {
  final Widget child;
  final bool isDark;
  final ScrollController? scrollController;

  const InteractiveAmbientBackground({
    super.key,
    required this.child,
    required this.isDark,
    this.scrollController,
  });

  @override
  State<InteractiveAmbientBackground> createState() =>
      _InteractiveAmbientBackgroundState();
}

class _InteractiveAmbientBackgroundState
    extends State<InteractiveAmbientBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientController;
  final ValueNotifier<Offset?> _touchPosition = ValueNotifier<Offset?>(null);
  final ValueNotifier<double> _scrollOffset = ValueNotifier<double>(0.0);

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat(reverse: true);

    widget.scrollController?.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(covariant InteractiveAmbientBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController?.removeListener(_onScroll);
      widget.scrollController?.addListener(_onScroll);
    }
  }

  void _onScroll() {
    final controller = widget.scrollController;
    if (controller != null && controller.hasClients) {
      _scrollOffset.value = controller.offset;
    }
  }

  @override
  void dispose() {
    widget.scrollController?.removeListener(_onScroll);
    _ambientController.dispose();
    _touchPosition.dispose();
    _scrollOffset.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (event) => _touchPosition.value = event.localPosition,
      onPointerMove: (event) => _touchPosition.value = event.localPosition,
      onPointerUp: (_) => _touchPosition.value = null,
      onPointerCancel: (_) => _touchPosition.value = null,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Base Gradient Layer
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: widget.isDark
                      ? const [
                          Color(0xFF070C18),
                          Color(0xFF0F172A),
                          Color(0xFF0B1628),
                        ]
                      : const [
                          Color(0xFFF3F7FC),
                          Color(0xFFF8FAFC),
                          Color(0xFFEEF4FF),
                        ],
                ),
              ),
            ),
          ),

          // Interactive & Animated Aurora + Dot Grid Layer
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: Listenable.merge([
                    _ambientController,
                    _touchPosition,
                    _scrollOffset,
                  ]),
                  builder: (context, _) {
                    return CustomPaint(
                      painter: _AmbientMeshPainter(
                        progress: _ambientController.value,
                        touchOffset: _touchPosition.value,
                        scrollOffset: _scrollOffset.value,
                        isDark: widget.isDark,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),

          // Foreground Content
          widget.child,
        ],
      ),
    );
  }
}

class _AmbientMeshPainter extends CustomPainter {
  final double progress;
  final Offset? touchOffset;
  final double scrollOffset;
  final bool isDark;

  _AmbientMeshPainter({
    required this.progress,
    required this.touchOffset,
    required this.scrollOffset,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final wave = math.sin(progress * math.pi * 2);
    final cosWave = math.cos(progress * math.pi * 2);
    final parallax = (scrollOffset * 0.12).clamp(-140.0, 140.0);

    // 1. Emerald Aurora Orb (Top-Right)
    final orb1Center = Offset(
      size.width * (0.85 + 0.06 * wave),
      size.height * (0.12 + 0.04 * cosWave) - parallax * 0.6,
    );
    _drawGlowOrb(
      canvas,
      center: orb1Center,
      radius: size.width * 0.62,
      color: AppColors.primaryEmerald.withValues(alpha: isDark ? 0.16 : 0.13),
    );

    // 2. Indigo Aurora Orb (Mid-Left)
    final orb2Center = Offset(
      size.width * (0.12 + 0.05 * cosWave),
      size.height * (0.46 + 0.05 * wave) - parallax * 0.35,
    );
    _drawGlowOrb(
      canvas,
      center: orb2Center,
      radius: size.width * 0.58,
      color: const Color(0xFF6366F1).withValues(alpha: isDark ? 0.14 : 0.10),
    );

    // 3. Cyan/Teal Accent Orb (Bottom-Right)
    final orb3Center = Offset(
      size.width * (0.78 - 0.06 * wave),
      size.height * (0.86 - 0.04 * cosWave) - parallax * 0.2,
    );
    _drawGlowOrb(
      canvas,
      center: orb3Center,
      radius: size.width * 0.52,
      color: const Color(0xFF0EA5E9).withValues(alpha: isDark ? 0.11 : 0.08),
    );

    // 4. Interactive Touch Spotlight (follows user's finger)
    if (touchOffset != null) {
      _drawGlowOrb(
        canvas,
        center: touchOffset!,
        radius: size.width * 0.42,
        color: AppColors.primaryEmerald.withValues(alpha: isDark ? 0.18 : 0.14),
      );
    }

    // 5. Subtle Architectural Dot Matrix (gives flagship linear/modern depth)
    final dotPaint = Paint()
      ..color = (isDark ? Colors.white : const Color(0xFF0F172A))
          .withValues(alpha: isDark ? 0.035 : 0.03)
      ..style = PaintingStyle.fill;

    const spacing = 28.0;
    final yShift = -(scrollOffset * 0.08) % spacing;

    for (double x = 14; x < size.width; x += spacing) {
      for (double y = yShift; y < size.height; y += spacing) {
        if (y >= 0) {
          canvas.drawCircle(Offset(x, y), 1.0, dotPaint);
        }
      }
    }
  }

  void _drawGlowOrb(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required Color color,
  }) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color,
          color.withValues(alpha: color.a * 0.35),
          color.withValues(alpha: 0),
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(rect);

    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _AmbientMeshPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.touchOffset != touchOffset ||
        oldDelegate.scrollOffset != scrollOffset ||
        oldDelegate.isDark != isDark;
  }
}
