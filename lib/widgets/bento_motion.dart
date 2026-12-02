import 'package:flutter/material.dart';

/// Smooth motion curves calibrated for clean consumer mobile UI:
/// long-tailed expo-out arrivals, subtle tactile spring rebounds, and clean exits.
abstract final class BentoCurves {
  static const Curve expoOut = Cubic(0.16, 1.0, 0.30, 1.0);
  static const Curve premiumBackOut = Cubic(0.34, 1.24, 0.64, 1.0);
  static const Curve cleanExit = Cubic(0.55, 0.055, 0.675, 0.19);
}

/// Word-by-word kinetic typography reveal that transitions smoothly from
/// muted gray to crisp ink and settles into a clean static [Text] widget.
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
    this.mutedColor = const Color(0xFF9CA3AF),
    this.textAlign = TextAlign.start,
    this.wordDuration = const Duration(milliseconds: 260),
    this.stagger = const Duration(milliseconds: 50),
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
    return Duration(milliseconds: totalMs.clamp(180, 800));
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
    final targetColor = widget.style.color ?? const Color(0xFF111827);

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
            final dy = (1.0 - t) * 4.0;

            return Opacity(
              opacity: 0.3 + (0.7 * t),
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

/// Tactile button/card scale micro-interaction (`0.97 -> 1.0` rebound).
class BentoPressScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final double hoverScale;

  const BentoPressScale({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.97,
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
          duration: Duration(milliseconds: _pressed ? 85 : 200),
          curve: _pressed ? Curves.easeOut : BentoCurves.premiumBackOut,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Clean brand launch stage: softly expands an emerald tonal halo ring while
/// springing the app emblem into focus, then settles completely clean.
class BentoLaunchStage extends StatefulWidget {
  final Widget logo;
  final double size;

  const BentoLaunchStage({
    super.key,
    required this.logo,
    this.size = 84,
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
      duration: const Duration(milliseconds: 560),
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
        final logoT = BentoCurves.premiumBackOut.transform(
          _controller.value.clamp(0.0, 1.0),
        );
        final haloOpacity = (1.0 - _controller.value).clamp(0.0, 1.0) * 0.25;
        final haloScale = 0.9 + (_controller.value * 0.45);

        return SizedBox(
          height: widget.size + 16,
          child: Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (haloOpacity > 0.01)
                  Transform.scale(
                    scale: haloScale,
                    child: Container(
                      width: widget.size,
                      height: widget.size,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: const Color(0xFF059669).withValues(alpha: haloOpacity),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                Opacity(
                  opacity: (_controller.value / 0.45).clamp(0.0, 1.0),
                  child: Transform.scale(
                    scale: 0.84 + (0.16 * logoT),
                    child: SizedBox(
                      width: widget.size,
                      height: widget.size,
                      child: widget.logo,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
