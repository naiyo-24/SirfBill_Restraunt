import 'package:flutter/material.dart';
import 'attendx_links.dart';

/// Responsive feature grid + 3-step onboarding banner for AttendX24 Pro.
class AttendxFeaturesSection extends StatelessWidget {
  final double availableWidth;
  final Color cardBg;
  final Color borderColor;
  final Color textColor;
  final Color subtitleColor;
  final bool isDark;

  const AttendxFeaturesSection({
    super.key,
    required this.availableWidth,
    required this.cardBg,
    required this.borderColor,
    required this.textColor,
    required this.subtitleColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final cols = availableWidth >= 1020 ? 3 : (availableWidth >= 600 ? 2 : 1);
    const spacing = 14.0;
    final cardW = (availableWidth - spacing * (cols - 1)) / cols;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.auto_awesome_rounded, color: Color(0xFF10B981), size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Why Restaurants Love AttendX24 Pro', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: textColor)),
                  Text(
                    'Purpose-built tools to simplify daily rosters, prevent time theft, and automate salaries.',
                    style: TextStyle(fontSize: 12.5, color: subtitleColor),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: AttendxLinks.features
              .map((f) => SizedBox(
                    width: cardW,
                    child: AttendxHoverFeatureCard(
                      data: f,
                      cardBg: cardBg,
                      borderColor: borderColor,
                      textColor: textColor,
                      subtitleColor: subtitleColor,
                      isDark: isDark,
                    ),
                  ))
              .toList(),
        ),
        const SizedBox(height: 22),
        _OnboardingStepsStrip(
          availableWidth: availableWidth,
          cardBg: cardBg,
          borderColor: borderColor,
          textColor: textColor,
          subtitleColor: subtitleColor,
          isDark: isDark,
        ),
      ],
    );
  }
}

/// Interactive hoverable feature card highlighting one AttendX24 capability.
class AttendxHoverFeatureCard extends StatefulWidget {
  final AttendxFeatureData data;
  final Color cardBg;
  final Color borderColor;
  final Color textColor;
  final Color subtitleColor;
  final bool isDark;

  const AttendxHoverFeatureCard({
    super.key,
    required this.data,
    required this.cardBg,
    required this.borderColor,
    required this.textColor,
    required this.subtitleColor,
    required this.isDark,
  });

  @override
  State<AttendxHoverFeatureCard> createState() => _AttendxHoverFeatureCardState();
}

class _AttendxHoverFeatureCardState extends State<AttendxHoverFeatureCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final accent = widget.data.accent;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _hovered ? -4 : 0, 0),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: widget.cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _hovered ? accent.withValues(alpha: 0.7) : widget.borderColor,
            width: _hovered ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: (_hovered ? accent : Colors.black).withValues(alpha: _hovered ? 0.14 : (widget.isDark ? 0.18 : 0.03)),
              blurRadius: _hovered ? 20 : 12,
              offset: Offset(0, _hovered ? 8 : 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [accent.withValues(alpha: 0.2), accent.withValues(alpha: 0.08)]),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(widget.data.icon, color: accent, size: 22),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: accent.withValues(alpha: 0.11), borderRadius: BorderRadius.circular(6)),
                  child: Text(widget.data.badge, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: accent, letterSpacing: 0.5)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(widget.data.title, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: widget.textColor)),
            const SizedBox(height: 5),
            Text(widget.data.desc, style: TextStyle(fontSize: 12, color: widget.subtitleColor, height: 1.45)),
          ],
        ),
      ),
    );
  }
}

class _OnboardingStepsStrip extends StatelessWidget {
  final double availableWidth;
  final Color cardBg;
  final Color borderColor;
  final Color textColor;
  final Color subtitleColor;
  final bool isDark;

  const _OnboardingStepsStrip({
    required this.availableWidth,
    required this.cardBg,
    required this.borderColor,
    required this.textColor,
    required this.subtitleColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final cols = availableWidth >= 860 ? 3 : 1;
    const spacing = 14.0;
    final stepW = cols == 1 ? availableWidth : (availableWidth - spacing * 2) / 3;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Go Live Across Your Outlets in 3 Simple Steps', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: textColor)),
          const SizedBox(height: 14),
          Wrap(
            spacing: spacing,
            runSpacing: 12,
            children: AttendxLinks.onboardingSteps.map((s) {
              return SizedBox(
                width: stepW,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                        decoration: BoxDecoration(color: s.accent.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(8)),
                        child: Text(s.stepNumber, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: s.accent)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: textColor)),
                            const SizedBox(height: 3),
                            Text(s.desc, style: TextStyle(fontSize: 11.5, color: subtitleColor, height: 1.4)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
