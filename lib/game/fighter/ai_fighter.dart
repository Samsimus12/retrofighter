import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'fighter_base.dart';

class AIFighter extends FighterBase {
  final _rand = Random();
  double _decisionTimer = 0;
  double _decisionInterval = 0.45;
  double _aggressionBias = 0; // increases as AI health drops

  AIFighter({
    required Vector2 position,
    required Vector2 size,
  }) : super(position: position, size: size);

  @override
  Color get bodyColor => const Color(0xFFB71C1C);

  @override
  String get spriteFolderName => 'cyber_samurai';

  @override
  bool get defaultFacingRight => false; // sprite was generated facing left

  @override
  Color get headColor => const Color(0xFF90A4AE); // metallic grey

  @override
  String get fighterName => 'CYBER';

  @override
  void update(double dt) {
    if (isControllable && opponent != null) {
      _decisionTimer += dt;
      if (_decisionTimer >= _decisionInterval) {
        _decisionTimer = 0;
        _makeDecision();
      }
    }
    super.update(dt);
  }

  void _makeDecision() {
    if (opponent == null) return;
    final dist = (opponent!.x - x).abs();
    final hpFraction = health / FighterBase.maxHealth;
    _aggressionBias = (1.0 - hpFraction) * 0.35;

    // Recalculate decision interval — lower HP = faster reactions
    _decisionInterval = (0.45 - _aggressionBias * 0.8).clamp(0.18, 0.55);

    // Chance to block incoming attack
    if (opponent!.isInActiveAttackFrames && _rand.nextDouble() < 0.45) {
      doBlock();
      return;
    }

    if (dist > 130) {
      _approachPlayer();
    } else if (dist > 55) {
      _midRangeLogic(dist);
    } else {
      _closeRangeLogic();
    }
  }

  void _approachPlayer() {
    final r = _rand.nextDouble();
    if (r < 0.75 + _aggressionBias) {
      _moveTowardPlayer();
    } else {
      idle();
    }
  }

  void _midRangeLogic(double dist) {
    final r = _rand.nextDouble() + _aggressionBias;
    if (r < 0.3) {
      doKick();
    } else if (r < 0.5) {
      doPunch();
    } else if (r < 0.65) {
      _moveTowardPlayer();
    } else {
      doBlock();
    }
  }

  void _closeRangeLogic() {
    final r = _rand.nextDouble() + _aggressionBias;
    if (r < 0.25) {
      doSpecial();
    } else if (r < 0.50) {
      doPunch();
    } else if (r < 0.70) {
      doKick();
    } else {
      doBlock();
    }
  }

  void _moveTowardPlayer() {
    walkForward();
  }
}
