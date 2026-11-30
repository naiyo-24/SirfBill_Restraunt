import 'package:flutter/material.dart';

class CustomerCartBottomBar extends StatelessWidget {
  final int cartItemCount;
  final double cartSubtotal;
  final VoidCallback onViewCart;

  const CustomerCartBottomBar({
    super.key,
    required this.cartItemCount,
    required this.cartSubtotal,
    required this.onViewCart,
  });

  @override
  Widget build(BuildContext context) {
    if (cartItemCount <= 0) return const SizedBox.shrink();

    return SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF0F172A), Color(0xFF064E3B)]),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F172A).withValues(alpha: 0.25),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$cartItemCount ITEM${cartItemCount > 1 ? "S" : ""} ADDED',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF34D399),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  '₹${cartSubtotal.toStringAsFixed(0)}',
                  style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: Colors.white),
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: onViewCart,
              icon: const Icon(Icons.shopping_bag_rounded, size: 16),
              label: const Text('View Cart & Order', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
