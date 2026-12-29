import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../providers/restaurant_pos_provider.dart';

class PosBillSummary extends StatelessWidget {
  final double subtotal;
  final double discount;
  final double discountPercent;
  final double gstPercent;
  final double gstAmount;
  final double grandTotal;
  final bool isCompact;
  final VoidCallback onAddDiscount;
  final VoidCallback? onRemoveDiscount;

  const PosBillSummary({
    super.key,
    required this.subtotal,
    required this.discount,
    this.discountPercent = 0.0,
    required this.gstPercent,
    required this.gstAmount,
    required this.grandTotal,
    this.isCompact = false,
    required this.onAddDiscount,
    this.onRemoveDiscount,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final mutedColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return Column(
      children: [
        _buildRow('Subtotal', '₹ ${subtotal.toStringAsFixed(0)}', mutedColor, textColor),
        SizedBox(height: isCompact ? 3 : 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                runSpacing: 4,
                children: [
                  Text('Discount', style: TextStyle(fontSize: 12, color: mutedColor)),
                  InkWell(
                    onTap: onAddDiscount,
                    borderRadius: BorderRadius.circular(4),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFF10B981)),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            discount > 0 ? Icons.edit_outlined : Icons.add_circle_outline,
                            size: 10,
                            color: const Color(0xFF10B981),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            discount > 0
                                ? '${discountPercent.toStringAsFixed(0)}%'
                                : 'Add Discount',
                            style: const TextStyle(
                              fontSize: 9.5,
                              color: Color(0xFF10B981),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (discount > 0 && onRemoveDiscount != null)
                    InkWell(
                      onTap: onRemoveDiscount,
                      borderRadius: BorderRadius.circular(4),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444).withValues(alpha: 0.1),
                          border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.6)),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.close_rounded, size: 10, color: Color(0xFFEF4444)),
                            SizedBox(width: 3),
                            Text(
                              'Remove',
                              style: TextStyle(
                                fontSize: 9.5,
                                color: Color(0xFFEF4444),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              discount > 0 ? '-₹ ${discount.toStringAsFixed(0)}' : '₹ 0',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: discount > 0 ? const Color(0xFF10B981) : textColor,
              ),
            ),
          ],
        ),
        SizedBox(height: isCompact ? 3 : 6),
        Consumer(
          builder: (context, ref, _) {
            final includeGst = ref.watch(restaurantPosProvider).includeGst;
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: Checkbox(
                        value: includeGst,
                        onChanged: (v) => ref.read(restaurantPosProvider.notifier).toggleGst(v ?? true),
                        activeColor: const Color(0xFF10B981),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      includeGst ? 'GST (${gstPercent.toStringAsFixed(0)}%)' : 'GST (Off)',
                      style: TextStyle(fontSize: 12, color: mutedColor),
                    ),
                  ],
                ),
                Text(
                  '₹ ${gstAmount.toStringAsFixed(0)}',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textColor),
                ),
              ],
            );
          },
        ),
        Divider(height: isCompact ? 8 : 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Grand Total',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: textColor),
            ),
            Text(
              '₹ ${grandTotal.toStringAsFixed(0)}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF10B981)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRow(String label, String value, Color labelColor, Color valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: labelColor)),
        Text(value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: valueColor)),
      ],
    );
  }
}
