import 'package:flutter/material.dart';

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double touchTarget = 48;
  static const double radius = 12;

  /// Buttons and text fields.
  static const double controlRadius = 14;
  static const double cardRadius = 16;
  static const double dialogRadius = 24;
  static const double contentMaxWidth = 600;

  static EdgeInsets pagePadding(double width) => EdgeInsets.all(
        width < 360 ? md : (width < 600 ? lg : xl),
      );
}
