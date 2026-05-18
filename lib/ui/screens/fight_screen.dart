import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../../game/game_input.dart';
import '../../game/retro_fighter_game.dart';
import '../controller/nes_controller_widget.dart';
import 'victory_screen.dart';

class FightScreen extends StatefulWidget {
  const FightScreen({super.key});

  @override
  State<FightScreen> createState() => _FightScreenState();
}

class _FightScreenState extends State<FightScreen> {
  late final GameInput _input;
  late final RetroFighterGame _game;

  @override
  void initState() {
    super.initState();
    _input = GameInput();
    _game = RetroFighterGame(input: _input);
    _game.onGameOver = _handleGameOver;
  }

  void _handleGameOver(bool playerWon) {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => VictoryScreen(
            playerWon: playerWon,
            onPlayAgain: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const FightScreen()),
              );
            },
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final totalH = constraints.maxHeight;
            final controllerH = (totalH * 0.30).clamp(90.0, 160.0);
            final gameH = totalH - controllerH;

            return Column(
              children: [
                SizedBox(
                  height: gameH,
                  child: GameWidget<RetroFighterGame>(
                    game: _game,
                    overlayBuilderMap: {
                      'countdown': (context, game) => _buildCountdown(context, game),
                    },
                  ),
                ),
                SizedBox(
                  height: controllerH,
                  child: NesControllerWidget(
                    input: _input,
                    onStart: _game.togglePause,
                    onSelect: () {}, // future: quit to menu
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCountdown(BuildContext context, RetroFighterGame game) {
    if (game.phase != GamePhase.countdown) return const SizedBox.shrink();
    final secs = (1.5 - game.phaseTimer).ceil();
    final text = secs > 0 ? '$secs' : 'FIGHT!';
    return Center(
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFFFFEB3B),
          fontSize: 56,
          fontWeight: FontWeight.bold,
          letterSpacing: 4,
          shadows: [
            Shadow(color: Colors.black, blurRadius: 12, offset: Offset(2, 2)),
          ],
        ),
      ),
    );
  }
}
