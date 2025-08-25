import 'package:flutter/cupertino.dart';

/// Safely resolve a (possibly dynamic) Cupertino color for the current context.
Color _resolveCupertino(BuildContext context, Color color) {
  if (color is CupertinoDynamicColor) {
    return CupertinoDynamicColor.resolve(color, context);
  }
  return color;
}

// ---------- Text colors & styles ----------

/// iOS secondary label color (same as the “CCA • $60.00/hr” shade).
Color kSecondaryTextColor(BuildContext context) =>
    _resolveCupertino(context, CupertinoColors.secondaryLabel);

TextStyle kSecondaryTextStyle(
    BuildContext context, {
      double size = 15,
      FontWeight? weight,
    }) =>
    TextStyle(
      color: kSecondaryTextColor(context),
      fontSize: size,
      fontWeight: weight,
    );

TextStyle kSectionLabelStyle(BuildContext context) => TextStyle(
  color: kSecondaryTextColor(context),
  fontSize: 17,
  fontWeight: FontWeight.w600,
);

// ---------- Cards ----------

BoxDecoration kCardDecoration(BuildContext context) => BoxDecoration(
  color: _resolveCupertino(context, CupertinoColors.darkBackgroundGray),
  borderRadius: BorderRadius.circular(16),
);


/// Page background color used across screens.
/// Using a constant to match your dark iOS look.
const kPageBg = CupertinoColors.black;

// If you ever want it to auto-resolve with light/dark mode instead,
// comment the line above and use this getter + call kPageBg(context):
// Color kPageBg(BuildContext context) =>
//     CupertinoDynamicColor.resolve(CupertinoColors.systemBackground, context);
