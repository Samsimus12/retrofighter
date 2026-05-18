import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flame/flame.dart';
import 'package:flame/sprite.dart';
import 'package:flutter/material.dart';

enum FighterState {
  idle,
  walkForward,
  walkBackward,
  jump,
  crouch,
  punch,
  kick,
  special,
  block,
  hit,
  knockdown,
  getUp,
  victory,
  defeat,
}

abstract class FighterBase extends PositionComponent {
  FighterBase({super.position, super.size});

  // ── Constants ──────────────────────────────────────────────────────────────
  static const double gravity = 520;
  static const double walkSpeed = 90;
  static const double jumpVelocity = -310;
  static const double groundY = 220;
  static const double maxHealth = 100;

  static const double punchRange = 58;
  static const double kickRange = 68;
  static const double specialRange = 85;
  static const double punchDamage = 8;
  static const double kickDamage = 13;
  static const double specialDamage = 26;
  static const double blockReduction = 0.28;

  // ── State ──────────────────────────────────────────────────────────────────
  FighterState _state = FighterState.idle;
  FighterState get currentState => _state;

  double health = maxHealth;
  double velX = 0;
  double velY = 0;
  bool isGrounded = true;
  bool facingRight = true;
  double stateTimer = 0;
  double flashTimer = 0;
  bool _hasHitThisAttack = false;

  FighterBase? opponent;

  // ── Sprite support ────────────────────────────────────────────────────────
  final Map<FighterState, SpriteAnimationTicker> _tickers = {};
  bool _spritesLoaded = false;

  /// Override with 'ninja' or 'cyber_samurai'.
  String get spriteFolderName;

  /// Whether the generated sprite naturally faces right.
  bool get defaultFacingRight;

  // ── Abstract identity ─────────────────────────────────────────────────────
  Color get bodyColor;
  Color get headColor;
  String get fighterName;

  // ── Queries ────────────────────────────────────────────────────────────────
  bool get isDead => health <= 0;

  bool get isControllable =>
      _state != FighterState.hit &&
      _state != FighterState.knockdown &&
      _state != FighterState.getUp &&
      _state != FighterState.victory &&
      _state != FighterState.defeat;

  bool get canAttack =>
      isGrounded &&
      (_state == FighterState.idle ||
          _state == FighterState.walkForward ||
          _state == FighterState.walkBackward ||
          _state == FighterState.crouch);

  bool get canMove =>
      _state == FighterState.idle ||
      _state == FighterState.walkForward ||
      _state == FighterState.walkBackward ||
      _state == FighterState.crouch;

  bool get isAttacking =>
      _state == FighterState.punch ||
      _state == FighterState.kick ||
      _state == FighterState.special;

  bool get isInActiveAttackFrames {
    switch (_state) {
      case FighterState.punch:
        return stateTimer >= 0.06 && stateTimer <= 0.22;
      case FighterState.kick:
        return stateTimer >= 0.08 && stateTimer <= 0.30;
      case FighterState.special:
        return stateTimer >= 0.10 && stateTimer <= 0.48;
      default:
        return false;
    }
  }

  double get attackRange {
    switch (_state) {
      case FighterState.punch:
        return punchRange;
      case FighterState.kick:
        return kickRange;
      case FighterState.special:
        return specialRange;
      default:
        return 0;
    }
  }

  double get attackDamage {
    switch (_state) {
      case FighterState.punch:
        return punchDamage;
      case FighterState.kick:
        return kickDamage;
      case FighterState.special:
        return specialDamage;
      default:
        return 0;
    }
  }

  // ── Sprite loading ────────────────────────────────────────────────────────

  @override
  Future<void> onLoad() async {
    await _loadSprites();
  }

  Future<void> _loadSprites() async {
    for (final state in FighterState.values) {
      final folder = _stateFolder(state);
      if (folder == null) continue;
      final frames = await _loadFrames(
          'sprites/$spriteFolderName/$folder');
      if (frames.isNotEmpty) {
        final anim = SpriteAnimation.spriteList(
          frames,
          stepTime: _stepTime(state),
          loop: _isLooping(state),
        );
        _tickers[state] = anim.createTicker();
      }
    }
    _spritesLoaded = true;
  }

  Future<List<Sprite>> _loadFrames(String basePath) async {
    final frames = <Sprite>[];
    for (int i = 0; i < 16; i++) {
      final path = '$basePath/frame_${i.toString().padLeft(2, '0')}.png';
      try {
        final img = await Flame.images.load(path);
        frames.add(Sprite(img));
      } catch (_) {
        break; // no more frames for this animation
      }
    }
    return frames;
  }

