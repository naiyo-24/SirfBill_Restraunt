import 'package:flutter/material.dart';
import '../../../../../models/restaurant_pos_models.dart';

class MenuItemAddonsEditor extends StatefulWidget {
  final List<PosMenuItemAddon> initialAddons;
  final ValueChanged<List<PosMenuItemAddon>> onChanged;

  const MenuItemAddonsEditor({
    super.key,
    required this.initialAddons,
    required this.onChanged,
  });

  @override
  State<MenuItemAddonsEditor> createState() => _MenuItemAddonsEditorState();
}

class _MenuItemAddonsEditorState extends State<MenuItemAddonsEditor> {
  late List<PosMenuItemAddon> _addons;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _addons = List.from(widget.initialAddons);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _handleAddon() {
    final name = _nameController.text.trim();
    final price = double.tryParse(_priceController.text.trim()) ?? 0.0;
    if (name.isEmpty) return;

    setState(() {
      _addons.add(PosMenuItemAddon(name: name, price: price, isAvailable: true));
      _nameController.clear();
      _priceController.clear();
    });
    widget.onChanged(_addons);
  }

  void _removeAddon(int index) {
    setState(() {
      _addons.removeAt(index);
    });
    widget.onChanged(_addons);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final cardBg = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.extension_rounded, size: 17, color: Color(0xFF10B981)),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Dish Add-ons (e.g. Extra Cheese, Mayo, Dip)',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${_addons.length} Add-on${_addons.length == 1 ? "" : "s"}',
                style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Addon chips list
          if (_addons.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(_addons.length, (idx) {
                final a = _addons[idx];
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          a.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '+₹${a.price.toStringAsFixed(0)}',
                        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Color(0xFF10B981)),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: () => _removeAddon(idx),
                        child: const Icon(Icons.close_rounded, size: 14, color: Color(0xFFEF4444)),
                      ),
                    ],
                  ),
                );
              }),
            )
          else
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Text(
                'No add-ons created yet. Add optional extras below.',
                style: TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8)),
              ),
            ),
          const SizedBox(height: 12),

          // Addon Inputs
          LayoutBuilder(
            builder: (context, constraints) {
              final nameField = TextField(
                controller: _nameController,
                style: const TextStyle(fontSize: 12.5),
                decoration: InputDecoration(
                  hintText: 'Add-on name (e.g. Extra Cheese)',
                  hintStyle: const TextStyle(fontSize: 11.5),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide(color: borderColor)),
                ),
              );

              final priceField = TextField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                style: const TextStyle(fontSize: 12.5),
                decoration: InputDecoration(
                  prefixText: '₹ ',
                  hintText: 'Price',
                  hintStyle: const TextStyle(fontSize: 11.5),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide(color: borderColor)),
                ),
              );

              final addButton = ElevatedButton.icon(
                onPressed: _handleAddon,
                icon: const Icon(Icons.add, size: 15),
                label: const Text('Add', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                ),
              );

              if (constraints.maxWidth < 340) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    nameField,
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: priceField),
                        const SizedBox(width: 8),
                        addButton,
                      ],
                    ),
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(flex: 5, child: nameField),
                  const SizedBox(width: 8),
                  Expanded(flex: 3, child: priceField),
                  const SizedBox(width: 8),
                  addButton,
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
