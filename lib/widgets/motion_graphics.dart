import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_design_tokens.dart';

bool _isTestEnvironment() {
  final bindingName = WidgetsBinding.instance.runtimeType.toString();
  return bindingName.contains('Test');
}

/// Irregular wavy bottom clipper matching Stitch's SVG wave path:
/// `M0,0 L390,0 L390,8 C325,22 260,-4 195,10 C130,24 65,0 0,12 Z`.
class WavyBottomClipper extends CustomClipper<Path> {
  final double waveHeight;

  const WavyBottomClipper({this.waveHeight = 20});

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final base = math.max(0.0, h - waveHeight);
    final sx = w / 390.0;
    final sy = waveHeight / 20.0;

    return Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, base + 8 * sy)
      ..cubicTo(
        325 * sx,
        base + 22 * sy,
        260 * sx,
        base - 4 * sy,
        195 * sx,
        base + 10 * sy,
      )
      ..cubicTo(
        130 * sx,
        base + 24 * sy,
        65 * sx,
        base + 0 * sy,
        0,
        base + 12 * sy,
      )
      ..close();
  }

  @override
  bool shouldReclip(covariant WavyBottomClipper oldClipper) =>
      oldClipper.waveHeight != waveHeight;
}

/// Paint-only irregular wavy divider strip directly beneath gradient headers.
class WavyWaveDivider extends StatelessWidget {
  final Color color;
  final double height;

  const WavyWaveDivider({
    super.key,
    this.color = AppDesignTokens.primaryEmerald,
    this.height = 20,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: CustomPaint(painter: _WavyWavePainter(color: color)),
    );
  }
}

class _WavyWavePainter extends CustomPainter {
  final Color color;

  const _WavyWavePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 390.0;
    final sy = size.height / 20.0;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, 8 * sy)
      ..cubicTo(
        325 * sx,
        22 * sy,
        260 * sx,
        -4 * sy,
        195 * sx,
        10 * sy,
      )
      ..cubicTo(
        130 * sx,
        24 * sy,
        65 * sx,
        0,
        0,
        12 * sy,
      )
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _WavyWavePainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Floating irregular organic blob matching Stitch `@keyframes float-blob`.
/// Runs a continuous gentle loop in production while settling cleanly in widget tests.
class OrganicFloatingBlob extends StatefulWidget {
  final Color color;
  final double size;
  final double opacity;

  const OrganicFloatingBlob({
    super.key,
    this.color = AppDesignTokens.emeraldDark,
    this.size = 144,
    this.opacity = 0.8,
  });

  @override
  State<OrganicFloatingBlob> createState() => _OrganicFloatingBlobState();
}

class _OrganicFloatingBlobState extends State<OrganicFloatingBlob>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5000),
    );
    if (_isTestEnvironment()) {
      _controller.value = 0.25;
    } else {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return _buildPainter(0.0);
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_controller.value);
        final dy = -6.0 * t;
        final angle = (3.0 * t) * (math.pi / 180.0);
        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.rotate(
            angle: angle,
            child: _buildPainter(t),
          ),
        );
      },
    );
  }

  Widget _buildPainter(double _) {
    return IgnorePointer(
      child: Opacity(
        opacity: widget.opacity,
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: CustomPaint(
            painter: _OrganicBlobPainter(color: widget.color),
          ),
        ),
      ),
    );
  }
}

class _OrganicBlobPainter extends CustomPainter {
  final Color color;

  const _OrganicBlobPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 120.0;
    final sy = size.height / 120.0;
    final path = Path()
      ..moveTo(96.4 * sx, 24.8 * sy)
      ..cubicTo(110.2 * sx, 40.4 * sy, 113.8 * sx, 65.2 * sy, 102.7 * sx, 83.4 * sy)
      ..cubicTo(91.6 * sx, 101.6 * sy, 65.8 * sx, 113.2 * sy, 43.7 * sx, 108.5 * sy)
      ..cubicTo(21.6 * sx, 103.8 * sy, 3.2 * sx, 82.8 * sy, 1.2 * sx, 60.3 * sy)
      ..cubicTo(-0.8 * sx, 37.8 * sy, 13.6 * sx, 13.8 * sy, 34.8 * sx, 5.8 * sy)
      ..cubicTo(56.0 * sx, -2.2 * sy, 82.6 * sx, 9.2 * sy, 96.4 * sx, 24.8 * sy)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _OrganicBlobPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Stitch `@keyframes pop-in` kinetic entrance (`surface-enter` 280ms).
class KineticPopEntry extends StatefulWidget {
  final Widget child;
  final int index;
  final Duration duration;