  String? _stateFolder(FighterState state) {
    switch (state) {
      case FighterState.idle:
        return 'idle';
      case FighterState.walkForward:
      case FighterState.walkBackward:
        return 'walk';
      case FighterState.jump:
        return 'jump';
      case FighterState.crouch:
        return 'block'; // reuse block sprite for crouch
      case FighterState.punch:
        return 'punch';
      case FighterState.kick:
        return 'kick';
      case FighterState.special:
        return 'special';
      case FighterState.block:
        return 'block';
      case FighterState.hit:
        return 'hit';
      case FighterState.knockdown:
      case FighterState.getUp:
        return 'knockdown';
      case FighterState.victory:
        return 'victory';
      case FighterState.defeat:
        return 'defeat';
    }
  }

  double _stepTime(FighterState state) {
    switch (state) {
      case FighterState.punch:
      case FighterState.kick:
        return 0.065;
      case FighterState.hit:
      case FighterState.special:
        return 0.09;
      case FighterState.walkForward:
      case FighterState.walkBackward:
        return 0.095;
      case FighterState.idle:
        return 0.14;
      default:
        return 0.12;
    }
  }

  bool _isLooping(FighterState state) {
    switch (state) {
      case FighterState.idle:
      case FighterState.walkForward:
      case FighterState.walkBackward:
      case FighterState.block:
      case FighterState.crouch:
      case FighterState.victory:
        return true;
      default:
        return false;
    }
  }

  // ── State machine ─────────────────────────────────────────────────────────

  void changeState(FighterState newState) {
    if (_state == newState) return;
    _tickers[_state]?.reset();
    _state = newState;
    stateTimer = 0;
    if (newState == FighterState.punch ||
        newState == FighterState.kick ||
        newState == FighterState.special) {
      _hasHitThisAttack = false;
    }
  }

  void takeDamage(double amount) {
    final actual =
        _state == FighterState.block ? amount * blockReduction : amount;
    health = (health - actual).clamp(0, maxHealth);
    flashTimer = 0.15;
    if (_state != FighterState.block) {
      if (health <= 0 || amount >= specialDamage) {
        changeState(FighterState.knockdown);
      } else {
        changeState(FighterState.hit);
      }
    }
  }

  void doJump({double horizontalVel = 0}) {
    if (!isGrounded) return;
    velY = jumpVelocity;
    velX = horizontalVel;
    isGrounded = false;
    changeState(FighterState.jump);
  }

  void doPunch() {
    changeState(FighterState.punch);
    velX = 0;
  }

  void doKick() {
    changeState(FighterState.kick);
    velX = 0;
  }

  void doSpecial() {
    changeState(FighterState.special);
    velX = 0;
  }

  void doBlock() {
    if (_state != FighterState.block) changeState(FighterState.block);
  }

  void idle() {
    if (canMove) changeState(FighterState.idle);
  }

  void walkForward() {
    velX = facingRight ? walkSpeed : -walkSpeed;
    if (_state != FighterState.walkForward) changeState(FighterState.walkForward);
  }

  void walkBackward() {
    velX = facingRight ? -walkSpeed : walkSpeed;
    if (_state != FighterState.walkBackward) changeState(FighterState.walkBackward);
  }

  void doCrouch() {
    velX = 0;
    if (_state != FighterState.crouch) changeState(FighterState.crouch);
  }

  void updateFacing() {
    if (opponent != null) facingRight = opponent!.x > x;
  }

  // ── Update ────────────────────────────────────────────────────────────────

  @override
  void update(double dt) {
    super.update(dt);

    stateTimer += dt;
    if (flashTimer > 0) flashTimer -= dt;

    // Advance sprite animation
    _tickers[_state]?.update(dt);

    // Physics
    if (!isGrounded) {
      velY += gravity * dt;
      y += velY * dt;
      x += velX * dt;
      final groundedY = groundY - size.y;
      if (y >= groundedY) {
        y = groundedY;
        velY = 0;
        velX = 0;
        isGrounded = true;
        changeState(FighterState.idle);
      }
    } else if (_state == FighterState.walkForward ||
        _state == FighterState.walkBackward) {
      x += velX * dt;
    }

    x = x.clamp(10, 480 - size.x - 10);

    if (isControllable) updateFacing();

    _checkAttackHit();
    _resolveStateTimeout();
  }

  void _checkAttackHit() {
    if (opponent == null || !isInActiveAttackFrames || _hasHitThisAttack) return;
    final distance = (opponent!.x - x).abs();
    if (distance <= attackRange) {
      _hasHitThisAttack = true;
      opponent!.takeDamage(attackDamage);
    }
  }

  void _resolveStateTimeout() {
    switch (_state) {
      case FighterState.punch:
        if (stateTimer >= 0.35) changeState(FighterState.idle);
      case FighterState.kick:
        if (stateTimer >= 0.45) changeState(FighterState.idle);
      case FighterState.special:
        if (stateTimer >= 0.65) changeState(FighterState.idle);
      case FighterState.hit:
        if (stateTimer >= 0.40) changeState(FighterState.idle);
      case FighterState.knockdown:
        if (stateTimer >= 1.1) changeState(FighterState.getUp);
      case FighterState.getUp:
        if (stateTimer >= 0.6) changeState(FighterState.idle);
      default:
        break;
    }
  }

