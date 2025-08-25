import 'package:flutter/cupertino.dart';

class KeyboardSafePopup extends StatelessWidget {
  final Widget child;
  const KeyboardSafePopup({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    // Amount of screen covered by the keyboard
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      top: false,
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(bottom: bottomInset),
        child: CupertinoPopupSurface(
          isSurfacePainted: true,
          child: child,
        ),
      ),
    );
  }
}
