import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../../widgets/app_toast.dart';
import 'attendx_links.dart';
import 'attendx_shared_widgets.dart';

/// Bottom Play Store QR download + Naiyo24 Contact Concierge section.
class AttendxDownloadContactSection extends StatelessWidget {
  final Color cardBg;
  final Color borderColor;
  final Color textColor;
  final Color subtitleColor;
  final bool isDark;

  const AttendxDownloadContactSection({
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
        final isSideBySide = constraints.maxWidth >= 860;
        final cardWidth = isSideBySide ? (constraints.maxWidth - 20) / 2 : constraints.maxWidth;
        final downloadCard = _PlayStoreCard(
          isNarrow: cardWidth < 400,
          cardBg: cardBg,
          borderColor: borderColor,
          textColor: textColor,
          subtitleColor: subtitleColor,
          isDark: isDark,
        );
        const contactCard = _ContactConciergeCard();

        if (isSideBySide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: downloadCard),
              const SizedBox(width: 20),
              const Expanded(child: contactCard),
            ],
          );
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [downloadCard, const SizedBox(height: 16), contactCard],
        );
      },
    );
  }
}

class _PlayStoreCard extends StatelessWidget {
  final bool isNarrow;
  final Color cardBg;
  final Color borderColor;
  final Color textColor;
  final Color subtitleColor;
  final bool isDark;

  const _PlayStoreCard({
    required this.isNarrow,
    required this.cardBg,
    required this.borderColor,
    required this.textColor,
    required this.subtitleColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final qrUrl =
        'https://api.qrserver.com/v1/create-qr-code/?size=220x220&data=${Uri.encodeComponent(AttendxLinks.playStoreUrl)}';

    final qrPanel = Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark ? [const Color(0xFF0F172A), const Color(0xFF1E293B)] : [const Color(0xFFF8FAFC), const Color(0xFFECFDF5)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 108,
            height: 108,
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.network(
                qrUrl,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.qr_code_2_rounded, size: 64, color: Color(0xFF0F172A))),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: const Color(0xFF10B981).withValues(alpha: 0.14), borderRadius: BorderRadius.circular(6)),
            child: const Text('SCAN TO INSTALL', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Color(0xFF059669), letterSpacing: 0.7)),
          ),
        ],
      ),
    );

    final infoCol = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const AttendxLogoBadge(size: 34, padding: 5, radius: 10, showBorder: true),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('GOOGLE PLAY & WEB PORTAL', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w900, color: Color(0xFF10B981), letterSpacing: 0.7)),
                  Text('Get AttendX24 Pro Today', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w900, color: textColor)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Scan the QR code to install the Android app on staff phones, or explore full features online at attendx24.com.',
          style: TextStyle(fontSize: 12.5, color: subtitleColor, height: 1.45),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            AttendxActionButton(
              label: 'Open Play Store',
              icon: Icons.shop_rounded,
              fillColor: const Color(0xFF10B981),
              onPressed: () => AttendxLinks.launchExternal(context, AttendxLinks.playStoreUrl),
            ),
            AttendxActionButton(
              label: 'attendx24.com',
              icon: Icons.language_rounded,
              foregroundColor: const Color(0xFF6366F1),
              borderColor: const Color(0xFF6366F1),
              onPressed: () => AttendxLinks.launchExternal(context, AttendxLinks.attendxWebsiteUrl),
            ),
            AttendxActionButton(
              label: 'Copy Link',
              icon: Icons.copy_rounded,
              foregroundColor: textColor,
              borderColor: borderColor,
              onPressed: () {
                Clipboard.setData(const ClipboardData(text: AttendxLinks.playStoreUrl));
                AppToast.success(context, 'AttendX24 Play Store link copied!');
              },
            ),
          ],
        ),
      ],
    );

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.04), blurRadius: 18, offset: const Offset(0, 6))],
      ),
      child: isNarrow
          ? Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [qrPanel, const SizedBox(height: 16), infoCol])
          : Row(crossAxisAlignment: CrossAxisAlignment.center, children: [qrPanel, const SizedBox(width: 20), Expanded(child: infoCol)]),
    );
  }
}

class _ContactConciergeCard extends StatelessWidget {
  const _ContactConciergeCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF0F172A), Color(0xFF1E1B4B), Color(0xFF312E81)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF6366F1).withValues(alpha: 0.4)),
        boxShadow: [BoxShadow(color: const Color(0xFF312E81).withValues(alpha: 0.28), blurRadius: 22, offset: const Offset(0, 8))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
                ),
                child: const Icon(Icons.support_agent_rounded, color: Color(0xFF34D399), size: 24),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('For More Details, Contact Us', style: TextStyle(fontSize: 17.5, fontWeight: FontWeight.w900, color: Colors.white)),
                    SizedBox(height: 3),
                    Text('Talk to our Naiyo24 specialists for pricing, live demo & outlet onboarding.', style: TextStyle(fontSize: 12, color: Color(0xFFC7D2FE))),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              AttendxActionButton(
                label: 'Chat on WhatsApp',
                icon: Icons.chat_rounded,
                fillColor: const Color(0xFF25D366),
                onPressed: () => AttendxLinks.openWhatsAppDemo(context),
              ),
              AttendxActionButton(
                label: AttendxLinks.salesPhoneDisplay,
                icon: Icons.call_rounded,
                borderColor: Colors.white.withValues(alpha: 0.3),
                onPressed: () => AttendxLinks.launchExternal(context, 'tel:+918100463128'),
              ),
              AttendxActionButton(
                label: AttendxLinks.helplineDisplay,
                icon: Icons.phone_in_talk_rounded,
                borderColor: Colors.white.withValues(alpha: 0.3),
                onPressed: () => AttendxLinks.launchExternal(context, 'tel:+916289171798'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                _siteLink(context, Icons.language_rounded, 'attendx24.com', AttendxLinks.attendxWebsiteUrl, const Color(0xFF34D399)),
                _siteLink(context, Icons.business_rounded, 'www.naiyo24.com', AttendxLinks.naiyoWebsiteUrl, const Color(0xFFC7D2FE)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _siteLink(BuildContext context, IconData icon, String label, String url, Color color) {
    return InkWell(
      onTap: () => AttendxLinks.launchExternal(context, url),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 12)),
        ],
      ),
    );
  }
}
