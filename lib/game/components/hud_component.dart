import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class HudComponent extends PositionComponent {
  int round = 1;
  double timeLeft = 60.0;
  int playerWins = 0;
  int opponentWins = 0;
  bool paused = false;

  HudComponent() : super(position: Vector2.zero(), size: Vector2(480, 270));

  @override
  void render(Canvas canvas) {
    // Round + timer panel center
    _drawPanel(canvas);
    // Win dots under each health bar
    _drawWinDots(canvas);
    if (paused) _drawPauseOverlay(canvas);
  }

  void _drawPanel(Canvas canvas) {
    final panelPaint = Paint()..color = const Color(0xCC0A0A1A);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(190, 2, 100, 24),
        const Radius.circular(4),
      ),
      panelPaint,
    );

    final roundTp = TextPainter(
      text: TextSpan(
        text: 'ROUND $round',
        style: const TextStyle(
          color: Color(0xFFFFEB3B),
          fontSize: 7,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    roundTp.paint(canvas, Offset(240 - roundTp.width / 2, 4));

    final secs = timeLeft.ceil().clamp(0, 99);
    final timerTp = TextPainter(
      text: TextSpan(
        text: secs.toString().padLeft(2, '0'),
        style: TextStyle(
          color: secs <= 10 ? const Color(0xFFF44336) : const Color(0xFFE0E0E0),
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    timerTp.paint(canvas, Offset(240 - timerTp.width / 2, 12));
  }

  void _drawWinDots(Canvas canvas) {
    for (int i = 0; i < 2; i++) {
      final filled = i < playerWins;
      final dotPaint = Paint()
        ..color = filled ? const Color(0xFFFFEB3B) : const Color(0xFF333333);
      canvas.drawCircle(Offset(12.0 + i * 12, 24), 4, dotPaint);
    }
    for (int i = 0; i < 2; i++) {
      final filled = i < opponentWins;
      final dotPaint = Paint()
        ..color = filled ? const Color(0xFFFFEB3B) : const Color(0xFF333333);
      canvas.drawCircle(Offset(468.0 - i * 12, 24), 4, dotPaint);
    }
  }

  void _drawPauseOverlay(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 480, 270),
      Paint()..color = Colors.black.withOpacity(0.55),
    );
    final tp = TextPainter(
      text: const TextSpan(
        text: '— PAUSE —',
        style: TextStyle(
          color: Color(0xFFFFEB3B),
          fontSize: 18,
          fontWeight: FontWeight.bold,
          letterSpacing: 4,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(240 - tp.width / 2, 120));
  }
}
