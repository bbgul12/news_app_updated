import 'package:flutter/material.dart';

abstract final class AppColors {
  static const background = Color(0xFFF4F5F7);
  static const surface = Color(0xFFFFFFFF);
  static const ink = Color(0xFF0E1116);
  static const secondary = Color(0xFF5B6370);
  static const divider = Color(0xFFE3E6EA);
  static const accent = Color(0xFFC8102E);
  static const error = Color(0xFFB42318);
  static const success = Color(0xFF067647);

  static const muted = Color(0xFF9AA1AC);
  static const skeleton = Color(0xFFE9EBEF);

  static const photoScrim = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x00000000), Color(0x330E1116), Color(0xCC0E1116)],
    stops: [0.35, 0.6, 1],
  );
}

abstract final class Gap {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;
  static const xxxl = 32.0;
}

abstract final class Radii {
  static const card = 16.0;
  static const hero = 20.0;
  static const button = 12.0;
  static const pill = 999.0;
}
