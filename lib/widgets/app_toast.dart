import 'dart:async';
import 'package:flutter/material.dart';

enum AppNotificationType {
  success,
  error,
  info,
  warning,
}

class AppToast {
  static OverlayEntry? _activeToastEntry;
  static Timer? _toastTimer;

  static void show(
    BuildContext context,
    String message, {
    AppNotificationType type = AppNotificationType.info,
    Duration duration = const Duration(seconds: 2),
    String? title,
  }) {
    final overlayState = Overlay.maybeOf(context, rootOverlay: true);
    if (overlayState == null) return;

    _toastTimer?.cancel();
    _activeToastEntry?.remove();
    _activeToastEntry = null;

    Color bgColor;
    Color borderColor;
    Color iconColor;
    IconData iconData;

    switch (type) {
      case AppNotificationType.success:
        bgColor = const Color(0xFF064E3B);
        borderColor = const Color(0xFF10B981);
        iconColor = const Color(0xFF34D399);
        iconData = Icons.check_circle_rounded;
        break;
      case AppNotificationType.error:
        bgColor = const Color(0xFF7F1D1D);
        borderColor = const Color(0xFFEF4444);
        iconColor = const Color(0xFFF87171);
        iconData = Icons.error_rounded;
        break;
      case AppNotificationType.warning:
        bgColor = const Color(0xFF78350F);
        borderColor = const Color(0xFFF59E0B);
        iconColor = const Color(0xFFFBBF24);
        iconData = Icons.warning_rounded;
        break;
      case AppNotificationType.info:
        bgColor = const Color(0xFF0F172A);
        borderColor = const Color(0xFF3B82F6);
        iconColor = const Color(0xFF60A5FA);
        iconData = Icons.info_rounded;
        break;
    }

    final entry = OverlayEntry(
      builder: (ctx) => _CenterToastWidget(
        message: message,
        title: title,
        bgColor: bgColor,
        borderColor: borderColor,
        iconColor: iconColor,
        iconData: iconData,
      ),
    );

    _activeToastEntry = entry;
    overlayState.insert(entry);

    _toastTimer = Timer(duration, () {
      if (_activeToastEntry == entry) {
        _activeToastEntry?.remove();
        _activeToastEntry = null;
      }
    });
  }

  static void success(BuildContext context, String message, {String? title}) =>
      show(context, message, type: AppNotificationType.success, title: title);

  static void error(BuildContext context, String message, {String? title}) =>
      show(context, message, type: AppNotificationType.error, title: title);

  static void info(BuildContext context, String message, {String? title}) =>
      show(context, message, type: AppNotificationType.info, title: title);

  static void warning(BuildContext context, String message, {String? title}) =>
      show(context, message, type: AppNotificationType.warning, title: title);
}

class _CenterToastWidget extends StatefulWidget {
  final String message;
  final String? title;
  final Color bgColor;
  final Color borderColor;
  final Color iconColor;
  final IconData iconData;

  const _CenterToastWidget({
    required this.message,
    this.title,
    required this.bgColor,
    required this.borderColor,
    required this.iconColor,
    required this.iconData,
  });

  @override
  State<_CenterToastWidget> createState() => _CenterToastWidgetState();
}

class _CenterToastWidgetState extends State<_CenterToastWidget> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _scaleAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);
    _opacityAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Material(
        color: Colors.transparent,
        child: Center(
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: FadeTransition(
              opacity: _opacityAnimation,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 420, minWidth: 260),
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: widget.bgColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: widget.borderColor.withValues(alpha: 0.8), width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.45),
                      blurRadius: 28,
                      spreadRadius: 2,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: widget.borderColor.withValues(alpha: 0.22),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(widget.iconData, color: widget.iconColor, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Flexible(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (widget.title != null && widget.title!.isNotEmpty) ...[
                            Text(
                              widget.title!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.2,
                              ),
                            ),
                            const SizedBox(height: 2),
                          ],
                          Text(
                            widget.message,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
