import 'package:flutter/material.dart';
import 'attendx_links.dart';
import 'attendx_shared_widgets.dart';

/// Top promotional hero banner with AttendX24 spotlight branding & CTAs.
class AttendxHeroBanner extends StatelessWidget {
  final bool isMobile;
  final double width;

  const AttendxHeroBanner({super.key, required this.isMobile, required this.width});

  @override
  Widget build(BuildContext context) {
    final isWide = width >= 900;

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0B1120), Color(0xFF1E1B4B), Color(0xFF064E3B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.28),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            _glowCircle(const Color(0xFF10B981), 240, right: -40, top: -50),
            _glowCircle(const Color(0xFF6366F1), 200, left: -40, bottom: -60),
            Padding(
              padding: EdgeInsets.all(isMobile ? 20 : 30),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(flex: 7, child: _HeroCopyColumn(isMobile: isMobile)),
                        const SizedBox(width: 28),
                        const Expanded(flex: 4, child: _HeroSpotlightCard()),
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _HeroCopyColumn(isMobile: isMobile),
                        const SizedBox(height: 20),
                        const _HeroSpotlightCard(),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _glowCircle(Color color, double size, {double? left, double? right, double? top, double? bottom}) {
    return Positioned(
      left: left,
      right: right,
      top: top,
      bottom: bottom,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color.withValues(alpha: 0.26), color.withValues(alpha: 0.0)]),
        ),
      ),
    );
  }
}

class _HeroCopyColumn extends StatelessWidget {
  final bool isMobile;

  const _HeroCopyColumn({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            AttendxPillBadge(text: 'NAIYO24 SUITE', color: Color(0xFF10B981)),
            AttendxPillBadge(text: 'ATTENDX24 PRO', color: Color(0xFF818CF8), textColor: Color(0xFFE0E7FF)),
            AttendxPillBadge(text: 'HOSPITALITY WORKFORCE', color: Color(0xFFF59E0B)),
          ],
        ),
        const SizedBox(height: 16),
        RichText(
          text: TextSpan(
            style: TextStyle(
              fontSize: isMobile ? 22 : 30,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -0.6,
              height: 1.18,
            ),
            children: const [
              TextSpan(text: 'Smart Staff Attendance & Payroll with '),
              TextSpan(text: 'AttendX24 Pro', style: TextStyle(color: Color(0xFF34D399))),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Built by Naiyo24 Private Limited for restaurants, cloud kitchens & multi-outlet teams. Track captains, waiters, chefs & billing staff with AI Face + GPS check-in, split-shift rosters, and automated salary calculation.',
          style: TextStyle(fontSize: 13.5, color: Color(0xFFCBD5E1), height: 1.55),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          children: [
            AttendxActionButton(
              label: 'Get AttendX24 on Google Play',
              icon: Icons.android_rounded,
              fillColor: const Color(0xFF10B981),
              onPressed: () => AttendxLinks.launchExternal(context, AttendxLinks.playStoreUrl),
            ),
            AttendxActionButton(
              label: 'Visit attendx24.com',
              icon: Icons.language_rounded,
              borderColor: Colors.white.withValues(alpha: 0.4),
              onPressed: () => AttendxLinks.launchExternal(context, AttendxLinks.attendxWebsiteUrl),
            ),
            AttendxActionButton(
              label: 'Contact Us for Details',
              icon: Icons.chat_bubble_outline_rounded,
              foregroundColor: const Color(0xFF34D399),
              borderColor: const Color(0xFF34D399),
              onPressed: () => AttendxLinks.openWhatsAppDemo(context),
            ),
          ],
        ),
      ],
    );
  }
}

class _HeroSpotlightCard extends StatelessWidget {
  const _HeroSpotlightCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Row(
            children: [
              AttendxLogoBadge(size: 62, padding: 9, radius: 16, glowColor: Color(0xFF10B981)),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('AttendX24 Pro', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white)),
                    SizedBox(height: 2),
                    Text('By Naiyo24 Private Limited', style: TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8))),
                    SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(Icons.verified_rounded, size: 13, color: Color(0xFF34D399)),
                        SizedBox(width: 4),
                        Text(
                          'Official Workforce App',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF34D399)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                const AttendxStatTile(value: 'GPS + AI', label: 'Face Verify'),
                _vDivider(),
                const AttendxStatTile(value: '1-Click', label: 'Auto Payroll'),
                _vDivider(),
                const AttendxStatTile(value: '24/7', label: 'Cloud Sync'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _vDivider() => Container(height: 26, width: 1, color: Colors.white.withValues(alpha: 0.14));
}
