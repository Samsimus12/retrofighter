import 'package:flutter/material.dart';
import 'fight_screen.dart';

class TitleScreen extends StatefulWidget {
  const TitleScreen({super.key});

  @override
  State<TitleScreen> createState() => _TitleScreenState();
}

class _TitleScreenState extends State<TitleScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _blink;
  late Animation<double> _alpha;

  @override
  void initState() {
    super.initState();
    _blink = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);
    _alpha = Tween(begin: 0.3, end: 1.0).animate(_blink);
  }

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _startGame,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: CustomPaint(
          painter: _TitlePainter(),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Title
                const Text(
                  'RETRO',
                  style: TextStyle(
                    color: Color(0xFF00E5FF),
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 16,
                    height: 0.9,
                    shadows: [
                      Shadow(color: Color(0xFF00E5FF), blurRadius: 20),
                      Shadow(color: Colors.black, offset: Offset(3, 3)),
                    ],
                  ),
                ),
                const Text(
                  'FIGHTER',
                  style: TextStyle(
                    color: Color(0xFFFF4081),
                    fontSize: 56,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 10,
                    height: 0.9,
                    shadows: [
                      Shadow(color: Color(0xFFFF4081), blurRadius: 24),
                      Shadow(color: Colors.black, offset: Offset(3, 3)),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                // Fighter silhouettes (placeholder)
                _buildFighterRow(),
                const SizedBox(height: 24),
                // Blink prompt
                AnimatedBuilder(
                  animation: _alpha,
                  builder: (_, __) => Opacity(
                    opacity: _alpha.value,
                    child: const Text(
                      'TAP TO START',
                      style: TextStyle(
                        color: Color(0xFFFFEB3B),
                        fontSize: 14,
                        letterSpacing: 6,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'NINJA  vs  CYBER SAMURAI',
                  style: TextStyle(
                    color: Color(0xFF757575),
                    fontSize: 9,
                    letterSpacing: 4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFighterRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _FighterIcon(color: const Color(0xFF1565C0), label: 'NINJA'),
        const SizedBox(width: 24),
        const Text(
          'VS',
          style: TextStyle(
            color: Color(0xFFFFEB3B),
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 3,
          ),
        ),
        const SizedBox(width: 24),
        _FighterIcon(color: const Color(0xFFB71C1C), label: 'CYBER'),
      ],
    );
  }

  void _startGame() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const FightScreen()),
    );
  }
}

class _FighterIcon extends StatelessWidget {
  final Color color;
  final String label;
  const _FighterIcon({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CustomPaint(
          size: const Size(36, 52),
          painter: _FighterIconPainter(color: color),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 8,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }
}

class _FighterIconPainter extends CustomPainter {
  final Color color;
  const _FighterIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    final skin = Paint()..color = const Color(0xFFFFD54F);
    canvas.drawCircle(Offset(size.width / 2, 8), 8, skin);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.2, 18, size.width * 0.6, size.height * 0.5),
        const Radius.circular(4),
      ),
      p,
    );
    canvas.drawRect(Rect.fromLTWH(size.width * 0.2, 42, size.width * 0.22, 10), skin);
    canvas.drawRect(Rect.fromLTWH(size.width * 0.58, 42, size.width * 0.22, 10), skin);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _TitlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Neon grid floor
    final gridPaint = Paint()
      ..color = const Color(0xFF00E5FF).withOpacity(0.08)
      ..strokeWidth = 1;
    for (double y = size.height * 0.7; y < size.height; y += 18) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    for (int i = -5; i <= 5; i++) {
      canvas.drawLine(
        Offset(size.width / 2 + i * 80, size.height * 0.7),
        Offset(size.width / 2 + i * 200, size.height),
        gridPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_) => false;
}
