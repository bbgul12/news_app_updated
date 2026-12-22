import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

abstract final class AppText {
  static TextStyle _serif(double size, double height, FontWeight w) =>
      GoogleFonts.sourceSerif4(
        fontSize: size,
        height: height / size,
        fontWeight: w,
        color: AppColors.ink,
        letterSpacing: -0.2,
      );

  static TextStyle _sans(double size, double height, FontWeight w,
          [Color color = AppColors.ink]) =>
      GoogleFonts.inter(
        fontSize: size,
        height: height / size,
        fontWeight: w,
        color: color,
      );

  static TextStyle get display => _serif(32, 38, FontWeight.w700);

  static TextStyle get title => _serif(24, 30, FontWeight.w700);

  static TextStyle get headline => _serif(18, 24, FontWeight.w700);

  static TextStyle get headlineSmall => _serif(16, 21, FontWeight.w700);

  static TextStyle get body => _sans(16, 24, FontWeight.w400);

  static TextStyle get secondary =>
      _sans(14, 20, FontWeight.w400, AppColors.secondary);

  static TextStyle get caption =>
      _sans(12, 16, FontWeight.w400, AppColors.secondary);

  static TextStyle get label => _sans(11, 16, FontWeight.w700, AppColors.accent)
      .copyWith(letterSpacing: 0.4);

  static TextStyle get button => _sans(15, 20, FontWeight.w600);
  static TextStyle get fieldLabel => _sans(13, 18, FontWeight.w600);
}
