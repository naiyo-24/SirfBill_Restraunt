import 'package:flutter/material.dart';
import '../utils/responsive.dart';

class ModuleCardData {
  final String indexText;
  final String title;
  final String description;
  final IconData icon;
  final Color primaryColor;
  final String nextRoute;
  final bool isComingSoon;

  const ModuleCardData({
    required this.indexText,
    required this.title,
    required this.description,
    required this.icon,
    required this.primaryColor,
    required this.nextRoute,
    this.isComingSoon = false,
  });
}

class RestaurantModuleCard extends StatefulWidget {
  final ModuleCardData data;
  final VoidCallback onTap;
  final bool isDark;

  const RestaurantModuleCard({
    super.key,
    required this.data,
    required this.onTap,
    required this.isDark,
  });

  @override
  State<RestaurantModuleCard> createState() => _RestaurantModuleCardState();
}

class _RestaurantModuleCardState extends State<RestaurantModuleCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final primaryColor = widget.data.primaryColor;
    final cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final titleColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final descColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth;
        final cardHeight = constraints.maxHeight;
        final isBounded = constraints.hasBoundedHeight;
        final isMobile = cardWidth < 210 || (cardHeight.isFinite && cardHeight < 170);
        final isCompact = isMobile || cardWidth < 280 || (cardHeight.isFinite && cardHeight < 245);

        final double horizontalPadding = isMobile ? Responsive.spacing(context, 11.0) : (isCompact ? 14.0 : 16.0);
        final double topPadding = isMobile ? Responsive.spacing(context, 10.0) : (isCompact ? 12.0 : 14.0);
        final double bottomPadding = isMobile ? Responsive.spacing(context, 9.0) : (isCompact ? 10.0 : 12.0);
        final double iconBoxSize = isMobile ? 30.0 : (isCompact ? 36.0 : 40.0);
        final double iconSize = isMobile ? 17.0 : (isCompact ? 20.0 : 22.0);
        final double titleFontSize = isMobile ? Responsive.fontSize(context, 12.5) : (isCompact ? 14.0 : 15.5);
        final double descFontSize = isMobile ? Responsive.fontSize(context, 10.5) : (isCompact ? 11.0 : 11.5);
        final double cardRadius = isMobile ? 14.0 : (isCompact ? 16.0 : 18.0);

        return MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            transform: Matrix4.translationValues(0.0, _isHovered ? -6.0 : 0.0, 0.0),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(cardRadius),
              border: Border.all(
                color: _isHovered
                    ? primaryColor.withValues(alpha: 0.55)
                    : (isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.04)),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: _isHovered
                      ? primaryColor.withValues(alpha: 0.22)
                      : (isDark ? Colors.black.withValues(alpha: 0.25) : const Color(0xFF0F172A).withValues(alpha: 0.06)),
                  blurRadius: _isHovered ? 26 : 14,
                  offset: Offset(0, _isHovered ? 12 : 6),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(cardRadius),
                onTap: widget.onTap,
                child: Stack(
                  children: [
                    // Top-right watermark number (01, 02, etc.)
                    Positioned(
                      top: isMobile ? 10 : (isCompact ? 14 : 18),
                      right: isMobile ? 12 : (isCompact ? 14 : 20),
                      child: Text(
                        widget.data.indexText,
                        style: TextStyle(
                          fontSize: isMobile ? 11.5 : (isCompact ? 12.5 : 15),
                          fontWeight: FontWeight.w700,
                          color: primaryColor.withValues(alpha: 0.75),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),

                    // Card Content
                    Padding(
                      padding: EdgeInsets.only(
                        left: horizontalPadding,
                        right: horizontalPadding,
                        top: topPadding,
                        bottom: bottomPadding,
                      ),
                      child: Column(
                        mainAxisSize: isBounded ? MainAxisSize.max : MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Icon Badge
                          Container(
                            width: iconBoxSize,
                            height: iconBoxSize,
                            decoration: BoxDecoration(
                              color: primaryColor.withValues(alpha: isDark ? 0.2 : 0.12),
                              borderRadius: BorderRadius.circular(isMobile ? 10 : 14),
                            ),
                            child: Center(
                              child: Icon(
                                widget.data.icon,
                                color: primaryColor,
                                size: iconSize,
                              ),
                            ),
                          ),
                          SizedBox(height: isMobile ? 6 : (isCompact ? 8 : 12)),

                          // Title
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              widget.data.title,
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: titleFontSize,
                                fontWeight: FontWeight.w800,
                                color: titleColor,
                                height: 1.15,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                          SizedBox(height: isMobile ? 3 : (isCompact ? 2 : 4)),

                          // Description (adapts naturally when height is unconstrained)
                          if (isBounded)
                            Expanded(
                              child: Align(
                                alignment: Alignment.topLeft,
                                child: Text(
                                  widget.data.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: descFontSize,
                                    height: 1.25,
                                    fontWeight: FontWeight.w500,
                                    color: descColor,
                                  ),
                                ),
                              ),
                            )
                          else ...[
                            Text(
                              widget.data.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: descFontSize,
                                height: 1.25,
                                fontWeight: FontWeight.w500,
                                color: descColor,
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],

                          // Bottom Right "Open ->" Pill Button (pinned to bottom right corner)
                          Align(
                            alignment: Alignment.bottomRight,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: EdgeInsets.symmetric(
                                horizontal: isMobile ? 9 : (isCompact ? 12 : 16),
                                vertical: isMobile ? 4 : (isCompact ? 5 : 7),
                              ),
                              decoration: BoxDecoration(
                                color: primaryColor,
                                borderRadius: BorderRadius.circular(30),
                                boxShadow: [
                                  BoxShadow(
                                    color: primaryColor.withValues(alpha: _isHovered ? 0.45 : 0.28),
                                    blurRadius: _isHovered ? 14 : 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Open',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: isMobile ? 10.0 : (isCompact ? 11.0 : 12.0),
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                  SizedBox(width: isMobile ? 3 : 4),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    color: Colors.white,
                                    size: isMobile ? 11 : (isCompact ? 12 : 13),
                                  ),
                                ],
                              ),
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
        );
      },
    );
  }
}
