import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

enum CustomerFeedbackType {
  error,
  success,
  info,
}

class CustomerFeedbackDialog extends StatelessWidget {
  final CustomerFeedbackType type;
  final String title;
  final String message;
  final String? buttonText;
  final VoidCallback? onConfirm;

  const CustomerFeedbackDialog({
    super.key,
    required this.type,
    required this.title,
    required this.message,
    this.buttonText,
    this.onConfirm,
  });

  /// Extracts a clean, human-readable message instead of raw stack traces or JSON
  static String parseErrorMessage(dynamic error, {String defaultMessage = 'Something went wrong. Please try again.'}) {
    if (error == null) return defaultMessage;

    if (error is DioException) {
      final res = error.response;
      if (res != null) {
        final data = res.data;
        if (data is Map) {
          final detail = data['detail'] ?? data['message'] ?? data['error'];
          if (detail != null) {
            final str = detail.toString().trim();
            if (str.isNotEmpty && !str.startsWith('{') && !str.startsWith('<html')) {
              return str;
            }
          }
        } else if (data is String) {
          final trimmed = data.trim();
          if (trimmed.isNotEmpty && !trimmed.startsWith('{') && !trimmed.startsWith('<html') && trimmed.length < 200) {
            return trimmed;
          }
        }

        if (res.statusCode == 404) return 'The requested table or menu could not be found. Please contact restaurant staff.';
        if (res.statusCode == 400) return 'Unable to process order with provided details. Please check your items and try again.';
        if (res.statusCode == 402) return 'Online ordering is temporarily paused for this restaurant. Please call your server.';
        if (res.statusCode == 500) return 'Restaurant server is currently busy. Please inform your waiter or try again in a moment.';
      }

      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout) {
        return 'Connection timed out. Please check your internet connection and try again.';
      }
      if (error.type == DioExceptionType.connectionError) {
        return 'No internet connection detected. Please connect to WiFi or mobile data and try again.';
      }
    }

    final raw = error.toString().trim();
    if (raw.contains('SocketException') || raw.contains('Network is unreachable') || raw.contains('Failed host lookup')) {
      return 'Network connection issue. Please check your internet and try again.';
    }
    if (raw.startsWith('Exception: ')) {
      final sub = raw.replaceFirst('Exception: ', '').trim();
      if (sub.isNotEmpty && !sub.contains('Instance of')) return sub;
    }

    return defaultMessage;
  }

  /// Displays error alert modal
  static Future<void> showError(
    BuildContext context, {
    String title = 'Unable to Place Order',
    dynamic error,
    String? message,
    String buttonText = 'Got It',
    VoidCallback? onConfirm,
  }) {
    final cleanMsg = message ?? parseErrorMessage(error);
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => CustomerFeedbackDialog(
        type: CustomerFeedbackType.error,
        title: title,
        message: cleanMsg,
        buttonText: buttonText,
        onConfirm: () {
          Navigator.of(ctx).pop();
          if (onConfirm != null) onConfirm();
        },
      ),
    );
  }

  /// Displays success alert modal
  static Future<void> showSuccess(
    BuildContext context, {
    String title = 'Order Placed Successfully',
    required String message,
    String buttonText = 'Continue',
    VoidCallback? onConfirm,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => CustomerFeedbackDialog(
        type: CustomerFeedbackType.success,
        title: title,
        message: message,
        buttonText: buttonText,
        onConfirm: () {
          Navigator.of(ctx).pop();
          if (onConfirm != null) onConfirm();
        },
      ),
    );
  }

  /// Displays info alert modal
  static Future<void> showInfo(
    BuildContext context, {
    required String title,
    required String message,
    String buttonText = 'OK',
    VoidCallback? onConfirm,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => CustomerFeedbackDialog(
        type: CustomerFeedbackType.info,
        title: title,
        message: message,
        buttonText: buttonText,
        onConfirm: () {
          Navigator.of(ctx).pop();
          if (onConfirm != null) onConfirm();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Color primaryColor;
    Color iconBgColor;
    IconData iconData;

    switch (type) {
      case CustomerFeedbackType.error:
        primaryColor = const Color(0xFFEF4444);
        iconBgColor = const Color(0xFFFEE2E2);
        iconData = Icons.error_outline_rounded;
        break;
      case CustomerFeedbackType.success:
        primaryColor = const Color(0xFF10B981);
        iconBgColor = const Color(0xFFD1FAE5);
        iconData = Icons.check_circle_outline_rounded;
        break;
      case CustomerFeedbackType.info:
        primaryColor = const Color(0xFF3B82F6);
        iconBgColor = const Color(0xFFDBEAFE);
        iconData = Icons.info_outline_rounded;
        break;
    }

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      elevation: 16,
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(iconData, size: 36, color: primaryColor),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: Color(0xFF64748B),
                  height: 1.45,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: onConfirm ?? () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(
                    buttonText ?? (type == CustomerFeedbackType.error ? 'Try Again' : 'OK'),
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
