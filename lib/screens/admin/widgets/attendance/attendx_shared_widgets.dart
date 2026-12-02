import 'package:flutter/material.dart';

/// Reusable framed AttendX24 logo badge used across hero & store cards.
class AttendxLogoBadge extends StatelessWidget {
  final double size;
  final double padding;
  final double radius;
  final bool showBorder;
  final Color? glowColor;

  const AttendxLogoBadge({
    super.key,
    this.size = 44,
    this.padding = 6,
    this.radius = 12,
    this.showBorder = false,
    this.glowColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
        border: showBorder ? Border.all(color: const Color(0xFFE2E8F0)) : null,
        boxShadow: glowColor != null
            ? [
                BoxShadow(
                  color: glowColor!.withValues(alpha: 0.28),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Image.asset('assets/attendx24_logo.png', fit: BoxFit.contain),
    );
  }
}

/// Reusable pill badge for status, categories, and tags.
class AttendxPillBadge extends StatelessWidget {
  final String text;
  final Color color;
  final Color? textColor;

  const AttendxPillBadge({
    super.key,
    required this.text,
    required this.color,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w900,
          color: textColor ?? Colors.white,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

/// Reusable action button wrapper (filled primary or outlined secondary).
class AttendxActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final Color? fillColor;
  final Color foregroundColor;
  final Color? borderColor;

  const AttendxActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.fillColor,
    this.foregroundColor = Colors.white,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    if (fillColor != null) {
      return ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 17),
        label: Text(label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5)),
        style: ElevatedButton.styleFrom(
          backgroundColor: fillColor,
          foregroundColor: foregroundColor,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
        ),
      );
    }

    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 16),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5)),
      style: OutlinedButton.styleFrom(
        foregroundColor: foregroundColor,
        side: BorderSide(color: borderColor ?? foregroundColor.withValues(alpha: 0.4)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
      ),
    );
  }
}

/// Compact key highlight stat column used in the spotlight panel.
class AttendxStatTile extends StatelessWidget {
  final String value;
  final String label;

  const AttendxStatTile({super.key, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: Color(0xFF34D399))),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFFCBD5E1))),
      ],
    );
  }
}