  // ── Render ────────────────────────────────────────────────────────────────

  @override
  void render(Canvas canvas) {
    final anim = _spritesLoaded ? _tickers[_state] : null;
    if (anim != null) {
      _renderSprite(canvas, anim);
    } else {
      _renderPlaceholder(canvas);
    }
    _renderFlash(canvas);
  }

  void _renderSprite(Canvas canvas, SpriteAnimationTicker anim) {
    final sprite = anim.getSprite();
    // Flip horizontally if fighter is facing opposite of the sprite's natural direction
    final shouldFlip = facingRight != defaultFacingRight;
    if (shouldFlip) {
      canvas.save();
      canvas.translate(size.x, 0);
      canvas.scale(-1, 1);
      sprite.render(canvas, size: size);
      canvas.restore();
    } else {
      sprite.render(canvas, size: size);
    }
  }

  void _renderFlash(Canvas canvas) {
    if (flashTimer <= 0) return;
    final alpha = math.min(flashTimer / 0.15, 0.55);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, size.y),
      Paint()..color = Colors.white.withValues(alpha: alpha),
    );
  }

  // ── Placeholder renderer (used until / if sprites are unavailable) ─────────

  Color get _stateColor {
    switch (_state) {
      case FighterState.idle:
        return bodyColor;
      case FighterState.walkForward:
      case FighterState.walkBackward:
        return bodyColor.withValues(alpha: 0.85);
      case FighterState.jump:
        return Colors.yellow.shade700;
      case FighterState.crouch:
        return bodyColor.withValues(alpha: 0.7);
      case FighterState.punch:
        return Colors.orange.shade700;
      case FighterState.kick:
        return Colors.deepOrange.shade700;
      case FighterState.special:
        return Colors.purple.shade400;
      case FighterState.block:
        return Colors.blueGrey.shade600;
      case FighterState.hit:
        return Colors.red.shade400;
      case FighterState.knockdown:
      case FighterState.getUp:
        return Colors.brown.shade400;
      case FighterState.victory:
        return Colors.yellow.shade600;
      case FighterState.defeat:
        return Colors.grey.shade600;
    }
  }

  void _renderPlaceholder(Canvas canvas) {
    final h = size.y;
    final w = size.x;

    // Shadow
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w / 2, h + 3), width: w * 0.85, height: 7),
      Paint()..color = Colors.black.withValues(alpha: 0.25),
    );

    final crouching = _state == FighterState.crouch;
    final bodyTop = crouching ? h * 0.45 : h * 0.25;
    final headCy = crouching ? h * 0.37 : h * 0.14;
    final headR = w * 0.18;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.18, bodyTop, w * 0.64, h - bodyTop),
        const Radius.circular(5),
      ),
      Paint()..color = _stateColor,
    );
    canvas.drawCircle(Offset(w / 2, headCy), headR, Paint()..color = headColor);

    if (!crouching) {
      final armPaint = Paint()..color = headColor;
      final armExtend = isAttacking ? w * 0.35 : 0.0;
      if (facingRight) {
        canvas.drawRect(
            Rect.fromLTWH(w * 0.65, h * 0.38, w * 0.22 + armExtend, h * 0.10),
            armPaint);
        canvas.drawRect(
            Rect.fromLTWH(w * 0.10, h * 0.38, w * 0.14, h * 0.10), armPaint);
      } else {
        canvas.drawRect(
            Rect.fromLTWH(
                w * 0.13 - armExtend, h * 0.38, w * 0.22 + armExtend, h * 0.10),
            armPaint);
        canvas.drawRect(
            Rect.fromLTWH(w * 0.76, h * 0.38, w * 0.14, h * 0.10), armPaint);
      }
      final legPaint = Paint()..color = headColor.withValues(alpha: 0.7);
      canvas.drawRect(
          Rect.fromLTWH(w * 0.24, h * 0.72, w * 0.22, h * 0.28), legPaint);
      canvas.drawRect(
          Rect.fromLTWH(w * 0.54, h * 0.72, w * 0.22, h * 0.28), legPaint);
    }

    if (_state == FighterState.special && stateTimer < 0.3) {
      canvas.drawCircle(
        Offset(w / 2, h / 2),
        w * 0.65,
        Paint()
          ..color = Colors.purpleAccent.withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }

    // Direction marker
    final tp = Path();
    if (facingRight) {
      tp.moveTo(w * 0.72, headCy - 3);
      tp.lineTo(w * 0.72, headCy + 3);
      tp.lineTo(w * 0.80, headCy);
    } else {
      tp.moveTo(w * 0.28, headCy - 3);
      tp.lineTo(w * 0.28, headCy + 3);
      tp.lineTo(w * 0.20, headCy);
    }
    tp.close();
    canvas.drawPath(tp, Paint()..color = Colors.white);
  }

  @override
  void renderDebugMode(Canvas canvas) {}
}
