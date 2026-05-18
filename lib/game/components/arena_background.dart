import 'package:flame/components.dart';
import 'package:flame/flame.dart';
import 'package:flutter/material.dart';

class ArenaBackground extends PositionComponent {
  // Wide enough to fill a 21:9 viewport when camera is height-fitted to 270 world units
  static const double _w = 1080.0;
  static const double _h = 270.0;

  ArenaBackground() : super(position: Vector2(-300, 0), size: Vector2(_w, _h));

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
    final w = size.x;
    final skyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: const [Color(0xFF0A0A1A), Color(0xFF1A0A2E), Color(0xFF2D1B4E)],
      ).createShader(Rect.fromLTWH(0, 0, w, 200));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, 200), skyPaint);
    _drawSkyline(canvas, w);
    canvas.drawRect(
        Rect.fromLTWH(0, 220, w, 50), Paint()..color = const Color(0xFF1A1A2E));
    canvas.drawLine(
        Offset(0, 220),
        Offset(w, 220),
        Paint()..color = const Color(0xFF00E5FF)..strokeWidth = 2);
    _drawGroundGrid(canvas, w);
    final moonX = w - 160;
    canvas.drawCircle(Offset(moonX, 35), 18, Paint()..color = const Color(0xFFE0E0FF));
    canvas.drawCircle(Offset(moonX + 6, 31), 14, Paint()..color = const Color(0xFF1A0A2E));
    _drawNeonSigns(canvas, w);
  }

  void _drawSkyline(Canvas canvas, double w) {
    final bp = Paint()..color = const Color(0xFF0D0D1A);
    // Tile buildings across the full width
    final buildings = [
      [0.009, 140.0, 35.0, 80.0], [0.046, 110.0, 30.0, 110.0],
      [0.079, 130.0, 45.0, 90.0], [0.125, 90.0, 40.0, 130.0],
      [0.167, 125.0, 55.0, 95.0], [0.222, 95.0, 38.0, 125.0],
      [0.264, 115.0, 50.0, 105.0], [0.315, 80.0, 42.0, 140.0],
      [0.361, 120.0, 38.0, 100.0], [0.403, 100.0, 45.0, 120.0],
      [0.454, 140.0, 35.0, 80.0], [0.491, 110.0, 30.0, 110.0],
      [0.528, 130.0, 45.0, 90.0], [0.569, 90.0, 40.0, 130.0],
      [0.611, 125.0, 55.0, 95.0], [0.657, 95.0, 38.0, 125.0],
      [0.704, 115.0, 50.0, 105.0], [0.750, 80.0, 42.0, 140.0],
      [0.796, 120.0, 38.0, 100.0], [0.843, 100.0, 45.0, 120.0],
      [0.898, 130.0, 45.0, 90.0], [0.940, 95.0, 38.0, 125.0],
    ];
    for (final b in buildings) {
      final bx = b[0] * w;
      canvas.drawRect(Rect.fromLTWH(bx, b[1], b[2], b[3]), bp);
      _drawWindows(canvas, bx, b[1], b[2], b[3]);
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

  void _drawGroundGrid(Canvas canvas, double w) {
    final mid = w / 2;
    final gp = Paint()
      ..color = const Color(0xFF00E5FF).withValues(alpha: 0.18)
      ..strokeWidth = 1;
    for (double y = 225; y < 270; y += 10) {
      canvas.drawLine(Offset(0, y), Offset(w, y), gp);
    }
    for (int i = -10; i <= 10; i++) {
      canvas.drawLine(
          Offset(mid + i * 80, 220), Offset(mid + i * 200, 270), gp);
    }
  }

  void _drawNeonSigns(Canvas canvas, double w) {
    _neon(canvas, w * 0.056, 145, 42, 14, const Color(0xFFFF4081));
    _neon(canvas, w * 0.185, 130, 38, 12, const Color(0xFF00E5FF));
    _neon(canvas, w * 0.324, 120, 44, 14, const Color(0xFFFFEB3B));
    _neon(canvas, w * 0.556, 145, 42, 14, const Color(0xFF00E5FF));
    _neon(canvas, w * 0.685, 130, 38, 12, const Color(0xFFFF4081));
    _neon(canvas, w * 0.824, 120, 44, 14, const Color(0xFFFFEB3B));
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
