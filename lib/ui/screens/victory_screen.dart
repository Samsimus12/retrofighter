import 'package:flutter/material.dart';
import 'title_screen.dart';

class VictoryScreen extends StatefulWidget {
  final bool playerWon;
  final VoidCallback onPlayAgain;

  const VictoryScreen({
    super.key,
    required this.playerWon,
    required this.onPlayAgain,
  });

  @override
  State<VictoryScreen> createState() => _VictoryScreenState();
}

class _VictoryScreenState extends State<VictoryScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final winColor =
        widget.playerWon ? const Color(0xFFFFEB3B) : const Color(0xFFF44336);
    final winnerName = widget.playerWon ? 'NINJA' : 'CYBER SAMURAI';

    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: ScaleTransition(
          scale: _scale,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                widget.playerWon ? 'YOU WIN!' : 'GAME OVER',
                style: TextStyle(
                  color: winColor,
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 8,
                  shadows: [Shadow(color: winColor, blurRadius: 24)],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$winnerName WINS!',
                style: const TextStyle(
                  color: Color(0xFFE0E0E0),
                  fontSize: 16,
                  letterSpacing: 4,
                ),
              ),
              const SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _MenuButton(
                    label: 'PLAY AGAIN',
                    color: const Color(0xFF00E5FF),
                    onTap: widget.onPlayAgain,
                  ),
                  const SizedBox(width: 24),
                  _MenuButton(
                    label: 'MENU',
                    color: const Color(0xFF757575),
                    onTap: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const TitleScreen()),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _MenuButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 2),
          borderRadius: BorderRadius.circular(4),
          color: color.withOpacity(0.1),
          boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 12)],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 13,
            fontWeight: FontWeight.bold,
            letterSpacing: 3,
          ),
        ),
      ),
    );
  }
}
