import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Reusable Split Payment panel for splitting a bill across Cash, UPI, and Card.
class PosSplitPaymentPanel extends StatefulWidget {
  final double grandTotal;
  final ValueChanged<Map<String, double>> onChanged;

  const PosSplitPaymentPanel({
    super.key,
    required this.grandTotal,
    required this.onChanged,
  });

  @override
  State<PosSplitPaymentPanel> createState() => _PosSplitPaymentPanelState();
}

class _PosSplitPaymentPanelState extends State<PosSplitPaymentPanel> {
  final _cashCtrl = TextEditingController();
  final _upiCtrl = TextEditingController();
  final _cardCtrl = TextEditingController();

  @override
  void dispose() {
    _cashCtrl.dispose();
    _upiCtrl.dispose();
    _cardCtrl.dispose();
    super.dispose();
  }

  double _val(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0.0;

  double get _entered => _val(_cashCtrl) + _val(_upiCtrl) + _val(_cardCtrl);
  double get _remaining => widget.grandTotal - _entered;

  void _notify() {
    setState(() {});
    widget.onChanged({
      'CASH': _val(_cashCtrl),
      'UPI': _val(_upiCtrl),
      'CARD': _val(_cardCtrl),
    });
  }

  void _fillRemaining(TextEditingController ctrl) {
    final other = _entered - _val(ctrl);
    final rem = (widget.grandTotal - other).clamp(0.0, widget.grandTotal);
    ctrl.text = rem > 0 ? rem.toStringAsFixed(2) : '';
    _notify();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final isMatched = _remaining.abs() < 0.01;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Split Payment Breakdown',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: (isMatched ? const Color(0xFF10B981) : const Color(0xFFF59E0B))
                      .withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  isMatched
                      ? 'Matched ₹${widget.grandTotal.toStringAsFixed(2)}'
                      : 'Remaining: ₹${_remaining.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: isMatched ? const Color(0xFF059669) : const Color(0xFFD97706),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildField('Cash', Icons.payments_rounded, _cashCtrl),
          const SizedBox(height: 8),
          _buildField('UPI', Icons.qr_code_rounded, _upiCtrl),
          const SizedBox(height: 8),
          _buildField('Card', Icons.credit_card_rounded, _cardCtrl),
        ],
      ),
    );
  }

  Widget _buildField(String label, IconData icon, TextEditingController ctrl) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: ctrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'))],
            onChanged: (_) => _notify(),
            decoration: InputDecoration(
              labelText: '$label Amount (₹)',
              prefixIcon: Icon(icon, size: 18),
              isDense: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ),
        const SizedBox(width: 8),
        TextButton(
          onPressed: () => _fillRemaining(ctrl),
          child: const Text('Fill', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        ),
      ],
    );
  }
}
