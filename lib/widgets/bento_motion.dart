import 'package:flutter/material.dart';

/// HyperFrames-inspired motion curves and durations calibrated for
/// Hairline Precision Bento UI: slow, crisp expo-out arrivals,
/// tactile spring rebounds (damping ~0.78), and fast clean exits.
abstract final class BentoCurves {
  static const Curve expoOut = Cubic(0.16, 1.0, 0.30, 1.0);
  static const Curve premiumBackOut = Cubic(0.34, 1.28, 0.64, 1.0);
  static const Curve cleanExit = Cubic(0.55, 0.055, 0.675, 0.19);
}

/// Word-by-word kinetic typography reveal inspired by HyperFrames title craft:
/// each word transitions from muted zinc to high-contrast ink with a subtle
/// upward settle and holds dead still once landed.
class KineticTextReveal extends StatefulWidget {
  final String text;
  final TextStyle style;
  final Color mutedColor;
  final TextAlign textAlign;
  final Duration wordDuration;
  final Duration stagger;
  final int? maxLines;
  final TextOverflow? overflow;

  const KineticTextReveal({
    super.key,
    required this.text,
    required this.style,
    this.mutedColor = const Color(0xFFA1A1AA),
    this.textAlign = TextAlign.start,
    this.wordDuration = const Duration(milliseconds: 280),
    this.stagger = const Duration(milliseconds: 55),
    this.maxLines,
    this.overflow,
  });

  @override
  State<KineticTextReveal> createState() => _KineticTextRevealState();
}

