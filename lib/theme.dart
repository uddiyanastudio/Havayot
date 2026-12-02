import 'dart:ui' as ui;
import 'package:flutter/material.dart';

class C {
  static const bg = Color(0xFFFCF7F3);
  static const ink = Color(0xFF4B4560);
  static const chipSelected = Color(0xFF4D4563);
  static const orange = Color(0xFFFF6B3D);
  static const orangeDark = Color(0xFFE0572F);
  static const peach = Color(0xFFFBE3D8);
  static const disabled = Color(0xFFF6C7B6);
  static const divider = Color(0xFFEAE4E0);
}

/// Text style using the bundled Heebo variable font.
TextStyle ts(double size, {int w = 400, Color color = C.ink, double? height}) {
  return TextStyle(
    fontFamily: 'Heebo',
    fontSize: size,
    color: color,
    height: height,
    fontWeight: FontWeight.values[(w ~/ 100) - 1],
    fontVariations: [ui.FontVariation('wght', w.toDouble())],
  );
}
