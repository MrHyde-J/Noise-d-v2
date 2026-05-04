import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/crt_theme.dart';

// ─── Scanline Painter ────────────────────────────────────────────────────────
class ScanlinePainter extends CustomPainter {
  final double flickerOffset;

  ScanlinePainter({this.flickerOffset = 0.0});

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = Colors.black.withOpacity(0.18)
      ..strokeWidth = 1.5;

    for (double y = 0; y < size.height; y += 4) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }

    // Vignette
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final vignette = RadialGradient(
      center: Alignment.center,
      radius: 1.0,
      colors: [
        Colors.transparent,
        Colors.black.withOpacity(0.45),
      ],
      stops: const [0.6, 1.0],
    );
    canvas.drawRect(rect, Paint()..shader = vignette.createShader(rect));

    // Phosphor glow
    final glow = RadialGradient(
      center: Alignment.center,
      radius: 0.8,
      colors: [
        CRTColors.green.withOpacity(0.03),
        Colors.transparent,
      ],
    );
    canvas.drawRect(rect, Paint()..shader = glow.createShader(rect));
  }

  @override
  bool shouldRepaint(ScanlinePainter old) => old.flickerOffset != flickerOffset;
}

// ─── CRT Overlay ─────────────────────────────────────────────────────────────
class CRTOverlay extends StatefulWidget {
  final Widget child;
  const CRTOverlay({super.key, required this.child});

  @override
  State<CRTOverlay> createState() => _CRTOverlayState();
}

class _CRTOverlayState extends State<CRTOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  double _flicker = 0;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 150))
      ..addListener(() {
        if (mounted) {
          setState(() => _flicker = Random().nextDouble() * 0.02);
        }
      })
      ..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        IgnorePointer(
          child: CustomPaint(
            painter: ScanlinePainter(flickerOffset: _flicker),
            size: Size.infinite,
          ),
        ),
      ],
    );
  }
}

// ─── Pixel Border Painter ─────────────────────────────────────────────────────
class PixelBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  PixelBorderPainter({this.color = CRTColors.green, this.strokeWidth = 2.0});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(PixelBorderPainter old) => false;
}

// ─── Blinking Cursor ─────────────────────────────────────────────────────────
class BlinkingCursor extends StatefulWidget {
  final Color color;
  const BlinkingCursor({super.key, this.color = CRTColors.green});

  @override
  State<BlinkingCursor> createState() => _BlinkingCursorState();
}

class _BlinkingCursorState extends State<BlinkingCursor>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600))
      ..repeat(reverse: true);
    _anim = Tween<double>(begin: 0, end: 1).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Opacity(
        opacity: _anim.value > 0.5 ? 1.0 : 0.0,
        child: Container(
          width: 10,
          height: 18,
          color: widget.color,
        ),
      ),
    );
  }
}

// ─── CRT Text Style Helper ───────────────────────────────────────────────────
TextStyle crtText({
  double size = 16,
  Color color = CRTColors.green,
  double letterSpacing = 1.0,
  FontWeight weight = FontWeight.normal,
}) {
  return TextStyle(
    fontFamily: 'Courier',
    fontSize: size,
    color: color,
    letterSpacing: letterSpacing,
    fontWeight: weight,
    height: 1.4,
  );
}

// ─── Pixel Button ────────────────────────────────────────────────────────────
class PixelButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color borderColor;
  final Color textColor;
  final double fontSize;

  const PixelButton({
    super.key,
    required this.label,
    this.onPressed,
    this.borderColor = CRTColors.green,
    this.textColor = CRTColors.green,
    this.fontSize = 16,
  });

  @override
  State<PixelButton> createState() => _PixelButtonState();
}

class _PixelButtonState extends State<PixelButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(color: widget.borderColor, width: 1.5),
            color: _hovered ? widget.borderColor : Colors.transparent,
          ),
          child: Text(
            widget.label,
            style: crtText(
              size: widget.fontSize,
              color: _hovered ? CRTColors.bgDeep : widget.textColor,
              letterSpacing: 2,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Glowing LED ─────────────────────────────────────────────────────────────
class GlowingLED extends StatefulWidget {
  final Color color;
  const GlowingLED({super.key, this.color = CRTColors.green});

  @override
  State<GlowingLED> createState() => _GlowingLEDState();
}

class _GlowingLEDState extends State<GlowingLED>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2000))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.color.withOpacity(0.6 + _ctrl.value * 0.4),
          boxShadow: [
            BoxShadow(
              color: widget.color.withOpacity(0.5 * _ctrl.value),
              blurRadius: 6,
              spreadRadius: 2,
            ),
          ],
        ),
      ),
    );
  }
}