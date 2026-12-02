import 'package:flutter/material.dart';
import 'attendance/attendx_download_contact_section.dart';
import 'attendance/attendx_feature_cards.dart';
import 'attendance/attendx_hero_banner.dart';

/// Auto-responsive promotional tab inside the Admin Panel highlighting
/// Naiyo24's AttendX24 Pro staff attendance & payroll app.
class AdminAttendanceTab extends StatelessWidget {
  final Color cardBg;
  final Color borderColor;
  final Color textColor;
  final Color subtitleColor;
  final bool isDark;

  const AdminAttendanceTab({
    super.key,
    required this.cardBg,
    required this.borderColor,
    required this.textColor,
    required this.subtitleColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final isMobile = w < 640;
        final pad = isMobile ? 14.0 : 26.0;
        final contentW = (w - pad * 2).clamp(260.0, 1440.0);

        return Align(
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(pad),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AttendxHeroBanner(isMobile: isMobile, width: contentW),
                  const SizedBox(height: 26),
                  AttendxFeaturesSection(
                    availableWidth: contentW,
                    cardBg: cardBg,
                    borderColor: borderColor,
                    textColor: textColor,
                    subtitleColor: subtitleColor,
                    isDark: isDark,
                  ),
                  const SizedBox(height: 24),
                  AttendxDownloadContactSection(
                    cardBg: cardBg,
                    borderColor: borderColor,
                    textColor: textColor,
                    subtitleColor: subtitleColor,
                    isDark: isDark,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
