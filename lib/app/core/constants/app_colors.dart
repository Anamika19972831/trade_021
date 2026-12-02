import 'package:flutter/material.dart';

class AppColors {
  static const bg = Color(0xFF0E1320);
  static const surface = Color(0xFF161C2E);
  static const surfaceHigh = Color(0xFF212A45);
  static const text = Color(0xFFE8ECF6);
  static const muted = Color(0xFF8A93AD);
  static const accent = Color(0xFF7C9CFF);
  static const gain = Color(0xFF2ECC8F);
  static const loss = Color(0xFFFF5C6C);

  static Color forDelta(num v) => v > 0 ? gain : (v < 0 ? loss : muted);
}
