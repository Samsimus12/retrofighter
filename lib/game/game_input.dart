class GameInput {
  double joyX = 0; // -1 (left) to 1 (right)
  double joyY = 0; // -1 (up) to 1 (down)

  bool buttonA = false;
  bool buttonB = false;
  bool buttonStart = false;
  bool buttonSelect = false;

  bool _prevA = false;
  bool _prevB = false;

  bool get joystickLeft => joyX < -0.35;
  bool get joystickRight => joyX > 0.35;
  bool get joystickUp => joyY < -0.35;
  bool get joystickDown => joyY > 0.35;

  bool get buttonAPressed => buttonA && !_prevA;
  bool get buttonBPressed => buttonB && !_prevB;
  bool get specialPressed => buttonA && buttonB && (!_prevA || !_prevB);

  void endFrame() {
    _prevA = buttonA;
    _prevB = buttonB;
  }
}
