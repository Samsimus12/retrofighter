import 'package:flame/components.dart';
import 'package:flame/flame.dart';
import 'package:flutter/material.dart';

class ArenaBackground extends PositionComponent {
  ArenaBackground() : super(position: Vector2.zero(), size: Vector2(480, 270));

  Sprite? _bgSprite;

  @override
  Future<void> onLoad() async {
    try {
      final img = await Flame.images.load('backgrounds/arena.png');
      _bgSprite = Sprite(img);
    } catch (_) {
      // No image available — procedural background used instead
    }
  }

  @override
  void render(Canvas canvas) {
    if (_bgSprite != null) {
      _bgSprite!.render(canvas, size: size);
    } else {
      _renderProcedural(canvas);
    }
  }

  void _renderProcedural(Canvas canvas) {
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF0A0A1A), Color(0xFF1A0A2E), Color(0xFF2D1B4E)],
      ).createShader(Rect.fromLTWH(0, 0, 480, 200));
    canvas.drawRect(const Rect.fromLTWH(0, 0, 480, 200), skyPaint);
    _drawSkyline(canvas);
    canvas.drawRect(
        const Rect.fromLTWH(0, 220, 480, 50), Paint()..color = const Color(0xFF1A1A2E));
    canvas.drawLine(
        const Offset(0, 220),
        const Offset(480, 220),
        Paint()..color = const Color(0xFF00E5FF)..strokeWidth = 2);
    _drawGroundGrid(canvas);
    canvas.drawCircle(const Offset(420, 35), 18, Paint()..color = const Color(0xFFE0E0FF));
    canvas.drawCircle(const Offset(426, 31), 14, Paint()..color = const Color(0xFF1A0A2E));
    _drawNeonSigns(canvas);
  }

  void _drawSkyline(Canvas canvas) {
    final bp = Paint()..color = const Color(0xFF0D0D1A);
    for (final b in [
      [10.0, 140.0, 35.0, 80.0], [50.0, 110.0, 30.0, 110.0],
      [85.0, 130.0, 45.0, 90.0], [135.0, 90.0, 40.0, 130.0],
      [180.0, 125.0, 55.0, 95.0], [240.0, 95.0, 38.0, 125.0],
      [285.0, 115.0, 50.0, 105.0], [340.0, 80.0, 42.0, 140.0],
      [390.0, 120.0, 38.0, 100.0], [435.0, 100.0, 45.0, 120.0],
    ]) {
      canvas.drawRect(Rect.fromLTWH(b[0], b[1], b[2], b[3]), bp);
      _drawWindows(canvas, b[0], b[1], b[2], b[3]);
    }
  }

  void _drawWindows(Canvas canvas, double bx, double by, double bw, double bh) {
    final y1 = Paint()..color = const Color(0xFFFFEB3B).withValues(alpha: 0.5);
    final y2 = Paint()..color = const Color(0xFFFF4081).withValues(alpha: 0.6);
    for (double wx = bx + 4; wx < bx + bw - 4; wx += 8) {
      for (double wy = by + 6; wy < by + bh - 4; wy += 8) {
        canvas.drawRect(
            Rect.fromLTWH(wx, wy, 4, 4), (wx * wy).toInt() % 3 == 0 ? y2 : y1);
      }
    }
  }

  void _drawGroundGrid(Canvas canvas) {
    final gp = Paint()
      ..color = const Color(0xFF00E5FF).withValues(alpha: 0.18)
      ..strokeWidth = 1;
    for (double y = 225; y < 270; y += 10) {
      canvas.drawLine(Offset(0, y), Offset(480, y), gp);
    }
    for (int i = -6; i <= 6; i++) {
      canvas.drawLine(
          Offset(240 + i * 80, 220), Offset(240 + i * 200, 270), gp);
    }
  }

  void _drawNeonSigns(Canvas canvas) {
    _neon(canvas, 60, 145, 42, 14, const Color(0xFFFF4081));
    _neon(canvas, 200, 130, 38, 12, const Color(0xFF00E5FF));
    _neon(canvas, 350, 120, 44, 14, const Color(0xFFFFEB3B));
  }

  void _neon(Canvas canvas, double x, double y, double w, double h, Color c) {
    canvas.drawRect(
      Rect.fromLTWH(x - 3, y - 3, w + 6, h + 6),
      Paint()..color = c.withValues(alpha: 0.3)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawRect(
      Rect.fromLTWH(x, y, w, h),
      Paint()..color = c..style = PaintingStyle.stroke..strokeWidth = 1.5,
    );
  }
}
