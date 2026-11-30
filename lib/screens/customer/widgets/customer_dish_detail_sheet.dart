import 'package:flutter/material.dart';
import 'dish_network_image.dart';

class CustomerDishDetailSheet extends StatefulWidget {
  final Map<String, dynamic> item;
  final int initialQuantity;
  final ValueChanged<int> onQuantityChanged;
  final void Function(int quantity, List<Map<String, dynamic>> selectedAddons)? onAddWithCustomization;

  const CustomerDishDetailSheet({
    super.key,
    required this.item,
    required this.initialQuantity,
    required this.onQuantityChanged,
    this.onAddWithCustomization,
  });

  static void show(
    BuildContext context, {
    required Map<String, dynamic> item,
    required int initialQuantity,
    required ValueChanged<int> onQuantityChanged,
    void Function(int quantity, List<Map<String, dynamic>> selectedAddons)? onAddWithCustomization,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CustomerDishDetailSheet(
        item: item,
        initialQuantity: initialQuantity,
        onQuantityChanged: onQuantityChanged,
        onAddWithCustomization: onAddWithCustomization,
      ),
    );
  }

  @override
  State<CustomerDishDetailSheet> createState() => _CustomerDishDetailSheetState();
}

class _CustomerDishDetailSheetState extends State<CustomerDishDetailSheet> {
  late int _qty;
  final Set<int> _selectedAddonIndices = {};

  @override
  void initState() {
    super.initState();
    _qty = widget.initialQuantity > 0 ? widget.initialQuantity : 1;
  }

  List<Map<String, dynamic>> _getSelectedAddonsList() {
    final rawAddons = widget.item['addons'];
    if (rawAddons is! List) return [];
    final selected = <Map<String, dynamic>>[];
    for (final idx in _selectedAddonIndices) {
      if (idx >= 0 && idx < rawAddons.length) {
        final a = rawAddons[idx];
        if (a is Map) {
          selected.add(Map<String, dynamic>.from(a));
        }
      }
    }
    return selected;
  }

  double _calculateAddonsUnitPrice() {
    final rawAddons = widget.item['addons'];
    if (rawAddons is! List) return 0.0;
    double sum = 0.0;
    for (final idx in _selectedAddonIndices) {
      if (idx >= 0 && idx < rawAddons.length) {
        final a = rawAddons[idx];
        if (a is Map) {
          sum += double.tryParse((a['price'] ?? 0).toString()) ?? 0.0;
        }
      }
    }
    return sum;
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final name = item['name']?.toString() ?? 'Food Item';
    final basePrice = double.tryParse((item['price'] ?? 0).toString()) ?? 0.0;
    final addonsUnitPrice = _calculateAddonsUnitPrice();
    final effectiveUnitPrice = basePrice + addonsUnitPrice;
    final totalPrice = effectiveUnitPrice * _qty;

    final itemType = (item['item_type'] ?? '').toString().toUpperCase();
    final isVeg = item['is_veg'] == true || itemType == 'VEG';
    final isEgg = itemType == 'EGG';
    final desc = item['description']?.toString() ?? '';
    final badge = item['badge']?.toString() ?? '';
    final prepStation = item['prep_station']?.toString() ?? '';
    final category = item['category_name']?.toString() ?? '';
    final imageUrl = item['image_url']?.toString();
    final typeColor = isVeg
        ? const Color(0xFF16A34A)
        : (isEgg ? const Color(0xFFD97706) : const Color(0xFFDC2626));

    final rawAddons = item['addons'] is List ? (item['addons'] as List) : [];

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFCBD5E1),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 12),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: SizedBox(
                          width: double.infinity,
                          height: 220,
                          child: (imageUrl != null && imageUrl.isNotEmpty)
                              ? buildDishNetworkImage(
                                  imageUrl: imageUrl,
                                  width: double.infinity,
                                  height: 220,
                                  placeholderBuilder: () => _buildPlaceholder(name),
                                )
                              : _buildPlaceholder(name),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        left: 12,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.95),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 4),
                            ],
                          ),
                          child: Icon(
                            Icons.circle,
                            size: 14,
                            color: typeColor,
                          ),
                        ),
                      ),
                      if (badge.isNotEmpty)
                        Positioned(
                          top: 12,
                          right: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE11D48),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 4),
                              ],
                            ),
                            child: Text(
                              badge.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      if (category.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            category,
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      if (prepStation.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFECFDF5),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            prepStation,
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF059669)),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    name,
                    style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        '₹${effectiveUnitPrice.toStringAsFixed(0)}',
                        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: Color(0xFF059669)),
                      ),
                      if (addonsUnitPrice > 0) ...[
                        const SizedBox(width: 8),
                        Text(
                          '(₹${basePrice.toStringAsFixed(0)} + ₹${addonsUnitPrice.toStringAsFixed(0)})',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
                        ),
                      ],
                    ],
                  ),
                  if (desc.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      desc,
                      style: const TextStyle(fontSize: 13.5, color: Color(0xFF475569), height: 1.5),
                    ),
                  ],
                  if (rawAddons.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Customise with Add-ons',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                        if (_selectedAddonIndices.isNotEmpty)
                          Text(
                            '${_selectedAddonIndices.length} selected',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF059669)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Column(
                      children: List.generate(rawAddons.length, (idx) {
                        final a = rawAddons[idx];
                        final aMap = a is Map ? a : {};
                        final aName = aMap['name']?.toString() ?? 'Extra';
                        final aPrice = double.tryParse(aMap['price']?.toString() ?? '0') ?? 0.0;
                        final isSelected = _selectedAddonIndices.contains(idx);

                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFFF0FDF4) : const Color(0xFFFAFAFA),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected ? const Color(0xFF10B981) : const Color(0xFFE2E8F0),
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () {
                              setState(() {
                                if (isSelected) {
                                  _selectedAddonIndices.remove(idx);
                                } else {
                                  _selectedAddonIndices.add(idx);
                                }
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              child: Row(
                                children: [
                                  Icon(
                                    isSelected ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                                    color: isSelected ? const Color(0xFF059669) : const Color(0xFF94A3B8),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      aName,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                        color: const Color(0xFF1E293B),
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '+₹${aPrice.toStringAsFixed(0)}',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: isSelected ? const Color(0xFF059669) : const Color(0xFF475569),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Container(
                    height: 46,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_rounded, size: 18),
                          onPressed: () {
                            if (_qty > 1) setState(() => _qty--);
                          },
                        ),
                        Text(
                          '$_qty',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_rounded, size: 18),
                          onPressed: () => setState(() => _qty++),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: ElevatedButton(
                        onPressed: () {
                          if (widget.onAddWithCustomization != null) {
                            widget.onAddWithCustomization!(_qty, _getSelectedAddonsList());
                          } else {
                            widget.onQuantityChanged(_qty);
                          }
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF059669),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text(
                          'Add Item • ₹${totalPrice.toStringAsFixed(0)}',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder(String name) {
    return Container(
      color: const Color(0xFFF1F5F9),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.restaurant_menu_rounded, size: 44, color: Color(0xFF94A3B8)),
            const SizedBox(height: 8),
            Text(name, style: const TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
