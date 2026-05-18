import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../game/game_input.dart';

class JoystickWidget extends StatefulWidget {
  final GameInput input;
  final double size;

  const JoystickWidget({super.key, required this.input, this.size = 84});

  @override
  State<JoystickWidget> createState() => _JoystickWidgetState();
}

class _JoystickWidgetState extends State<JoystickWidget> {
  Offset _thumb = Offset.zero;
  static const double _maxTravel = 28.0;

  double get _baseR => widget.size / 2;
  double get _thumbR => widget.size * 0.21;

  void _update(Offset local) {
    final center = Offset(_baseR, _baseR);
    var delta = local - center;
    final dist = delta.distance;
    if (dist > _maxTravel) delta = delta * (_maxTravel / dist);
    setState(() => _thumb = delta);
    widget.input.joyX = delta.dx / _maxTravel;
    widget.input.joyY = delta.dy / _maxTravel;
  }

  void _reset() {
    setState(() => _thumb = Offset.zero);
    widget.input.joyX = 0;
    widget.input.joyY = 0;
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return GestureDetector(
      onPanStart: (d) => _update(d.localPosition),
      onPanUpdate: (d) => _update(d.localPosition),
      onPanEnd: (_) => _reset(),
      onPanCancel: _reset,
      child: SizedBox(
        width: s,
        height: s,
        child: CustomPaint(painter: _JoystickPainter(_thumb, _baseR, _thumbR)),
      ),
    );
  }
}

class _JoystickPainter extends CustomPainter {
  final Offset thumb;
  final double baseR;
  final double thumbR;

  _JoystickPainter(this.thumb, this.baseR, this.thumbR);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(baseR, baseR);

    // Outer base ring (recessed look)
    canvas.drawCircle(
      center,
      baseR - 2,
      Paint()..color = const Color(0xFF1A1A1A),
    );
    canvas.drawCircle(
      center,
      baseR - 2,
      Paint()
        ..color = Colors.transparent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    // Depth ring
    canvas.drawCircle(
      center,
      baseR - 6,
      Paint()..color = const Color(0xFF111111),
    );

    // Direction tick marks
    final tickPaint = Paint()
      ..color = const Color(0xFF333333)
      ..strokeWidth = 1.5;
    for (int i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      final inner = center + Offset(math.cos(angle), math.sin(angle)) * (baseR - 14);
      final outer = center + Offset(math.cos(angle), math.sin(angle)) * (baseR - 8);
      canvas.drawLine(inner, outer, tickPaint);
    }

    // Thumb shadow
    canvas.drawCircle(
      center + thumb + const Offset(1.5, 2),
      thumbR,
      Paint()..color = Colors.black.withOpacity(0.4),
    );

    // Thumb (shaded sphere look)
    final thumbCenter = center + thumb;
    final gradient = RadialGradient(
      center: const Alignment(-0.3, -0.3),
      radius: 0.8,
      colors: [const Color(0xFF888888), const Color(0xFF3A3A3A)],
    );
    canvas.drawCircle(
      thumbCenter,
      thumbR,
      Paint()
        ..shader = gradient.createShader(
          Rect.fromCircle(center: thumbCenter, radius: thumbR),
        ),
    );

    // Thumb center dot
    canvas.drawCircle(
      thumbCenter,
      thumbR * 0.25,
      Paint()..color = const Color(0xFF222222),
    );
  }

  @override
  bool shouldRepaint(_JoystickPainter old) => old.thumb != thumb;
}
