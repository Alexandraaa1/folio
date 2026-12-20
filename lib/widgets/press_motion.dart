import 'package:flutter/material.dart';

/// Оставляет обработку кликов, фокуса и клавиатуры самой кнопке.
class PressMotion extends StatefulWidget {
  const PressMotion(this.child, {super.key});
  final Widget child;

  @override
  State<PressMotion> createState() => _PressMotionState();
}

class _PressMotionState extends State<PressMotion> {
  bool pressed = false;
  bool hovered = false;

  void press(bool value) {
    if (pressed != value) setState(() => pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return MouseRegion(
      onEnter: (_) => setState(() => hovered = true),
      onExit: (_) => setState(() {
        pressed = false;
        hovered = false;
      }),
      child: Listener(
        onPointerDown: (_) => press(true),
        onPointerCancel: (_) => press(false),
        onPointerUp: (_) => press(false),
        child: AnimatedScale(
          scale: reduce ? 1.0 : pressed ? 0.965 : hovered ? 1.015 : 1.0,
          duration: reduce ? Duration.zero : Duration(milliseconds: pressed ? 90 : 210),
          curve: Curves.easeOutCubic,
          child: widget.child,
        ),
      ),
    );
  }
}
