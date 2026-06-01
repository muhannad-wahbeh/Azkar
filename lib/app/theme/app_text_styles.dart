import 'package:flutter/material.dart';

class AppTextStyles {
  const AppTextStyles._();

  static TextStyle arabicDisplay(BuildContext context, {double scale = 1}) {
    return TextStyle(
      fontFamily: 'Amiri',
      fontSize: 28 * scale,
      fontWeight: FontWeight.w700,
      height: 2.05,
      color: Theme.of(context).colorScheme.onSurface,
    );
  }

  static TextStyle arabicBody(BuildContext context, {double scale = 1}) {
    return TextStyle(
      fontFamily: 'Amiri',
      fontSize: 22 * scale,
      fontWeight: FontWeight.w400,
      height: 2,
      color: Theme.of(context).colorScheme.onSurface,
    );
  }

  static TextStyle uiLabel(BuildContext context, {Color? color}) {
    return TextStyle(
      fontFamily: 'Cairo',
      fontSize: 14,
      fontWeight: FontWeight.w700,
      color: color ?? Theme.of(context).colorScheme.onSurface,
    );
  }

  static TextStyle categoryTitle(BuildContext context) {
    return TextStyle(
      fontFamily: 'Cairo',
      fontSize: 16,
      fontWeight: FontWeight.w800,
      height: 1.35,
      color: Theme.of(context).colorScheme.onSurface,
    );
  }
}
