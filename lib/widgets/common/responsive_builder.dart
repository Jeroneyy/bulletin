import 'package:flutter/material.dart';
import '../../config/constants.dart';

class ResponsiveBuilder extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget desktop;

  const ResponsiveBuilder({super.key, required this.mobile, this.tablet, required this.desktop});

  static bool isMobile(BuildContext context) => MediaQuery.of(context).size.width < AppConstants.mobileBreakpoint;
  static bool isTablet(BuildContext context) => MediaQuery.of(context).size.width >= AppConstants.mobileBreakpoint && MediaQuery.of(context).size.width < AppConstants.tabletBreakpoint;
  static bool isDesktop(BuildContext context) => MediaQuery.of(context).size.width >= AppConstants.tabletBreakpoint;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= AppConstants.tabletBreakpoint) return desktop;
    if (width >= AppConstants.mobileBreakpoint) return tablet ?? desktop;
    return mobile;
  }
}
