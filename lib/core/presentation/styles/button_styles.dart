import 'package:flutter/material.dart';

/// Corner radius and height of every button of the app.
const double buttonBorderRadius = 12;
const double buttonHeight = 42;

/// The buttons of the theme. A disabled button with a background is a solid
/// grey instead of a translucent one.
({
  FilledButtonThemeData filled,
  ElevatedButtonThemeData elevated,
  OutlinedButtonThemeData outlined,
  TextButtonThemeData text,
})
buttonThemes({required bool isDark}) {
  final shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(buttonBorderRadius),
  );
  const minimumSize = Size(64, buttonHeight);
  final disabledBackground = isDark ? Colors.grey[800] : Colors.grey[200];
  final disabledForeground = isDark ? Colors.grey[500] : Colors.grey;

  return (
    filled: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: shape,
        minimumSize: minimumSize,
        disabledBackgroundColor: disabledBackground,
        disabledForegroundColor: disabledForeground,
      ),
    ),
    elevated: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        shape: shape,
        minimumSize: minimumSize,
        disabledBackgroundColor: disabledBackground,
        disabledForegroundColor: disabledForeground,
      ),
    ),
    outlined: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(shape: shape, minimumSize: minimumSize),
    ),
    text: TextButtonThemeData(
      style: TextButton.styleFrom(shape: shape, minimumSize: minimumSize),
    ),
  );
}
