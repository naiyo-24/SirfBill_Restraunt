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
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Held Takeaway / Delivery Orders'),
        content: SizedBox(
          width: 420,
          child: heldOrders.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Text('No held takeaway orders right now.', textAlign: TextAlign.center),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  itemCount: heldOrders.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, idx) {
                    final o = heldOrders[idx];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        '${o.orderNumber} • ${o.customerName}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                      ),
                      subtitle: Text(
                        '${o.items.length} item(s) • ₹${o.grandTotal.toStringAsFixed(0)}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          ref.read(restaurantPosProvider.notifier).loadExistingOrder(o);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        child: const Text(
                          'Resume & Pay',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }
}
