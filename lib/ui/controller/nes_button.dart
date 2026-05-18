import 'package:flutter/material.dart';

enum NesButtonStyle { round, oval }

class NesButton extends StatefulWidget {
  final String label;
  final Color color;
  final NesButtonStyle style;
  final double size;
  final VoidCallback? onPressed;
  final VoidCallback? onReleased;
  final ValueChanged<bool>? onChanged;

  const NesButton({
    super.key,
    required this.label,
    this.color = const Color(0xFFCC1A1A),
    this.style = NesButtonStyle.round,
    this.size = 44,
    this.onPressed,
    this.onReleased,
    this.onChanged,
  });

  @override
  State<NesButton> createState() => _NesButtonState();
}

class _NesButtonState extends State<NesButton> {
  bool _pressed = false;

  void _setPressed(bool v) {
    if (_pressed == v) return;
    setState(() => _pressed = v);
    if (v) {
      widget.onPressed?.call();
    } else {
      widget.onReleased?.call();
    }
    widget.onChanged?.call(v);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return GestureDetector(
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onPanStart: (_) => _setPressed(true),
      onPanEnd: (_) => _setPressed(false),
      onPanCancel: () => _setPressed(false),
      child: CustomPaint(
        size: widget.style == NesButtonStyle.round
            ? Size(s, s)
            : Size(s * 1.5, s * 0.55),
        painter: _NesButtonPainter(
          color: widget.color,
          pressed: _pressed,
          label: widget.label,
          style: widget.style,
        ),
      ),
    );
  }
}

class _NesButtonPainter extends CustomPainter {
  final Color color;
  final bool pressed;
  final String label;
  final NesButtonStyle style;

  _NesButtonPainter({
    required this.color,
    required this.pressed,
    required this.label,
    required this.style,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (style == NesButtonStyle.round) {
      _paintRound(canvas, size);
    } else {
      _paintOval(canvas, size);
    }
  }

  void _paintRound(Canvas canvas, Size size) {
    final r = size.width / 2;
    final center = Offset(r, r);
    final offset = pressed ? 2.0 : 0.0;

    // Shadow
    if (!pressed) {
      canvas.drawCircle(
        center + const Offset(0, 4),
        r,
        Paint()..color = Colors.black.withOpacity(0.5),
      );
    }

    // Button body
    final bodyPaint = Paint()..color = pressed ? color.withRed((color.red * 0.7).toInt()) : color;
    canvas.drawCircle(center + Offset(0, offset), r, bodyPaint);

    // Top highlight
    canvas.drawCircle(
      center + Offset(-r * 0.25, -r * 0.25 + offset),
      r * 0.35,
      Paint()..color = Colors.white.withOpacity(pressed ? 0.1 : 0.25),
    );

    // Label
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: Colors.white.withOpacity(0.9),
          fontSize: r * 0.55,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      center + Offset(-tp.width / 2, -tp.height / 2 + offset),
    );
  }

  void _paintOval(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(size.height / 2));
    final offset = pressed ? 1.5 : 0.0;

    if (!pressed) {
      canvas.drawRRect(
        rrect.shift(const Offset(0, 3)),
        Paint()..color = Colors.black.withOpacity(0.45),
      );
    }

    canvas.drawRRect(
      rrect.shift(Offset(0, offset)),
      Paint()..color = pressed ? color.withRed((color.red * 0.7).toInt()) : color,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(4, 2 + offset, size.width - 8, size.height * 0.45),
        Radius.circular(size.height / 2),
      ),
      Paint()..color = Colors.white.withOpacity(pressed ? 0.05 : 0.18),
    );

    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: const Color(0xFFE53935),
          fontSize: size.height * 0.55,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(
        size.width / 2 - tp.width / 2,
        size.height / 2 - tp.height / 2 + offset,
      ),
    );
  }

  @override
  bool shouldRepaint(_NesButtonPainter old) =>
      old.pressed != pressed || old.color != color;
}
