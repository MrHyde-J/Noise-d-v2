import 'package:flutter/material.dart';

class CRTColors {
  static const bgDeep = Color(0xFF060C03);
  static const bgPanel = Color(0xFF080F04);
  static const bgSurface = Color(0xFF0D1A07);
  static const bgSidebar = Color(0xFF060C03);

  static const green = Color(0xFF39FF14);
  static const greenDim = Color(0xFF1A5C0A);
  static const greenMid = Color(0xFF2A7A10);
  static const greenFaint = Color(0xFF4A7A30);

  static const amber = Color(0xFFFFB000);
  static const amberDim = Color(0xFF7A5000);

  static const red = Color(0xFFFF3333);
  static const border = Color(0xFF1A2A10);
  static const borderBright = Color(0xFF2A4A10);
}

class CRTTheme {
  static ThemeData get theme => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: CRTColors.bgDeep,
        colorScheme: const ColorScheme.dark(
          primary: CRTColors.green,
          secondary: CRTColors.amber,
          surface: CRTColors.bgPanel,
        ),
        fontFamily: 'Courier',
      );
}