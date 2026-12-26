import 'package:flutter/material.dart';
import '../models/inventory_models.dart';

class IngredientCategoryDropdown extends StatelessWidget {
  final List<IngredientCategory> categories;
  final String selectedCategory;
  final ValueChanged<String?> onChanged;

  const IngredientCategoryDropdown({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final validCategory = categories.any((c) => c.id == selectedCategory)
        ? selectedCategory
        : (categories.isNotEmpty ? categories.first.id : null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Category', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        DropdownButtonFormField<String>(
          initialValue: validCategory,
          isExpanded: true,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            hintText: categories.isEmpty ? 'No Categories Configured' : 'Select Category',
          ),
          items: categories
              .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13))))
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class IngredientSupplierDropdown extends StatelessWidget {
  final List<Supplier> suppliers;
  final String selectedSupplier;
  final ValueChanged<String?> onChanged;

  const IngredientSupplierDropdown({
    super.key,
    required this.suppliers,
    required this.selectedSupplier,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final validSupplier = suppliers.any((s) => s.id == selectedSupplier)
        ? selectedSupplier
        : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Primary Supplier', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        DropdownButtonFormField<String>(
          key: ValueKey('supplier_${validSupplier}_${suppliers.length}'),
          initialValue: validSupplier,
          isExpanded: true,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            hintText: suppliers.isEmpty ? 'No Suppliers Added' : 'Select Supplier',
          ),
          items: [
            const DropdownMenuItem(
              value: '',
              child: Text(
                'None / Direct Kitchen',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13),
              ),
            ),
            ...suppliers.map(
              (s) => DropdownMenuItem(
                value: s.id,
                child: Text(
                  s.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ),
          ],
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class IngredientUomDropdown extends StatelessWidget {
  final String label;
  final String value;
  final ValueChanged<String?> onChanged;

  const IngredientUomDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    const units = ['KG', 'G', 'L', 'ML', 'PCS', 'DOZ', 'BAG', 'BOX'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        DropdownButtonFormField<String>(
          initialValue: value,
          isExpanded: true,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
          items: units
              .map((u) => DropdownMenuItem(value: u, child: Text(u, style: const TextStyle(fontSize: 13))))
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class IngredientFormTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final Widget? suffixIcon;
  final ValueChanged<String>? onChanged;

  const IngredientFormTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.suffixIcon,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          onChanged: onChanged,
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            suffixIcon: suffixIcon,
          ),
        ),
      ],
    );
  }
}

class IngredientDualUomBanner extends StatelessWidget {
  final String purchaseUom;
  final String recipeUom;
  final String conversionText;
  final bool isCompactScreen;
  final VoidCallback onViewGuide;

  const IngredientDualUomBanner({
    super.key,
    required this.purchaseUom,
    required this.recipeUom,
    required this.conversionText,
    required this.isCompactScreen,
    required this.onViewGuide,
  });

  @override
  Widget build(BuildContext context) {
    final factorLabel = conversionText.isEmpty ? '1000' : conversionText;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF10B981).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(Icons.info_outline, size: 16, color: Color(0xFF10B981)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Dual-UOM: Purchased in bulk ($purchaseUom), used in recipes ($recipeUom). 1 $purchaseUom = $factorLabel $recipeUom.',
                  style: const TextStyle(fontSize: 11.5, color: Color(0xFF10B981), fontWeight: FontWeight.w600),
                ),
              ),
              if (!isCompactScreen) ...[
                const SizedBox(width: 8),
                InkWell(
                  onTap: onViewGuide,
                  child: const Text(
                    'View Guide →',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF10B981), decoration: TextDecoration.underline),
                  ),
                ),
              ],
            ],
          ),
          if (isCompactScreen) ...[
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: InkWell(
                onTap: onViewGuide,
                child: const Text(
                  'View Guide →',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF10B981), decoration: TextDecoration.underline),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class IngredientUomFieldsRow extends StatelessWidget {
  final String purchaseUom;
  final String recipeUom;
  final TextEditingController conversionController;
  final ValueChanged<String?> onPurchaseChanged;
  final ValueChanged<String?> onRecipeChanged;
  final VoidCallback onConversionChanged;

  const IngredientUomFieldsRow({
    super.key,
    required this.purchaseUom,
    required this.recipeUom,
    required this.conversionController,
    required this.onPurchaseChanged,
    required this.onRecipeChanged,
    required this.onConversionChanged,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 460;
        final purchaseDropdown = IngredientUomDropdown(
          label: 'Purchase Unit (Supplier)',
          value: purchaseUom,
          onChanged: onPurchaseChanged,
        );
        final recipeDropdown = IngredientUomDropdown(
          label: 'Recipe Unit (Kitchen BOM)',
          value: recipeUom,
          onChanged: onRecipeChanged,
        );
        final conversionField = IngredientFormTextField(
          controller: conversionController,
          label: 'Conversion (1 Pur = X Rec)',
          hint: 'e.g. 1000',
          keyboardType: TextInputType.number,
          onChanged: (_) => onConversionChanged(),
        );
        if (isNarrow) {
          return Column(
            children: [
              Row(children: [Expanded(child: purchaseDropdown), const SizedBox(width: 10), Expanded(child: recipeDropdown)]),
              const SizedBox(height: 10),
              conversionField,
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: purchaseDropdown),
            const SizedBox(width: 12),
            Expanded(child: recipeDropdown),
            const SizedBox(width: 12),
            Expanded(child: conversionField),
          ],
        );
      },
    );
  }
}
