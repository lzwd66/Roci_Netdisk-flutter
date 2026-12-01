import 'package:flutter/material.dart';

class AppStyles {
  const AppStyles._();

  /// 亮
  static const seed = Color(0xFF325799);

  /// 暗
  static const darkAppBar = Color(0xFF1B2E4A);

  /// 亮：副标题
  static const _lightSubtitle = Color(0x99325799);

  /// 暗：副标题
  static const _darkSubtitle = Color(0xFF5F7EAD);

  static TextStyle listSubtitle(BuildContext context, {Color? color}) {
    final defaultColor = Theme.brightnessOf(context) == Brightness.dark
        ? _darkSubtitle
        : _lightSubtitle;
    return TextStyle(color: color ?? defaultColor, height: 1.2);
  }
}
