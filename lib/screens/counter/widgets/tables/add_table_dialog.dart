import 'package:flutter/material.dart';
import '../../../../models/restaurant_pos_models.dart';

class AddTableDialog extends StatefulWidget {
  final List<String>? existingFloors;
  final DiningTable? initialTable;
  final ValueChanged<({String label, int capacity, String floor})> onSave;

  const AddTableDialog({
    super.key,
    this.existingFloors,
    this.initialTable,
    required this.onSave,
  });

  @override
  State<AddTableDialog> createState() => _AddTableDialogState();
}

class _AddTableDialogState extends State<AddTableDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _labelController;
  late final TextEditingController _customFloorController;
  late int _capacity;
  late String _selectedFloor;
  bool _isCustomFloor = false;

  @override
  void initState() {
    super.initState();
    _labelController = TextEditingController(text: widget.initialTable?.label ?? '');
    _capacity = widget.initialTable?.capacity ?? 4;
    _customFloorController = TextEditingController();

    final floors = (widget.existingFloors ?? [])
        .where((f) => f != 'All Floors' && f.trim().isNotEmpty)
        .toList();

    final targetFloor = widget.initialTable?.floor ?? '';

    if (targetFloor.isNotEmpty) {
      if (floors.contains(targetFloor)) {
        _selectedFloor = targetFloor;
        _isCustomFloor = false;
      } else {
        _selectedFloor = '';
        _isCustomFloor = true;
        _customFloorController.text = targetFloor;
      }
    } else if (floors.isNotEmpty) {
      _selectedFloor = floors.first;
      _isCustomFloor = false;
    } else {
      _selectedFloor = '';
      _isCustomFloor = true;
    }
  }

  @override
  void dispose() {
    _labelController.dispose();
    _customFloorController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (_formKey.currentState?.validate() ?? false) {
      final hasExisting = (widget.existingFloors ?? [])
          .any((f) => f != 'All Floors' && f.trim().isNotEmpty);
      final finalFloor = (!hasExisting || _isCustomFloor)
          ? _customFloorController.text.trim()
          : _selectedFloor;

      widget.onSave((
        label: _labelController.text.trim(),
        capacity: _capacity,
        floor: finalFloor,
      ));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEdit = widget.initialTable != null;

    final bgColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final surfaceColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    final uniqueFloors = (widget.existingFloors ?? [])
        .where((f) => f != 'All Floors' && f.trim().isNotEmpty)
        .toSet();

    if (uniqueFloors.isNotEmpty && !_isCustomFloor && !uniqueFloors.contains(_selectedFloor)) {
      _selectedFloor = uniqueFloors.first;
    }

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: bgColor,
      elevation: 20,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        width: 480,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.08),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Modal Header
            Container(
              padding: const EdgeInsets.fromLTRB(22, 18, 16, 18),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: borderColor, width: 1)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF10B981), Color(0xFF059669)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF10B981).withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      isEdit ? Icons.edit_calendar_rounded : Icons.table_restaurant_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEdit ? 'Update Dining Table' : 'Add New Dining Table',
                          style: TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                            color: textPrimary,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isEdit ? 'Modify table code, floor area or seating capacity' : 'Configure table details for floor layout and QR dining',
                          style: TextStyle(fontSize: 11.5, color: textSecondary, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close_rounded, size: 20, color: textSecondary),
                    style: IconButton.styleFrom(
                      backgroundColor: surfaceColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.all(6),
                    ),
                  ),
                ],
              ),
            ),

            // Modal Body
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 20, 22, 16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Table Name / Code Field
                      _buildSectionLabel(
                        label: 'Table Name / Code',
                        tooltip: 'Short code shown on POS & guest QR',
                        isRequired: true,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                      ),
                      const SizedBox(height: 7),
                      TextFormField(
                        controller: _labelController,
                        validator: (val) => val == null || val.trim().isEmpty ? 'Please enter a name (e.g. T13, VIP-1)' : null,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary),
                        decoration: InputDecoration(
                          hintText: 'e.g. T13, VIP-1, Window 2, Rooftop 4',
                          hintStyle: TextStyle(fontSize: 12.5, color: textSecondary.withValues(alpha: 0.7)),
                          filled: true,
                          fillColor: surfaceColor,
                          prefixIcon: const Icon(Icons.tag_rounded, size: 18, color: Color(0xFF10B981)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF10B981), width: 1.5)),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Floor / Dining Area
                      _buildSectionLabel(
                        label: 'Floor / Dining Area',
                        tooltip: 'Group tables by physical section',
                        isRequired: true,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                      ),
                      const SizedBox(height: 7),
                      if (uniqueFloors.isEmpty)
                        TextFormField(
                          controller: _customFloorController,
                          validator: (val) => (val == null || val.trim().isEmpty) ? 'Please enter floor name (e.g. Ground Floor, AC Hall)' : null,
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary),
                          decoration: InputDecoration(
                            hintText: 'e.g. Ground Floor, 1st Floor, AC Hall',
                            hintStyle: TextStyle(fontSize: 12.5, color: textSecondary.withValues(alpha: 0.7)),
                            filled: true,
                            fillColor: surfaceColor,
                            prefixIcon: const Icon(Icons.layers_rounded, size: 18, color: Color(0xFF10B981)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF10B981), width: 1.5)),
                          ),
                        )
                      else ...[
                        DropdownButtonFormField<String>(
                          initialValue: _isCustomFloor ? '__custom__' : _selectedFloor,
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary),
                          dropdownColor: bgColor,
                          items: [
                            ...uniqueFloors.map((f) => DropdownMenuItem(
                                  value: f,
                                  child: Row(
                                    children: [
                                      const Icon(Icons.meeting_room_outlined, size: 16, color: Color(0xFF64748B)),
                                      const SizedBox(width: 8),
                                      Text(f),
                                    ],
                                  ),
                                )),
                            const DropdownMenuItem(
                              value: '__custom__',
                              child: Row(
                                children: [
                                  Icon(Icons.add_circle_outline_rounded, size: 16, color: Color(0xFF10B981)),
                                  SizedBox(width: 8),
                                  Text('+ Add New Floor / Area', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF10B981))),
                                ],
                              ),
                            ),
                          ],
                          onChanged: (val) {
                            if (val == '__custom__') {
                              setState(() => _isCustomFloor = true);
                            } else if (val != null) {
                              setState(() {
                                _isCustomFloor = false;
                                _selectedFloor = val;
                              });
                            }
                          },
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: surfaceColor,
                            prefixIcon: const Icon(Icons.layers_rounded, size: 18, color: Color(0xFF10B981)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF10B981), width: 1.5)),
                          ),
                        ),
                        if (_isCustomFloor) ...[
                          const SizedBox(height: 10),
                          TextFormField(
                            controller: _customFloorController,
                            validator: (val) => _isCustomFloor && (val == null || val.trim().isEmpty) ? 'Please enter floor name (e.g. Rooftop)' : null,
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary),
                            decoration: InputDecoration(
                              hintText: 'Enter new floor name (e.g. Ground Floor, Rooftop, Terrace)',
                              hintStyle: TextStyle(fontSize: 12.5, color: textSecondary.withValues(alpha: 0.7)),
                              filled: true,
                              fillColor: surfaceColor,
                              prefixIcon: const Icon(Icons.add_location_alt_rounded, size: 18, color: Color(0xFF10B981)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF10B981), width: 1.5)),
                            ),
                          ),
                        ],
                      ],
                      const SizedBox(height: 18),

                      // Seating Capacity
                      _buildSectionLabel(
                        label: 'Seating Capacity',
                        tooltip: 'Guest count per table',
                        isRequired: true,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8.0,
                        runSpacing: 8.0,
                        children: [2, 4, 6, 8, 10, 12].map((cap) {
                          final isSelected = _capacity == cap;
                          return InkWell(
                            onTap: () => setState(() => _capacity = cap),
                            borderRadius: BorderRadius.circular(10),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFF10B981)
                                    : (isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9)),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected ? const Color(0xFF059669) : borderColor,
                                  width: isSelected ? 1.5 : 1,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: const Color(0xFF10B981).withValues(alpha: 0.25),
                                          blurRadius: 6,
                                          offset: const Offset(0, 2),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.people_alt_rounded,
                                    size: 14,
                                    color: isSelected ? Colors.white : textSecondary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '$cap Seater',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                      color: isSelected ? Colors.white : textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Modal Actions Footer
            Container(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 18),
              decoration: BoxDecoration(
                color: surfaceColor,
                border: Border(top: BorderSide(color: borderColor, width: 1)),
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: textSecondary,
                      side: BorderSide(color: borderColor),
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: _handleSubmit,
                    icon: Icon(isEdit ? Icons.check_circle_outline_rounded : Icons.add_circle_outline_rounded, size: 16),
                    label: Text(
                      isEdit ? 'Update Table' : 'Add Table',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shadowColor: const Color(0xFF10B981).withValues(alpha: 0.4),
                      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel({
    required String label,
    required String tooltip,
    required bool isRequired,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: textPrimary),
        ),
        if (isRequired)
          const Text(' *', style: TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.bold, fontSize: 13)),
        const SizedBox(width: 4),
        Tooltip(
          message: tooltip,
          child: Icon(Icons.info_outline_rounded, size: 13, color: textSecondary.withValues(alpha: 0.8)),
        ),
      ],
    );
  }
}
