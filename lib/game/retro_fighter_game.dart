import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'game_input.dart';
import 'components/arena_background.dart';
import 'components/health_bar_component.dart';
import 'components/hud_component.dart';
import 'fighter/player_fighter.dart';
import 'fighter/ai_fighter.dart';
import 'fighter/fighter_base.dart';

enum GamePhase { countdown, fighting, roundOver, gameOver }

class RetroFighterGame extends FlameGame {
  static const _worldW = 480.0;
  static const _worldH = 270.0;
  static const _fighterW = 48.0;
  static const _fighterH = 80.0;
  static const _groundY = FighterBase.groundY;
  static const _roundDuration = 60.0;

  final GameInput input;
  GamePhase phase = GamePhase.countdown;

  late PlayerFighter player;
  late AIFighter opponent;
  late HealthBarComponent playerBar;
  late HealthBarComponent opponentBar;
  late HudComponent hud;

  int round = 1;
  int playerWins = 0;
  int opponentWins = 0;
  double timeLeft = _roundDuration;
  double phaseTimer = 0;
  bool _paused = false;

  VoidCallback? onRoundOver;
  void Function(bool playerWon)? onGameOver;

  RetroFighterGame({required this.input});

  void _fitCamera() {
    final h = canvasSize.y;
    if (h <= 0) return;
    camera.viewfinder.zoom = h / _worldH;
    camera.viewfinder.position = Vector2(_worldW / 2, _worldH / 2);
    camera.viewfinder.anchor = Anchor.center;
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _fitCamera();
  }

  @override
  Future<void> onLoad() async {
    _fitCamera();

    await world.add(ArenaBackground());

    player = PlayerFighter(
      input: input,
      position: Vector2(90, _groundY - _fighterH),
      size: Vector2(_fighterW, _fighterH),
    );
    opponent = AIFighter(
      position: Vector2(340, _groundY - _fighterH),
      size: Vector2(_fighterW, _fighterH),
    );
    player.opponent = opponent;
    opponent.opponent = player;

    await world.addAll([player, opponent]);

    // HUD (lives in the world so it renders in logical coords)
    hud = HudComponent()..priority = 10;
    playerBar = HealthBarComponent(
      label: 'NINJA',
      mirrorFill: false,
      position: Vector2(8, 4),
      size: Vector2(140, 22),
    )..priority = 10;
    opponentBar = HealthBarComponent(
      label: 'CYBER',
      mirrorFill: true,
      position: Vector2(332, 4),
      size: Vector2(140, 22),
    )..priority = 10;

    await world.addAll([hud, playerBar, opponentBar]);

    _beginCountdown();
  }

  void _beginCountdown() {
    phase = GamePhase.countdown;
    phaseTimer = 0;
    timeLeft = _roundDuration;
    hud.paused = false;
    if (!overlays.isActive('countdown')) overlays.add('countdown');
  }

  void togglePause() {
    if (phase == GamePhase.fighting) {
      _paused = !_paused;
      hud.paused = _paused;
      if (_paused) {
        pauseEngine();
      } else {
        resumeEngine();
      }
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_paused) return;

    // Sync HUD
    playerBar.healthPercent = player.health / FighterBase.maxHealth;
    opponentBar.healthPercent = opponent.health / FighterBase.maxHealth;
    hud.round = round;
    hud.timeLeft = timeLeft;
    hud.playerWins = playerWins;
    hud.opponentWins = opponentWins;

    phaseTimer += dt;

    switch (phase) {
      case GamePhase.countdown:
        if (phaseTimer >= 2.0) {
          phase = GamePhase.fighting;
          overlays.remove('countdown');
        }
      case GamePhase.fighting:
        _handleFighting(dt);
      case GamePhase.roundOver:
        if (phaseTimer >= 2.5) _startNextRound();
      case GamePhase.gameOver:
        break;
    }
  }

  void _handleFighting(double dt) {
    timeLeft -= dt;

    // Check win conditions
    final playerDead = player.isDead;
    final opponentDead = opponent.isDead;

    if (playerDead || opponentDead || timeLeft <= 0) {
      _endRound(playerWon: !playerDead && (opponentDead || player.health > opponent.health));
    }
  }

  void _endRound({required bool playerWon}) {
    phase = GamePhase.roundOver;
    phaseTimer = 0;

    if (playerWon) {
      playerWins++;
      opponent.changeState(FighterState.defeat);
      player.changeState(FighterState.victory);
    } else {
      opponentWins++;
      player.changeState(FighterState.defeat);
      opponent.changeState(FighterState.victory);
    }

    onRoundOver?.call();

    if (playerWins >= 2 || opponentWins >= 2) {
      phase = GamePhase.gameOver;
      onGameOver?.call(playerWins >= 2);
    }
  }

  void _startNextRound() {
    round++;
    _resetFighters();
    _beginCountdown();
  }

  void _resetFighters() {
    player.position = Vector2(90, _groundY - _fighterH);
    player.health = FighterBase.maxHealth;
    player.velX = 0;
    player.velY = 0;
    player.isGrounded = true;
    player.changeState(FighterState.idle);

    opponent.position = Vector2(340, _groundY - _fighterH);
    opponent.health = FighterBase.maxHealth;
    opponent.velX = 0;
    opponent.velY = 0;
    opponent.isGrounded = true;
    opponent.changeState(FighterState.idle);
  }

  void startNewGame() {
    round = 1;
    playerWins = 0;
    opponentWins = 0;
    _resetFighters();
    _beginCountdown();
    if (_paused) togglePause();
  }
}

