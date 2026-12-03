import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../../models/hardware_product_model.dart';
import '../../../services/hardware/hardware_service.dart';
import 'order_inquiry_summary_card.dart';

class HardwareOrderInquiryDialog extends StatefulWidget {
  final HardwareProduct item;
  final Future<void> Function(String message) onOpenWhatsApp;

  const HardwareOrderInquiryDialog({
    super.key,
    required this.item,
    required this.onOpenWhatsApp,
  });

  static Future<void> show(
    BuildContext context, {
    required HardwareProduct item,
    required Future<void> Function(String message) onOpenWhatsApp,
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => HardwareOrderInquiryDialog(
        item: item,
        onOpenWhatsApp: onOpenWhatsApp,
      ),
    );
  }

  @override
  State<HardwareOrderInquiryDialog> createState() => _HardwareOrderInquiryDialogState();
}

class _HardwareOrderInquiryDialogState extends State<HardwareOrderInquiryDialog> {
  int _qty = 1;
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;

  final _inFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _pincodeCtrl.dispose();
    super.dispose();
  }

  bool get _isServicePlan {
    final item = widget.item;
    final catLower = item.category.toLowerCase();
    return item.id.startsWith('PLAN-') ||
        catLower.contains('influencer') ||
        catLower.contains('website') ||
        catLower.contains('growth') ||
        catLower.contains('plan');
  }

  Future<void> _submitOrder() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    final item = widget.item;
    final isServicePlan = _isServicePlan;
    final effectiveQty = isServicePlan ? 1 : _qty;
    final unitPrice = item.effectivePrice;
    final totalPrice = unitPrice * effectiveQty;

    final rawPhone = _phoneCtrl.text.trim();
    final digits = rawPhone.replaceAll(RegExp(r'\D'), '');
    final cleanPhone = digits.length == 12 && digits.startsWith('91')
        ? digits.substring(2)
        : (digits.length == 11 && digits.startsWith('0') ? digits.substring(1) : digits);

    HardwareOrderModel? order;
    String? orderError;

    try {
      order = await HardwareService.createOrder(
        productId: item.id,
        productName: item.name,
        price: unitPrice,
        totalPrice: totalPrice,
        quantity: effectiveQty,
        contactName: _nameCtrl.text.trim(),
        contactPhone: cleanPhone,
        shippingAddress: _addressCtrl.text.trim(),
        city: _cityCtrl.text.trim(),
        pincode: _pincodeCtrl.text.trim(),
      );
    } catch (e) {
      debugPrint('Hardware order database store error: $e');
      orderError = e.toString();
    }

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    final qtyLine = isServicePlan ? '' : '\n• Quantity: $effectiveQty';
    final totalFormatted = totalPrice == 0 ? 'FREE' : _inFormat.format(totalPrice);
    final teamLabel = isServicePlan ? 'SirfBill Team' : 'SirfBill Hardware Team';

    if (order != null) {
      final orderNo = order.orderNumber.isNotEmpty
          ? order.orderNumber
          : 'HWO-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Order #$orderNo successfully recorded!'),
          backgroundColor: const Color(0xFF10B981),
          duration: const Duration(seconds: 4),
        ),
      );

      final msg =
          'Hello $teamLabel! I have placed Order #$orderNo for:\n• ${item.name} (${item.sku})$qtyLine\n• Total: $totalFormatted\n• Contact: ${_nameCtrl.text.trim()}, ${_addressCtrl.text.trim()}, ${_cityCtrl.text.trim()} - ${_pincodeCtrl.text.trim()}\n• Phone: $cleanPhone';
      await widget.onOpenWhatsApp(msg);
    } else {
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Order noted! Directing to WhatsApp (Backend note: $orderError)'),
          backgroundColor: Colors.orange.shade800,
          duration: const Duration(seconds: 4),
        ),
      );

      final msg =
          'Hello $teamLabel! I want to order:\n• ${item.name} (${item.sku})$qtyLine\n• Total: $totalFormatted\n• Name: ${_nameCtrl.text.trim()}\n• Phone: $cleanPhone\n• Address: ${_addressCtrl.text.trim()}, ${_cityCtrl.text.trim()} - ${_pincodeCtrl.text.trim()}';
      await widget.onOpenWhatsApp(msg);
    }
  }

  InputDecoration _buildFieldDecoration({
    required String label,
    String? hint,
    required IconData icon,
    required bool isDark,
  }) {
    final fillColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final hintColor = isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8);

    return InputDecoration(
      labelText: label,
      hintText: hint,
      hintStyle: TextStyle(fontSize: 12, color: hintColor),
      labelStyle: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
      ),
      prefixIcon: Icon(icon, size: 18, color: const Color(0xFF10B981)),
      filled: true,
      fillColor: fillColor,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF10B981), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEF4444)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final item = widget.item;
    final isServicePlan = _isServicePlan;

    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final surfaceBg = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subtitleColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final accentColor = isServicePlan ? const Color(0xFF6366F1) : const Color(0xFF10B981);

    return Dialog(
      backgroundColor: cardBg,
      elevation: 16,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OrderInquiryHeaderBanner(
                  isServicePlan: isServicePlan,
                  onClose: () => Navigator.pop(context),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      OrderInquirySummaryCard(
                        item: item,
                        isServicePlan: isServicePlan,
                        qty: _qty,
                        onDecrement: _qty > 1 ? () => setState(() => _qty--) : null,
                        onIncrement: () => setState(() => _qty++),
                        format: _inFormat,
                        cardBg: cardBg,
                        surfaceBg: surfaceBg,
                        borderColor: borderColor,
                        textColor: textColor,
                        subtitleColor: subtitleColor,
                        accentColor: accentColor,
                      ),
                      const SizedBox(height: 16),

                      Text(
                        isServicePlan ? 'RESTAURANT & CONTACT DETAILS' : 'DELIVERY & CONTACT DETAILS',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                          color: subtitleColor,
                        ),
                      ),
                      const SizedBox(height: 10),

                      TextFormField(
                        controller: _nameCtrl,
                        style: TextStyle(fontSize: 13, color: textColor),
                        decoration: _buildFieldDecoration(
                          label: 'Contact / Restaurant Name *',
                          hint: 'e.g. Spice Garden Kitchen',
                          icon: Icons.storefront_outlined,
                          isDark: isDark,
                        ),
                        validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 10),

                      TextFormField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        style: TextStyle(fontSize: 13, color: textColor),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9+\s\-]')),
                          LengthLimitingTextInputFormatter(15),
                        ],
                        decoration: _buildFieldDecoration(
                          label: 'Contact Phone / WhatsApp *',
                          hint: 'e.g. 9876543210',
                          icon: Icons.phone_android_rounded,
                          isDark: isDark,
                        ),
                        validator: (v) {
                          final raw = (v ?? '').trim();
                          if (raw.isEmpty) {
                            return 'Phone number is required';
                          }
                          final digits = raw.replaceAll(RegExp(r'\D'), '');
                          String tenDigit = digits;
                          if (digits.length == 12 && digits.startsWith('91')) {
                            tenDigit = digits.substring(2);
                          } else if (digits.length == 11 && digits.startsWith('0')) {
                            tenDigit = digits.substring(1);
                          }
                          if (tenDigit.length != 10) {
                            return 'Enter a valid 10-digit mobile number';
                          }
                          if (!RegExp(r'^[6-9]\d{9}$').hasMatch(tenDigit)) {
                            return 'Must be a valid mobile starting with 6, 7, 8, or 9';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),

                      TextFormField(
                        controller: _addressCtrl,
                        style: TextStyle(fontSize: 13, color: textColor),
                        decoration: _buildFieldDecoration(
                          label: isServicePlan ? 'Restaurant / Billing Address *' : 'Delivery Address *',
                          hint: 'Street, locality, landmark',
                          icon: Icons.location_on_outlined,
                          isDark: isDark,
                        ),
                        validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 10),

                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _cityCtrl,
                              style: TextStyle(fontSize: 13, color: textColor),
                              decoration: _buildFieldDecoration(
                                label: 'City *',
                                hint: 'e.g. Kolkata',
                                icon: Icons.location_city_rounded,
                                isDark: isDark,
                              ),
                              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: _pincodeCtrl,
                              keyboardType: TextInputType.number,
                              style: TextStyle(fontSize: 13, color: textColor),
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(6),
                              ],
                              decoration: _buildFieldDecoration(
                                label: 'Pincode *',
                                hint: '6 digits',
                                icon: Icons.pin_drop_outlined,
                                isDark: isDark,
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return 'Required';
                                if (v.trim().length != 6) return '6-digit pincode';
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Premium Gradient Action Button
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: _isSubmitting
                                ? null
                                : const LinearGradient(
                                    colors: [Color(0xFF10B981), Color(0xFF059669)],
                                  ),
                            color: _isSubmitting ? Colors.grey : null,
                            borderRadius: BorderRadius.circular(13),
                            boxShadow: _isSubmitting
                                ? null
                                : [
                                    BoxShadow(
                                      color: const Color(0xFF10B981).withValues(alpha: 0.35),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                          ),
                          child: ElevatedButton.icon(
                            icon: _isSubmitting
                                ? const SizedBox(
                                    width: 17,
                                    height: 17,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                  )
                                : const Icon(Icons.check_circle_rounded, size: 19),
                            label: Text(
                              _isSubmitting
                                  ? 'Recording...'
                                  : (isServicePlan ? 'Confirm Plan & Open WhatsApp' : 'Confirm Order & Open WhatsApp'),
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
                            ),
                            onPressed: _isSubmitting ? null : _submitOrder,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
