import 'package:flutter/material.dart';

/// Global responsive wrapper applied at [MaterialApp.router] root.
/// Clamps extreme OS font-scaling multipliers while letting Flutter's
/// responsive layouts adapt naturally to each device's logical dimensions.
class AppZoomWrapper extends StatelessWidget {
  final Widget child;
  const AppZoomWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);

    return MediaQuery(
      data: mediaQuery.copyWith(
        textScaler: mediaQuery.textScaler.clamp(
          minScaleFactor: 1.0,
          maxScaleFactor: 1.2,
        ),
      ),
      child: child,
    );
  }
}
