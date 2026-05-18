import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../game_input.dart';
import 'fighter_base.dart';

class PlayerFighter extends FighterBase {
  final GameInput input;

  PlayerFighter({
    required this.input,
    required Vector2 position,
    required Vector2 size,
  }) : super(position: position, size: size);

  @override
  Color get bodyColor => const Color(0xFF1565C0);

  @override
  Color get headColor => const Color(0xFFFFD54F);

  @override
  String get fighterName => 'NINJA';

  @override
  String get spriteFolderName => 'ninja';

  @override
  bool get defaultFacingRight => true; // sprite was generated facing right

  @override
  void update(double dt) {
    if (isControllable) _processInput();
    super.update(dt);
    input.endFrame();
  }

  void _processInput() {
    // Special move (A+B simultaneously)
    if (input.specialPressed && canAttack) {
      doSpecial();
      return;
    }

    // Punch
    if (input.buttonAPressed && canAttack) {
      doPunch();
      return;
    }

    // Kick
    if (input.buttonBPressed && canAttack) {
      doKick();
      return;
    }

    // Jump
    if (input.joystickUp && isGrounded && canMove) {
      final hVel = input.joystickRight
          ? FighterBase.walkSpeed * 0.7
          : input.joystickLeft
              ? -FighterBase.walkSpeed * 0.7
              : 0.0;
      doJump(horizontalVel: hVel);
      return;
    }

    if (!isGrounded) return; // airborne — no more ground controls

    // Block: hold backward direction
    final holdingBack = (facingRight && input.joystickLeft) ||
        (!facingRight && input.joystickRight);
    if (holdingBack) {
      doBlock();
      return;
    }

    // Crouch
    if (input.joystickDown) {
      doCrouch();
      return;
    }

    // Walk
    if (input.joystickRight) {
      if (facingRight) {
        walkForward();
      } else {
        walkBackward();
      }
      return;
    }
    if (input.joystickLeft) {
      if (facingRight) {
        walkBackward();
      } else {
        walkForward();
      }
      return;
    }

    // Idle
    if (currentState == FighterState.walkForward ||
        currentState == FighterState.walkBackward ||
        currentState == FighterState.block ||
        currentState == FighterState.crouch) {
      idle();
    }
  }
}
