import 'package:flutter/material.dart';
import '../models/inventory_models.dart';
import '../services/inventory_api_service.dart';
import 'ingredient_form_dropdowns.dart';
import 'ingredient_form_guide_dialog.dart';
import 'ingredient_image_picker.dart';
import 'ingredient_live_hisab_banner.dart';

class AddIngredientDialog extends StatefulWidget {
  final Ingredient? initialIngredient;

  const AddIngredientDialog({super.key, this.initialIngredient});

  @override
  State<AddIngredientDialog> createState() => _AddIngredientDialogState();
}

class _AddIngredientDialogState extends State<AddIngredientDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _codeController;
  late final TextEditingController _conversionController;
  late final TextEditingController _currentStockController;
  late final TextEditingController _minParController;
  late final TextEditingController _idealParController;
  late final TextEditingController _costController;
  late final TextEditingController _storageController;

  List<IngredientCategory> _categories = [];
  List<Supplier> _suppliers = [];
  String _selectedCategory = '';
  String _purchaseUom = 'KG';
  String _recipeUom = 'G';
  String _selectedSupplier = '';
  String? _imageUrl;
  bool _isPerishable = false;
  bool _userEditedSku = false;
  bool _isSaving = false;
  bool _suppliersLoaded = false;
  late final Future<void> _loadFuture;

  String _generateSku(String name, [String? categoryId]) {
    final clean = name.trim().replaceAll(RegExp(r'[^a-zA-Z0-9\s]'), '').toUpperCase();
    if (clean.isEmpty) return '';

    String prefix = 'ING';
    if (categoryId != null && categoryId.isNotEmpty) {
      final match = _categories.where((c) => c.id == categoryId).toList();
      if (match.isNotEmpty && match.first.code.trim().isNotEmpty) {
        prefix = match.first.code.trim().toUpperCase();
      }
    }

    final words = clean.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    String itemPart = '';
    if (words.length == 1) {
      itemPart = words[0].length <= 6 ? words[0] : words[0].substring(0, 6);
    } else if (words.length == 2) {
      final w1 = words[0].length <= 4 ? words[0] : words[0].substring(0, 4);
      final w2 = words[1].length <= 4 ? words[1] : words[1].substring(0, 4);
      itemPart = '$w1-$w2';
    } else {
      itemPart = words.take(3).map((w) => w.length <= 3 ? w : w.substring(0, 3)).join('-');
    }

    return '$prefix-$itemPart';
  }

  void _onNameChanged() {
    if (!_userEditedSku && widget.initialIngredient == null) {
      final name = _nameController.text;
      final autoSku = _generateSku(name, _selectedCategory);
      if (_codeController.text != autoSku) {
        _codeController.text = autoSku;
      }
    }
  }

  @override
  void initState() {
    super.initState();
    final init = widget.initialIngredient;
    String fmt(double? v, String def) =>
        v == null ? def : (v == v.roundToDouble() ? v.toInt().toString() : v.toString());

    _nameController = TextEditingController(text: init?.name ?? '');
    _codeController = TextEditingController(text: init?.code ?? '');
    _userEditedSku = init != null && init.code.isNotEmpty;
    _conversionController = TextEditingController(text: fmt(init?.uomConversionFactor, '1000'));
    _currentStockController = TextEditingController(text: fmt(init?.currentStock, '0'));
    _minParController = TextEditingController(text: fmt(init?.minParLevel, '5000'));
    _idealParController = TextEditingController(text: fmt(init?.idealParLevel, '20000'));
    _costController = TextEditingController(text: fmt(init?.costPerPurchaseUnit, '100'));
    _storageController = TextEditingController(text: init?.storageLocation ?? 'Ambient Store');

    if (init != null) {
      _selectedCategory = init.categoryId;
      _purchaseUom = init.purchaseUom;
      _recipeUom = init.recipeUom;
      _selectedSupplier = init.primarySupplierId;
      _isPerishable = init.isPerishable;
      _imageUrl = init.imageUrl;
    } else {
      _nameController.addListener(_onNameChanged);
    }

    _loadFuture = _loadCategoriesAndSuppliers();
  }

  Future<void> _loadCategoriesAndSuppliers() async {
    try {
      final results = await Future.wait([
        InventoryApiService.getCategories(),
        InventoryApiService.getSuppliers(),
      ]);
      if (mounted) {
        setState(() {
          _categories = results[0] as List<IngredientCategory>;
          _suppliers = results[1] as List<Supplier>;
          _suppliersLoaded = true;
          if (_categories.isNotEmpty && (widget.initialIngredient == null || !_categories.any((c) => c.id == _selectedCategory))) {
            _selectedCategory = _categories.first.id;
          }
          if (!_suppliers.any((s) => s.id == _selectedSupplier)) {
            _selectedSupplier = '';
          }
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _suppliersLoaded = true;
          if (!_suppliers.any((s) => s.id == _selectedSupplier)) {
            _selectedSupplier = '';
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.removeListener(_onNameChanged);
    for (final c in [_nameController, _codeController, _conversionController, _currentStockController, _minParController, _idealParController, _costController, _storageController]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEditing = widget.initialIngredient != null;
    final isCompactScreen = MediaQuery.sizeOf(context).width < 520;

    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: isCompactScreen ? 14 : 24, vertical: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 650,
        constraints: BoxConstraints(maxWidth: 650, maxHeight: MediaQuery.of(context).size.height * 0.86),
        padding: EdgeInsets.all(isCompactScreen ? 16 : 24),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      isEditing ? 'Edit Ingredient' : 'Add New Ingredient',
                      style: TextStyle(
                        fontSize: isCompactScreen ? 16.5 : 18,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton.icon(
                        onPressed: () => showDialog(
                          context: context,
                          builder: (_) => const IngredientFormGuideDialog(),
                        ),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.symmetric(horizontal: isCompactScreen ? 6 : 10, vertical: 4),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(Icons.help_outline_rounded, size: 15, color: Color(0xFF10B981)),
                        label: Text(
                          isCompactScreen ? 'Guide' : 'Field Guide',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF10B981),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close, size: 20),
                      ),
                    ],
                  ),
                ],
              ),
              const Divider(height: 20),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: _buildTextField(
                              controller: _nameController,
                              label: 'Ingredient Name',
                              hint: 'e.g. Basmati Rice, Chicken Breast',
                              validator: (v) => v!.isEmpty ? 'Required' : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildTextField(
                              controller: _codeController,
                              label: 'SKU / Code',
                              hint: 'Auto-generated',
                              onChanged: (_) => setState(() => _userEditedSku = true),
                              suffixIcon: Container(
                                margin: const EdgeInsets.all(8),
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF10B981).withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  _userEditedSku ? 'CUSTOM' : 'AUTO',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: _userEditedSku ? Colors.orange : const Color(0xFF10B981),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      IngredientImagePicker(
                        initialImageUrl: _imageUrl,
                        onImageChanged: (url) => setState(() => _imageUrl = url),
                      ),
                      const SizedBox(height: 12),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isSmall = constraints.maxWidth < 450;
                          final catDropdown = IngredientCategoryDropdown(
                            categories: _categories,
                            selectedCategory: _selectedCategory,
                            onChanged: (v) {
                              if (v != null) {
                                setState(() {
                                  _selectedCategory = v;
                                  if (!_userEditedSku && _nameController.text.trim().isNotEmpty) {
                                    _codeController.text = _generateSku(_nameController.text, v);
                                  }
                                });
                              }
                            },
                          );
                          final suppDropdown = IngredientSupplierDropdown(
                            suppliers: _suppliers,
                            selectedSupplier: _selectedSupplier,
                            onChanged: (v) => setState(() => _selectedSupplier = v ?? ''),
                          );
                          return isSmall
                              ? Column(children: [catDropdown, const SizedBox(height: 12), suppDropdown])
                              : Row(children: [Expanded(child: catDropdown), const SizedBox(width: 12), Expanded(child: suppDropdown)]);
                        },
                      ),
                      const SizedBox(height: 12),

                      // Dual-UOM helper banner
                      IngredientDualUomBanner(
                        purchaseUom: _purchaseUom,
                        recipeUom: _recipeUom,
                        conversionText: _conversionController.text,
                        isCompactScreen: isCompactScreen,
                        onViewGuide: () => showDialog(
                          context: context,
                          builder: (_) => const IngredientFormGuideDialog(),
                        ),
                      ),
                      const SizedBox(height: 12),

                      IngredientUomFieldsRow(
                        purchaseUom: _purchaseUom,
                        recipeUom: _recipeUom,
                        conversionController: _conversionController,
                        onPurchaseChanged: (v) => setState(() => _purchaseUom = v!),
                        onRecipeChanged: (v) => setState(() => _recipeUom = v!),
                        onConversionChanged: () => setState(() {}),
                      ),
                      const SizedBox(height: 12),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isNarrow = constraints.maxWidth < 460;
                          final currentStock = _buildTextField(controller: _currentStockController, label: 'Current Stock ($_recipeUom)', hint: '0', keyboardType: TextInputType.number);
                          final minPar = _buildTextField(controller: _minParController, label: 'Min Par Alert ($_recipeUom)', hint: '5000', keyboardType: TextInputType.number);
                          final idealPar = _buildTextField(controller: _idealParController, label: 'Ideal Par / Max Cap', hint: '20000', keyboardType: TextInputType.number);
                          final costField = _buildTextField(controller: _costController, label: 'Cost / $_purchaseUom (₹)', hint: '280', keyboardType: TextInputType.number, onChanged: (_) => setState(() {}));

                          if (isNarrow) {
                            return Column(
                              children: [
                                Row(children: [Expanded(child: currentStock), const SizedBox(width: 10), Expanded(child: minPar)]),
                                const SizedBox(height: 10),
                                Row(children: [Expanded(child: idealPar), const SizedBox(width: 10), Expanded(child: costField)]),
                              ],
                            );
                          }
                          return Row(
                            children: [
                              Expanded(child: currentStock),
                              const SizedBox(width: 12),
                              Expanded(child: minPar),
                              const SizedBox(width: 12),
                              Expanded(child: idealPar),
                              const SizedBox(width: 12),
                              Expanded(child: costField),
                            ],
                          );
                        },
                      ),
                      IngredientLiveHisabBanner(
                        purchaseUom: _purchaseUom,
                        recipeUom: _recipeUom,
                        conversionText: _conversionController.text,
                        costText: _costController.text,
                      ),
                      const SizedBox(height: 12),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isNarrow = constraints.maxWidth < 460;
                          final storageField = _buildTextField(
                            controller: _storageController,
                            label: 'Storage Location',
                            hint: 'Shelf A / Deep Freezer',
                          );
                          final perishableTile = Material(
                            color: Colors.transparent,
                            child: SwitchListTile(
                              title: const Text('Perishable item', style: TextStyle(fontSize: 13)),
                              subtitle: const Text('Track shelf life & expiry', style: TextStyle(fontSize: 11)),
                              value: _isPerishable,
                              activeThumbColor: const Color(0xFF10B981),
                              contentPadding: EdgeInsets.zero,
                              onChanged: (v) => setState(() => _isPerishable = v),
                            ),
                          );
                          if (isNarrow) {
                            return Column(
                              children: [
                                storageField,
                                const SizedBox(height: 6),
                                perishableTile,
                              ],
                            );
                          }
                          return Row(
                            children: [
                              Expanded(child: storageField),
                              const SizedBox(width: 16),
                              Expanded(child: perishableTile),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    OutlinedButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
                    ElevatedButton(
                      onPressed: _isSaving ? null : _saveIngredient,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                      child: _isSaving
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : Text(widget.initialIngredient == null ? 'Save Ingredient' : 'Update Ingredient'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    Widget? suffixIcon,
    ValueChanged<String>? onChanged,
  }) => IngredientFormTextField(controller: controller, label: label, hint: hint, keyboardType: keyboardType, validator: validator, suffixIcon: suffixIcon, onChanged: onChanged);



  Future<void> _saveIngredient() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      if (!_suppliersLoaded) {
        await _loadFuture;
      }
      final validSupplierId = (_suppliersLoaded &&
              _selectedSupplier.isNotEmpty &&
              _suppliers.any((s) => s.id == _selectedSupplier))
          ? _selectedSupplier
          : null;

      final sku = _codeController.text.trim().isNotEmpty && _codeController.text.trim() != 'ING-'
          ? _codeController.text.trim()
          : _generateSku(_nameController.text, _selectedCategory);

      String? finalImageUrl = (_imageUrl != null && _imageUrl!.trim().isNotEmpty) ? _imageUrl!.trim() : null;
      if (finalImageUrl != null && (finalImageUrl.startsWith('http://') || finalImageUrl.startsWith('https://'))) {
        try {
          final uploaded = await InventoryApiService.uploadIngredientFromUrl(finalImageUrl);
          if (uploaded != null && uploaded.isNotEmpty) {
            finalImageUrl = uploaded;
            _imageUrl = uploaded;
          }
        } catch (_) {}
      }

      final payload = {
        'name': _nameController.text.trim(),
        'sku': sku.isNotEmpty ? sku : 'ING-ITEM',
        'code': sku.isNotEmpty ? sku : 'ING-ITEM',
        'unit': _recipeUom,
        'recipe_uom': _recipeUom,
        'purchase_uom': _purchaseUom,
        'category_id': _selectedCategory.isNotEmpty ? _selectedCategory : null,
        'uom_conversion_factor': double.tryParse(_conversionController.text) ?? 1000.0,
        'current_stock': double.tryParse(_currentStockController.text) ?? 0.0,
        'reorder_level': double.tryParse(_minParController.text) ?? 0.0,
        'min_par_level': double.tryParse(_minParController.text) ?? 0.0,
        'ideal_par_level': double.tryParse(_idealParController.text) ?? 0.0,
        'cost_per_purchase_unit': double.tryParse(_costController.text) ?? 0.0,
        'primary_supplier_id': validSupplierId,
        'storage_location': _storageController.text.trim(),
        'storage_zone': _storageController.text.trim(),
        'is_perishable': _isPerishable,
        'image_url': finalImageUrl,
        'is_active': true,
      };

      Ingredient? saved = widget.initialIngredient != null
          ? await InventoryApiService.updateIngredient(widget.initialIngredient!.id, payload)
          : await InventoryApiService.createIngredient(payload);

      if (mounted) {
        Navigator.of(context).pop(saved);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.initialIngredient != null ? 'Ingredient updated!' : 'Ingredient created!'),
            backgroundColor: const Color(0xFF10B981),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e'), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}
