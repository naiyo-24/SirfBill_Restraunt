import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../../widgets/app_toast.dart';

class AttendxFeatureData {
  final IconData icon;
  final Color accent;
  final String badge;
  final String title;
  final String desc;

  const AttendxFeatureData({
    required this.icon,
    required this.accent,
    required this.badge,
    required this.title,
    required this.desc,
  });
}

class AttendxStepData {
  final String stepNumber;
  final String title;
  final String desc;
  final Color accent;

  const AttendxStepData({
    required this.stepNumber,
    required this.title,
    required this.desc,
    required this.accent,
  });
}

/// Centralized URLs, contact endpoints, and promotional copy for AttendX24 Pro.
class AttendxLinks {
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.attendx24&pcampaignid=web_share';
  static const String attendxWebsiteUrl = 'https://attendx24.com/';
  static const String naiyoWebsiteUrl = 'https://www.naiyo24.com';
  static const String supportWhatsApp = '918100463128';
  static const String salesPhoneDisplay = '+91 81004 63128';
  static const String helplineDisplay = '+91 62891 71798';

  static const List<AttendxFeatureData> features = [
    AttendxFeatureData(
      icon: Icons.face_retouching_natural_rounded,
      accent: Color(0xFF10B981),
      badge: 'ANTI-PROXY',
      title: 'Face & GPS Geo-Fence Check-In',
      desc: 'Staff punch in with live selfie & restaurant GPS verification — zero buddy punching.',
    ),
    AttendxFeatureData(
      icon: Icons.schedule_rounded,
      accent: Color(0xFF6366F1),
      badge: 'SHIFTS',
      title: 'Split-Shift & Roster Scheduling',
      desc: 'Designed for restaurant morning prep, lunch rush, evening snacks & late-night shifts.',
    ),
    AttendxFeatureData(
      icon: Icons.account_balance_wallet_rounded,
      accent: Color(0xFFF59E0B),
      badge: 'PAYROLL',
      title: '1-Click Payroll & Salary Slips',
      desc: 'Auto-calculate monthly payouts, overtime, late deductions, advances & payslips.',
    ),
    AttendxFeatureData(
      icon: Icons.event_available_rounded,
      accent: Color(0xFF0EA5E9),
      badge: 'LEAVE FLOW',
      title: 'Instant Leave & Half-Day Approvals',
      desc: 'Waiters & chefs submit leave requests from their phone; owners approve in seconds.',
    ),
    AttendxFeatureData(
      icon: Icons.store_mall_directory_rounded,
      accent: Color(0xFFEC4899),
      badge: 'MULTI-OUTLET',
      title: 'Multi-Branch Cloud Sync',
      desc: 'Manage attendance, holidays & policies across every outlet from one unified view.',
    ),
    AttendxFeatureData(
      icon: Icons.assessment_rounded,
      accent: Color(0xFF14B8A6),
      badge: 'REPORTS',
      title: 'Smart Reports & Audit Exports',
      desc: 'Download daily, weekly & monthly attendance sheets backed up securely in the cloud.',
    ),
  ];

  static const List<AttendxStepData> onboardingSteps = [
    AttendxStepData(
      stepNumber: '01',
      title: 'Install AttendX24 Pro',
      desc: 'Staff & managers download AttendX24 from Google Play in under 60 seconds.',
      accent: Color(0xFF10B981),
    ),
    AttendxStepData(
      stepNumber: '02',
      title: 'Configure Outlets & Shifts',
      desc: 'Set your restaurant GPS perimeter, dining/kitchen rosters, and leave rules.',
      accent: Color(0xFF6366F1),
    ),
    AttendxStepData(
      stepNumber: '03',
      title: 'Automate Tracking & Payroll',
      desc: 'Eliminate paper registers and export verified salaries with 1 click.',
      accent: Color(0xFFF59E0B),
    ),
  ];

  static Future<void> launchExternal(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      try {
        await launchUrl(uri);
      } catch (e) {
        if (context.mounted) AppToast.error(context, 'Unable to open link: $e');
      }
    }
  }

  static Future<void> openWhatsAppDemo(BuildContext context) async {
    const msg =
        'Hello Naiyo24 Team, I saw AttendX24 Pro in SirfBill Restaurant Admin Panel and would like more details, pricing & setup for my restaurant staff.';
    final encoded = Uri.encodeComponent(msg);
    final nativeUri = Uri.parse('whatsapp://send?phone=$supportWhatsApp&text=$encoded');
    final webUri = Uri.parse('https://wa.me/$supportWhatsApp?text=$encoded');

    try {
      if (await launchUrl(nativeUri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {}
    if (context.mounted) await launchExternal(context, webUri.toString());
  }
}
