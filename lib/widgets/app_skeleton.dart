import 'package:flutter/material.dart';

/// Reusable animated shimmer box for skeleton loading states.
class AppSkeletonBox extends StatefulWidget {
  final double? width;
  final double height;
  final BorderRadius borderRadius;

  const AppSkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(10)),
  });

  @override
  State<AppSkeletonBox> createState() => _AppSkeletonBoxState();
}

class _AppSkeletonBoxState extends State<AppSkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);
    final highlight = isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9);

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: Color.lerp(base, highlight, _ctrl.value),
          borderRadius: widget.borderRadius,
        ),
      ),
    );
  }
}

/// Reusable responsive skeleton grid for cards (menu items, orders, tables, KDS).
class AppSkeletonCardGrid extends StatelessWidget {
  final int itemCount;
  final double minCardWidth;
  final double cardHeight;

  const AppSkeletonCardGrid({
    super.key,
    this.itemCount = 12,
    this.minCardWidth = 220,
    this.cardHeight = 160,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = (constraints.maxWidth / minCardWidth).floor().clamp(1, 6);
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            mainAxisExtent: cardHeight,
          ),
          itemCount: itemCount,
          itemBuilder: (_, __) => const AppSkeletonBox(
            height: 160,
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
        );
      },
    );
  }
}

/// Reusable skeleton list for tables, history rows, or dialogs.
class AppSkeletonList extends StatelessWidget {
  final int itemCount;
  final double itemHeight;

  const AppSkeletonList({
    super.key,
    this.itemCount = 8,
    this.itemHeight = 64,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, __) => AppSkeletonBox(
        height: itemHeight,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
      ),
    );
  }
}
