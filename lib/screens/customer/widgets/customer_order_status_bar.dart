import 'package:flutter/material.dart';

class CustomerOrderStatusBar extends StatelessWidget {
  final Map<String, dynamic> lastOrder;
  final VoidCallback onTap;

  const CustomerOrderStatusBar({
    super.key,
    required this.lastOrder,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ordSt = (lastOrder['status'] ?? '').toString().toUpperCase();
    final isDeclined = ordSt.contains('CANCEL') || ordSt.contains('REJECT') || ordSt == 'VOIDED';
    final bgColor = isDeclined ? const Color(0xFFFEF2F2) : const Color(0xFFECFDF5);
    final borderColor = isDeclined ? const Color(0xFFEF4444).withValues(alpha: 0.4) : const Color(0xFF10B981).withValues(alpha: 0.4);
    final iconColor = isDeclined ? const Color(0xFFDC2626) : const Color(0xFF059669);
    final textColor = isDeclined ? const Color(0xFF991B1B) : const Color(0xFF065F46);
    final titleText = isDeclined
        ? 'Order #${lastOrder["order_number"] ?? ""} Declined • Tap to View'
        : 'Active Order #${lastOrder["order_number"] ?? ""} ($ordSt) • Tap to View';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              Icon(isDeclined ? Icons.cancel_rounded : Icons.receipt_long_rounded, size: 18, color: iconColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  titleText,
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: textColor),
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, size: 13, color: iconColor),
            ],
          ),
        ),
      ),
    );
  }
}