class _KineticTextRevealState extends State<KineticTextReveal>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: _computeTotalDuration(),
    )..forward();
  }

  Duration _computeTotalDuration() {
    final words = _splitWords(widget.text);
    final totalMs = widget.wordDuration.inMilliseconds +
        (words.length > 1 ? (words.length - 1) * widget.stagger.inMilliseconds : 0);
    return Duration(milliseconds: totalMs.clamp(180, 900));
  }

  List<String> _splitWords(String input) {
    final parts = input.trim().split(RegExp(r'\s+'));
    return parts.where((p) => p.isNotEmpty).toList();
  }

  @override
  void didUpdateWidget(covariant KineticTextReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _controller.duration = _computeTotalDuration();
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = _splitWords(widget.text);
    if (words.isEmpty) {
      return Text(
        widget.text,
        style: widget.style,
        textAlign: widget.textAlign,
        maxLines: widget.maxLines,
        overflow: widget.overflow,
      );
    }

    final totalMs = _controller.duration!.inMilliseconds;
    final targetColor = widget.style.color ?? const Color(0xFF09090B);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        if (_controller.isCompleted || _controller.value >= 1.0) {
          return Text(
            widget.text,
            style: widget.style,
            textAlign: widget.textAlign,
            maxLines: widget.maxLines,
            overflow: widget.overflow,
          );
        }

        return Wrap(
          alignment: widget.textAlign == TextAlign.center
              ? WrapAlignment.center
              : WrapAlignment.start,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 5,
          runSpacing: 2,
          children: List.generate(words.length, (i) {
            final startMs = i * widget.stagger.inMilliseconds;
            final endMs = (startMs + widget.wordDuration.inMilliseconds).clamp(1, totalMs);
            final start = (startMs / totalMs).clamp(0.0, 0.9);
            final end = (endMs / totalMs).clamp(start + 0.05, 1.0);
            final t = BentoCurves.expoOut.transform(
              ((_controller.value - start) / (end - start)).clamp(0.0, 1.0),
            );
            final color = Color.lerp(widget.mutedColor, targetColor, t) ?? targetColor;
            final dy = (1.0 - t) * 5.0;

            return Opacity(
              opacity: 0.25 + (0.75 * t),
              child: Transform.translate(
                offset: Offset(0, dy),
                child: Text(
                  words[i],
                  maxLines: 1,
                  overflow: widget.overflow,
                  style: widget.style.copyWith(color: color),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

/// Tactile button/card wrapper with HyperFrames spring rebound micro-physics
/// (`0.965 -> 1.0` with `BentoCurves.premiumBackOut`) and zero drop shadows.
class BentoPressScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final double hoverScale;

  const BentoPressScale({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.965,
    this.hoverScale = 1.01,
  });

  @override
  State<BentoPressScale> createState() => _BentoPressScaleState();
}

class _BentoPressScaleState extends State<BentoPressScale> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final scale = !enabled
        ? 1.0
        : (_pressed
            ? widget.pressedScale
            : (_hovered ? widget.hoverScale : 1.0));

    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) {
        if (enabled) setState(() => _hovered = true);
      },
      onExit: (_) {
        if (_hovered) setState(() => _hovered = false);
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: enabled
            ? (_) {
                setState(() => _pressed = false);
                widget.onTap?.call();
              }
            : null,
        onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
        child: AnimatedScale(
          scale: scale,
          duration: Duration(milliseconds: _pressed ? 90 : 210),
          curve: _pressed ? Curves.easeOut : BentoCurves.premiumBackOut,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Launch stage choreography inspired by HyperFrames:
/// Beat 1 draws an emerald precision route trace across a hairline grid,
/// Beat 2 snaps into the squircle emblem with a spring rebound.
class BentoLaunchStage extends StatefulWidget {
  final Widget logo;
  final double size;

  const BentoLaunchStage({
    super.key,
    required this.logo,
    this.size = 88,
  });

  @override
  State<BentoLaunchStage> createState() => _BentoLaunchStageState();
}

class _BentoLaunchStageState extends State<BentoLaunchStage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final traceT = BentoCurves.expoOut.transform(
          (_controller.value / 0.55).clamp(0.0, 1.0),
        );
        final logoT = BentoCurves.premiumBackOut.transform(
          ((_controller.value - 0.25) / 0.75).clamp(0.0, 1.0),
        );
        final logoOpacity = (_controller.value / 0.35).clamp(0.0, 1.0);

        return SizedBox(
          height: widget.size + 28,
          width: double.infinity,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(240, widget.size + 24),
                painter: _LaunchRouteTracePainter(progress: traceT),
              ),
              Opacity(
                opacity: logoOpacity,
                child: Transform.scale(
                  scale: 0.78 + (0.22 * logoT),
                  child: SizedBox(
                    width: widget.size,
                    height: widget.size,
                    child: widget.logo,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LaunchRouteTracePainter extends CustomPainter {
  final double progress;
  const _LaunchRouteTracePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFFE4E4E7).withValues(alpha: 0.85)
      ..strokeWidth = 1.0;

    final cy = size.height / 2;
    // Subtle precision crosshairs
    canvas.drawLine(Offset(0, cy), Offset(size.width, cy), gridPaint);
    canvas.drawLine(
      Offset(size.width * 0.2, cy - 18),
      Offset(size.width * 0.2, cy + 18),
      gridPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.8, cy - 18),
      Offset(size.width * 0.8, cy + 18),
      gridPaint,
    );

    // Animated emerald route trace converging into logo center
    final tracePaint = Paint()
      ..color = const Color(0xFF059669)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final leftSpan = (size.width * 0.34) * progress;
    canvas.drawLine(
      Offset(size.width * 0.10, cy),
      Offset(size.width * 0.10 + leftSpan, cy),
      tracePaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.90, cy),
      Offset(size.width * 0.90 - leftSpan, cy),
      tracePaint,
    );

    if (progress > 0.1) {
      final dotPaint = Paint()..color = const Color(0xFF059669);
      canvas.drawCircle(Offset(size.width * 0.10, cy), 3.0, dotPaint);
      canvas.drawCircle(Offset(size.width * 0.90, cy), 3.0, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _LaunchRouteTracePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
