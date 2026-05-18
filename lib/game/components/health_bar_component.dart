import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class HealthBarComponent extends PositionComponent {
  final String label;
  final bool mirrorFill; // fills from right for player 2
  double healthPercent = 1.0;

  static const double _barH = 10.0;
  static const double _labelH = 10.0;

  HealthBarComponent({
    required this.label,
    required this.mirrorFill,
    required super.position,
    required super.size,
  });

  @override
  void render(Canvas canvas) {
    final w = size.x;

    // Label
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          color: Color(0xFFE0E0E0),
          fontSize: 7,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      mirrorFill ? Offset(w - tp.width, 0) : Offset.zero,
    );

    // Bar background
    final bgPaint = Paint()..color = const Color(0xFF1A1A1A);
    canvas.drawRect(Rect.fromLTWH(0, _labelH, w, _barH), bgPaint);

    // Health fill
    final fillW = w * healthPercent.clamp(0.0, 1.0);
    final fillColor = _healthColor(healthPercent);
    final fillRect = mirrorFill
        ? Rect.fromLTWH(w - fillW, _labelH, fillW, _barH)
        : Rect.fromLTWH(0, _labelH, fillW, _barH);
    canvas.drawRect(fillRect, Paint()..color = fillColor);

    // Border
    final borderPaint = Paint()
      ..color = const Color(0xFF00E5FF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRect(Rect.fromLTWH(0, _labelH, w, _barH), borderPaint);

    // Segment dividers
    final divPaint = Paint()
      ..color = Colors.black.withOpacity(0.5)
      ..strokeWidth = 1;
    for (int i = 1; i < 10; i++) {
      final dx = w * i / 10;
      canvas.drawLine(
        Offset(dx, _labelH),
        Offset(dx, _labelH + _barH),
        divPaint,
      );
    }
  }

  Color _healthColor(double pct) {
    if (pct > 0.5) return const Color(0xFF4CAF50);
    if (pct > 0.25) return const Color(0xFFFF9800);
    return const Color(0xFFF44336);
  }
}
