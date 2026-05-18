import 'package:flutter/material.dart';
import '../../game/game_input.dart';
import 'joystick_widget.dart';
import 'nes_button.dart';

class NesControllerWidget extends StatelessWidget {
  final GameInput input;
  final VoidCallback? onStart;
  final VoidCallback? onSelect;

  const NesControllerWidget({
    super.key,
    required this.input,
    this.onStart,
    this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final h = constraints.maxHeight;
        final w = constraints.maxWidth;
        return Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
            color: const Color(0xFFBDBDBD), // NES grey
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(12),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 8,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Center dark panel
              Positioned(
                left: w * 0.24,
                right: w * 0.24,
                top: h * 0.08,
                bottom: h * 0.08,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
              // Full layout row
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: w * 0.04,
                  vertical: h * 0.06,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // ── Left: Joystick ──
                    _LeftPanel(input: input, h: h),
                    const Spacer(),
                    // ── Center: Select + Start ──
                    _CenterPanel(onStart: onStart, onSelect: onSelect, input: input, h: h),
                    const Spacer(),
                    // ── Right: B + A ──
                    _RightPanel(input: input, h: h),
                  ],
                ),
              ),
              // Red LED dots (decorative)
              Positioned(
                left: w * 0.21,
                top: h * 0.35,
                child: _Led(),
              ),
              Positioned(
                right: w * 0.21,
                top: h * 0.35,
                child: _Led(),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LeftPanel extends StatelessWidget {
  final GameInput input;
  final double h;
  const _LeftPanel({required this.input, required this.h});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xFF111111),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF333333), width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.6),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: JoystickWidget(input: input, size: h * 0.72),
        ),
      ],
    );
  }
}

class _CenterPanel extends StatelessWidget {
  final VoidCallback? onStart;
  final VoidCallback? onSelect;
  final GameInput input;
  final double h;

  const _CenterPanel({
    required this.onStart,
    required this.onSelect,
    required this.input,
    required this.h,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            NesButton(
              label: 'SELECT',
              color: const Color(0xFF757575),
              style: NesButtonStyle.oval,
              size: h * 0.28,
              onChanged: (v) => input.buttonSelect = v,
              onPressed: onSelect,
            ),
            SizedBox(width: h * 0.08),
            NesButton(
              label: 'START',
              color: const Color(0xFF757575),
              style: NesButtonStyle.oval,
              size: h * 0.28,
              onChanged: (v) => input.buttonStart = v,
              onPressed: onStart,
            ),
          ],
        ),
      ],
    );
  }
}

class _RightPanel extends StatelessWidget {
  final GameInput input;
  final double h;
  const _RightPanel({required this.input, required this.h});

  @override
  Widget build(BuildContext context) {
    final btnSize = h * 0.64;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            Column(
              children: [
                const SizedBox(height: 16),
                NesButton(
                  label: 'B',
                  color: const Color(0xFFCC1A1A),
                  size: btnSize,
                  onChanged: (v) => input.buttonB = v,
                ),
              ],
            ),
            SizedBox(width: h * 0.1),
            NesButton(
              label: 'A',
              color: const Color(0xFFCC1A1A),
              size: btnSize,
              onChanged: (v) => input.buttonA = v,
            ),
          ],
        ),
      ],
    );
  }
}

class _Led extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: 6,
      decoration: const BoxDecoration(
        color: Color(0xFFE53935),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Color(0xFFE53935),
            blurRadius: 4,
            spreadRadius: 1,
          ),
        ],
      ),
    );
  }
}
