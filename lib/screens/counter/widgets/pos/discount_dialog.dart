import 'package:flutter/material.dart';
import '../../../../providers/restaurant_pos_provider.dart';

class DiscountDialog extends StatefulWidget {
  final RestaurantPosNotifier notifier;
  final double currentDiscountPercent;

  const DiscountDialog({
    super.key,
    required this.notifier,
    this.currentDiscountPercent = 0.0,
  });

  @override
  State<DiscountDialog> createState() => _DiscountDialogState();
}

class _DiscountDialogState extends State<DiscountDialog> {
  static const List<double> _presets = [0.0, 5.0, 10.0, 15.0, 20.0];
  late double _discountPercent;

  @override
  void initState() {
    super.initState();
    _discountPercent = _presets.contains(widget.currentDiscountPercent)
        ? widget.currentDiscountPercent
        : (widget.currentDiscountPercent > 0 ? 10.0 : 10.0);
  }

  @override
  Widget build(BuildContext context) {
    final hasActiveDiscount = widget.currentDiscountPercent > 0;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        hasActiveDiscount ? 'Update or Remove Discount' : 'Add Discount',
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('Discount: '),
              DropdownButton<double>(
                value: _discountPercent,
                items: _presets
                    .map(
                      (p) => DropdownMenuItem(
                        value: p,
                        child: Text(p == 0.0 ? '0% (No Discount)' : '${p.toStringAsFixed(0)}%'),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    setState(() => _discountPercent = v);
                  }
                },
              ),
            ],
          ),
        ],
      ),
      actions: [
        if (hasActiveDiscount)
          TextButton.icon(
            onPressed: () {
              widget.notifier.setDiscount(0.0);
              Navigator.pop(context);
            },
            icon: const Icon(Icons.delete_outline_rounded, size: 16, color: Color(0xFFEF4444)),
            label: const Text(
              'Remove Discount',
              style: TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.w700),
            ),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            widget.notifier.setDiscount(_discountPercent);
            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: _discountPercent == 0.0 ? const Color(0xFFEF4444) : const Color(0xFF10B981),
            foregroundColor: Colors.white,
          ),
          child: Text(_discountPercent == 0.0 ? 'Clear' : 'Apply'),
        ),
      ],
    );
  }
}
