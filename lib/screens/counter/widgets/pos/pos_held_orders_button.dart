import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../models/restaurant_pos_models.dart';
import '../../../../providers/restaurant_order_provider.dart';
import '../../../../providers/restaurant_pos_provider.dart';

class PosHeldOrdersButton extends ConsumerWidget {
  final bool isMobile;

  const PosHeldOrdersButton({super.key, required this.isMobile});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(restaurantOrderProvider).orders;
    final heldOrders = orders
        .where((o) => o.status == OrderStatus.hold && o.orderType != OrderType.dineIn)
        .toList();

    return InkWell(
      onTap: () => _showHeldOrdersDialog(context, ref, heldOrders),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 8 : 10,
          vertical: isMobile ? 5 : 6,
        ),
        decoration: BoxDecoration(
          color: heldOrders.isNotEmpty
              ? const Color(0xFFF59E0B).withValues(alpha: 0.14)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: heldOrders.isNotEmpty
                ? const Color(0xFFF59E0B)
                : Colors.grey.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.pause_circle_outline_rounded,
              size: isMobile ? 14 : 15,
              color: heldOrders.isNotEmpty ? const Color(0xFFD97706) : Colors.grey,
            ),
            const SizedBox(width: 4),
            Text(
              heldOrders.isNotEmpty ? 'Held (${heldOrders.length})' : 'Held',
              style: TextStyle(
                fontSize: isMobile ? 11 : 12,
                fontWeight: FontWeight.w700,
                color: heldOrders.isNotEmpty ? const Color(0xFFD97706) : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showHeldOrdersDialog(
    BuildContext context,
    WidgetRef ref,
    List<RestaurantOrder> heldOrders,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final cardBg = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final border = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final screenH = MediaQuery.sizeOf(context).height;

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: bg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 560, maxHeight: screenH * 0.78),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B).withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.pause_circle_rounded, color: Color(0xFFD97706), size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Held Takeaway / Delivery Orders',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: textColor),
                          ),
                          Text(
                            '${heldOrders.length} order(s) awaiting payment',
                            style: TextStyle(fontSize: 12, color: subColor),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: Icon(Icons.close_rounded, color: subColor),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: border),
              Flexible(
                child: heldOrders.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                        child: Text(
                          'No held takeaway orders right now.',
                          style: TextStyle(color: subColor, fontSize: 13.5),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        shrinkWrap: true,
                        itemCount: heldOrders.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (_, idx) {
                          final o = heldOrders[idx];
                          final typeLabel = o.orderType == OrderType.delivery ? 'DELIVERY' : 'TAKEAWAY';
                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Wrap(
                                        spacing: 8,
                                        runSpacing: 4,
                                        crossAxisAlignment: WrapCrossAlignment.center,
                                        children: [
                                          Text(
                                            o.orderNumber,
                                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: textColor),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF10B981).withValues(alpha: 0.12),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              typeLabel,
                                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF059669)),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      '₹${o.grandTotal.toStringAsFixed(0)}',
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF10B981)),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  o.customerPhone.isNotEmpty
                                      ? '${o.customerName} • ${o.customerPhone}'
                                      : o.customerName,
                                  style: TextStyle(fontSize: 12, color: subColor, fontWeight: FontWeight.w600),
                                ),
                                if (o.items.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  Divider(height: 1, color: border),
                                  const SizedBox(height: 8),
                                  ...o.items.map(
                                    (item) => Padding(
                                      padding: const EdgeInsets.only(bottom: 4),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              '${item.quantity} × ${item.item.name}',
                                              style: TextStyle(fontSize: 12.5, color: textColor),
                                            ),
                                          ),
                                          Text(
                                            '₹${item.totalPrice.toStringAsFixed(0)}',
                                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: subColor),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 10),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      Navigator.pop(ctx);
                                      ref.read(restaurantPosProvider.notifier).loadExistingOrder(o);
                                    },
                                    icon: const Icon(Icons.play_arrow_rounded, size: 18),
                                    label: const Text('Resume & Pay', style: TextStyle(fontWeight: FontWeight.w800)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF10B981),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 11),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
