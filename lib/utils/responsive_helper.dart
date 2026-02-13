import 'package:flutter/material.dart';

class ResponsiveHelper {
  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < 600;

  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= 600 &&
      MediaQuery.of(context).size.width < 1200;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= 1200;

  static double getScreenWidth(BuildContext context) =>
      MediaQuery.of(context).size.width;

  static double getScreenHeight(BuildContext context) =>
      MediaQuery.of(context).size.height;

  static double getAdaptiveWidth(BuildContext context, double width) {
    return (width / 375) * getScreenWidth(context);
  }

  static double getAdaptiveHeight(BuildContext context, double height) {
    return (height / 812) * getScreenHeight(context);
  }

  static EdgeInsets getAdaptivePadding(
    BuildContext context, {
    double horizontal = 16,
    double vertical = 16,
  }) {
    return EdgeInsets.symmetric(
      horizontal: getAdaptiveWidth(context, horizontal),
      vertical: getAdaptiveHeight(context, vertical),
    );
  }

  static double getAdaptiveFontSize(BuildContext context, double fontSize) {
    return (fontSize / 375) * getScreenWidth(context);
  }
}
