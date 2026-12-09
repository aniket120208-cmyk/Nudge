import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';

Widget applyTheme(BuildContext context, Widget? child) {
  final brightness = Theme.of(context).brightness;
  AppColors.apply(brightness);
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness:
          brightness == Brightness.dark ? Brightness.light : Brightness.dark,
      statusBarBrightness:
          brightness == Brightness.dark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: AppColors.background,
      systemNavigationBarIconBrightness:
          brightness == Brightness.dark ? Brightness.light : Brightness.dark,
    ),
  );
  return child ?? const SizedBox.shrink();
}
