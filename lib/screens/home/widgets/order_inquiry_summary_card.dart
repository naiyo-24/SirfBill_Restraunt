import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/hardware_product_model.dart';

/// Top gradient banner and item/package summary box for [HardwareOrderInquiryDialog].
class OrderInquiryHeaderBanner extends StatelessWidget {
  final bool isServicePlan;
  final VoidCallback onClose;

  const OrderInquiryHeaderBanner({
    super.key,
    required this.isServicePlan,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 14, 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isServicePlan
              ? const [Color(0xFF0F172A), Color(0xFF312E81), Color(0xFF065F46)]
              : const [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF064E3B)],
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: Icon(
              isServicePlan ? Icons.auto_awesome_rounded : Icons.point_of_sale_rounded,
              color: const Color(0xFF34D399),
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isServicePlan ? 'Confirm Plan Booking' : 'Hardware Order & Dispatch',
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  isServicePlan
                      ? 'Instant onboarding • Priority WhatsApp support'
                      : 'GST invoice • Doorstep restaurant dispatch',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: Colors.white.withValues(alpha: 0.78),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onClose,
            icon: const Icon(Icons.close_rounded, color: Colors.white70, size: 20),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.1),
              padding: const EdgeInsets.all(6),
              minimumSize: const Size(32, 32),
            ),
          ),
        ],
      ),
    );
  }
}

/// Summary card showing item/package pricing and conditional quantity stepper (hidden for service plans).
class OrderInquirySummaryCard extends StatelessWidget {
  final HardwareProduct item;
  final bool isServicePlan;
  final int qty;
  final VoidCallback? onDecrement;
  final VoidCallback onIncrement;
  final NumberFormat format;
  final Color cardBg;
  final Color surfaceBg;
  final Color borderColor;
  final Color textColor;
  final Color subtitleColor;
  final Color accentColor;

  const OrderInquirySummaryCard({
    super.key,
    required this.item,
    required this.isServicePlan,
    required this.qty,
    this.onDecrement,
    required this.onIncrement,
    required this.format,
    required this.cardBg,
    required this.surfaceBg,
    required this.borderColor,
    required this.textColor,
    required this.subtitleColor,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final unitPrice = item.effectivePrice;
    final totalPrice = unitPrice * (isServicePlan ? 1 : qty);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surfaceBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (item.sku.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          isServicePlan ? item.sku : 'SKU: ${item.sku}',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: accentColor,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                    ],
                    Text(
                      item.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                        color: textColor,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    unitPrice == 0 ? 'FREE' : format.format(unitPrice),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: textColor,
                    ),
                  ),
                  Text(
                    isServicePlan ? 'package' : 'per unit',
                    style: TextStyle(fontSize: 10, color: subtitleColor),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: borderColor),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (!isServicePlan)
                Row(
                  children: [
                    Text(
                      'Qty',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                        color: subtitleColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: borderColor),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          InkWell(
                            borderRadius: const BorderRadius.horizontal(left: Radius.circular(9)),
                            onTap: onDecrement,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              child: Icon(
                                Icons.remove_rounded,
                                size: 16,
                                color: onDecrement != null
                                    ? textColor
                                    : subtitleColor.withValues(alpha: 0.4),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              '$qty',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: textColor,
                              ),
                            ),
                          ),
                          InkWell(
                            borderRadius: const BorderRadius.horizontal(right: Radius.circular(9)),
                            onTap: onIncrement,
                            child: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              child: Icon(
                                Icons.add_rounded,
                                size: 16,
                                color: Color(0xFF10B981),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              else
                Row(
                  children: [
                    const Icon(Icons.verified_rounded, size: 15, color: Color(0xFF10B981)),
                    const SizedBox(width: 5),
                    Text(
                      'Single Plan Booking',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: subtitleColor,
                      ),
                    ),
                  ],
                ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Total: ${totalPrice == 0 ? 'FREE' : format.format(totalPrice)}',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF10B981),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
