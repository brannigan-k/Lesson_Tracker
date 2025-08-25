import 'package:flutter/widgets.dart';

/// Lifts & animates its child above the iOS keyboard.
/// Use this around *any* bottom sheet / popup with text fields.
class KeyboardAvoider extends StatelessWidget {
  final Widget child;
  const KeyboardAvoider({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return AnimatedPadding(
      padding: EdgeInsets.only(bottom: bottomInset),
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      child: child,
    );
  }
}