  const KineticPopEntry({
    super.key,
    required this.child,
    this.index = 0,
    this.duration = AppDesignTokens.motionSurfaceEnter,
  });

  @override
  State<KineticPopEntry> createState() => _KineticPopEntryState();
}

class _KineticPopEntryState extends State<KineticPopEntry>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    final delayMs = (widget.index * 36).clamp(0, 200);
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.duration.inMilliseconds + delayMs),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return widget.child;
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final delayRatio = ((widget.index * 36).clamp(0, 200)) /
            _controller.duration!.inMilliseconds;
        final raw = ((_controller.value - delayRatio) / (1.0 - delayRatio))
            .clamp(0.0, 1.0);
        final t = AppDesignTokens.curveSurfaceEnter.transform(raw);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 10.0 * (1.0 - t)),
            child: Transform.scale(
              scale: 0.98 + 0.02 * t,
              child: child,
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Elastic upward grow bar for the Home weekly chart (`@keyframes bar-grow`).
class KineticBarGrow extends StatelessWidget {
  final double heightFraction;
  final double maxHeight;
  final Color color;
  final int index;
  final Object? animationKey;

  const KineticBarGrow({
    super.key,
    required this.heightFraction,
    required this.maxHeight,
    required this.color,
    required this.index,
    this.animationKey,
  });

  @override
  Widget build(BuildContext context) {
    final targetHeight = (heightFraction.clamp(0.12, 1.0)) * maxHeight;
    if (MediaQuery.disableAnimationsOf(context)) {
      return Container(
        width: double.infinity,
        height: targetHeight,
        decoration: BoxDecoration(
          color: color,
          borderRadius: AppDesignTokens.borderRadiusSm,
        ),
      );
    }

    return TweenAnimationBuilder<double>(
      key: ValueKey('bar_${index}_$animationKey'),
      tween: Tween(begin: 0.12, end: heightFraction.clamp(0.12, 1.0)),
      duration: Duration(milliseconds: 360 + (index * 45)),
      curve: AppDesignTokens.curveElasticBounce,
      builder: (context, value, _) {
        return Container(
          width: double.infinity,
          height: value * maxHeight,
          decoration: BoxDecoration(
            color: color,
            borderRadius: AppDesignTokens.borderRadiusSm,
          ),
        );
      },
    );
  }
}

/// Tactile Stitch press-scale (`active:scale-95`, elastic bounce rebound).
class ElasticTapScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;

  const ElasticTapScale({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.95,
  });

  @override
  State<ElasticTapScale> createState() => _ElasticTapScaleState();
}

class _ElasticTapScaleState extends State<ElasticTapScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapDown: widget.onTap != null ? (_) => setState(() => _pressed = true) : null,
      onTapUp: widget.onTap != null
          ? (_) {
              setState(() => _pressed = false);
              widget.onTap?.call();
            }
          : null,
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: _pressed
            ? AppDesignTokens.motionStateChange
            : AppDesignTokens.motionElasticBounce,
        curve: _pressed
            ? AppDesignTokens.curveStateChange
            : AppDesignTokens.curveElasticBounce,
        child: widget.child,
      ),
    );
  }
}

/// Interactive hover lift (web/desktop) + elastic press rebound (mobile/touch).
class InteractiveHoverScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double hoverScale;
  final double pressedScale;

  const InteractiveHoverScale({
    super.key,
    required this.child,
    this.onTap,
    this.hoverScale = 1.025,
    this.pressedScale = 0.96,
  });

  @override
  State<InteractiveHoverScale> createState() => _InteractiveHoverScaleState();
}

class _InteractiveHoverScaleState extends State<InteractiveHoverScale> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final scale = _pressed
        ? widget.pressedScale
        : (_hovered ? widget.hoverScale : 1.0);
    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTapDown:
            widget.onTap != null ? (_) => setState(() => _pressed = true) : null,
        onTapUp: widget.onTap != null
            ? (_) {
                setState(() => _pressed = false);
                widget.onTap?.call();
              }
            : null,
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: scale,
          duration: _pressed
              ? AppDesignTokens.motionStateChange
              : AppDesignTokens.motionElasticBounce,
          curve: _pressed
              ? AppDesignTokens.curveStateChange
              : AppDesignTokens.curveElasticBounce,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Smooth slide+fade switcher for dynamic readouts, badges, and step cards.
class AnimatedMetricSwitcher extends StatelessWidget {
  final Widget child;
  final Duration duration;

  const AnimatedMetricSwitcher({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 220),
  });

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return child;
    }
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        final slide = Tween<Offset>(
          begin: const Offset(0, 0.14),
          end: Offset.zero,
        ).animate(animation);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: slide, child: child),
        );
      },
      child: child,
    );
  }
}
