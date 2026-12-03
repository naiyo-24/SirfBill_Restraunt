import 'package:flutter/material.dart';

enum ResponsiveType { mobile, tablet, desktop }

/// Centralized responsive breakpoints, viewport sizing, and adaptive typography/spacing helpers.
class Responsive extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget desktop;

  const Responsive({
    super.key,
    required this.mobile,
    this.tablet,
    required this.desktop,
  });

  static double width(BuildContext context) =>
      MediaQuery.sizeOf(context).width;

  static double height(BuildContext context) =>
      MediaQuery.sizeOf(context).height;

  static bool isSmallPhone(BuildContext context) => width(context) < 360;

  static bool isNarrowMobile(BuildContext context) => width(context) < 500;

  static bool isMobile(BuildContext context) => width(context) < 850;

  static bool isTablet(BuildContext context) =>
      width(context) >= 850 && width(context) < 1100;

  static bool isDesktop(BuildContext context) => width(context) >= 1100;

  static double scale(BuildContext context) {
    final screenWidth = width(context);
    return (screenWidth / 390).clamp(0.85, 1.15);
  }

  static double fontSize(BuildContext context, double size) =>
      size * scale(context);

  static double spacing(BuildContext context, double size) =>
      size * scale(context);

  static ResponsiveType getType(BuildContext context) {
    final w = width(context);
    if (w >= 1100) return ResponsiveType.desktop;
    if (w >= 850) return ResponsiveType.tablet;
    return ResponsiveType.mobile;
  }

  @override
  Widget build(BuildContext context) {
    final w = width(context);
    if (w >= 1100) {
      return desktop;
    } else if (w >= 850 && tablet != null) {
      return tablet!;
    } else {
      return mobile;
    }
  }
}

class ResponsiveSplitView extends StatelessWidget {
  final Widget leftPane;
  final Widget rightPane;
  final int leftFlex;
  final int rightFlex;
  final bool showRightPane;

  const ResponsiveSplitView({
    super.key,
    required this.leftPane,
    required this.rightPane,
    this.leftFlex = 1,
    this.rightFlex = 1,
    this.showRightPane = true,
  });

  @override
  Widget build(BuildContext context) {
    final isWide =
        Responsive.isDesktop(context) || Responsive.isTablet(context);

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: leftFlex, child: leftPane),
          if (showRightPane) const SizedBox(width: 24),
          if (showRightPane) Expanded(flex: rightFlex, child: rightPane),
        ],
      );
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          leftPane,
          if (showRightPane) const SizedBox(height: 24),
          if (showRightPane) rightPane,
        ],
      ),
    );
  }
}
