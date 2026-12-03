import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/grn_models.dart';

class GrnReceivingTable extends StatefulWidget {
  final List<GrnItemInput> items;
  final bool isDark;
  final VoidCallback onItemChanged;

  const GrnReceivingTable({
    super.key,
    required this.items,
    required this.isDark,
    required this.onItemChanged,
  });

  @override
  State<GrnReceivingTable> createState() => _GrnReceivingTableState();
}

class _GrnReceivingTableState extends State<GrnReceivingTable> {
  final Set<int> _expandedRows = {};
  final DateFormat _dateFormat = DateFormat('dd MMM yyyy');

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 580;

        return Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B).withValues(alpha: 0.35) : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(11)),
                ),
                child: isNarrow
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('DELIVERED COMMODITIES', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.3)),
                          Text(
                            '${widget.items.length} ${widget.items.length == 1 ? "item" : "items"}',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF3B82F6)),
                          ),
                        ],
                      )
                    : const Row(
                        children: [
                          Expanded(flex: 5, child: Text('ITEM / COMMODITY', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                          SizedBox(width: 8),
                          Expanded(flex: 2, child: Text('ORDERED', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                          SizedBox(width: 8),
                          Expanded(flex: 2, child: Text('RECEIVED QTY', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF10B981)))),
                          SizedBox(width: 8),
                          Expanded(flex: 2, child: Text('ACTUAL PRICE (₹)', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                          SizedBox(width: 8),
                          Expanded(flex: 2, child: Text('INVOICE GST %', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFF59E0B)))),
                          SizedBox(width: 8),
                          Expanded(flex: 3, child: Text('LINE TOTAL (₹)', textAlign: TextAlign.right, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                          SizedBox(width: 32),
                        ],
                      ),
              ),
              if (widget.items.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                  child: Text(
                    'Select a Purchase Order above or add items to record delivery',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    children: widget.items.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final item = entry.value;
                      final isExpanded = _expandedRows.contains(idx);
                      final hasRejection = item.quantityRejected > 0;
                      final hasBatch = item.batchController.text.trim().isNotEmpty || item.expiryDate != null;

                      final itemTitleBlock = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.ingredientName,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (hasRejection || hasBatch)
                            Wrap(
                              spacing: 6,
                              children: [
                                if (hasRejection)
                                  Text(
                                    'Rejected: ${item.quantityRejected} ${item.unit}',
                                    style: const TextStyle(fontSize: 10, color: Colors.orange, fontWeight: FontWeight.bold),
                                  ),
                                if (hasBatch)
                                  Text(
                                    'Batch: ${item.batchController.text.isNotEmpty ? item.batchController.text : "Tracked"}',
                                    style: const TextStyle(fontSize: 10, color: Colors.blueGrey),
                                  ),
                              ],
                            ),
                        ],
                      );

                      final receivedField = TextFormField(
                        controller: item.receivedQtyController,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF10B981)),
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                        ),
                        onChanged: (_) => widget.onItemChanged(),
                      );

                      final priceField = TextFormField(
                        controller: item.unitPriceController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        decoration: InputDecoration(
                          isDense: true,
                          prefixText: '₹ ',
                          suffixText: '/${item.unit}',
                          suffixStyle: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                        ),
                        onChanged: (_) => widget.onItemChanged(),
                      );

                      final gstDropdown = DropdownButtonFormField<double>(
                        initialValue: item.taxRate,
                        isExpanded: true,
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                        ),
                        items: const [
                          DropdownMenuItem(value: 0.0, child: Text('0%', style: TextStyle(fontSize: 12))),
                          DropdownMenuItem(value: 5.0, child: Text('5%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                          DropdownMenuItem(value: 12.0, child: Text('12%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                          DropdownMenuItem(value: 18.0, child: Text('18%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                          DropdownMenuItem(value: 28.0, child: Text('28%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                        ],
                        onChanged: (v) {
                          item.taxRate = v ?? 0.0;
                          widget.onItemChanged();
                        },
                      );

                      final totalLabel = Text(
                        '₹${item.totalPrice == item.totalPrice.roundToDouble() ? item.totalPrice.toInt().toString() : item.totalPrice.toStringAsFixed(2)}',
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF10B981)),
                      );

                      final expandBtn = IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                        icon: Icon(
                          isExpanded ? Icons.expand_less : Icons.expand_more,
                          size: 18,
                          color: (hasRejection || hasBatch) ? const Color(0xFF10B981) : Colors.grey,
                        ),
                        tooltip: 'Quality Control, Rejection & Batch (FEFO)',
                        onPressed: () {
                          setState(() {
                            if (isExpanded) {
                              _expandedRows.remove(idx);
                            } else {
                              _expandedRows.add(idx);
                            }
                          });
                        },
                      );

                      final rejectedField = TextFormField(
                        controller: item.rejectedQtyController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(fontSize: 12, color: Colors.orange, fontWeight: FontWeight.bold),
                        decoration: InputDecoration(
                          labelText: 'Dock Rejected',
                          isDense: true,
                          suffixText: item.unit,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        ),
                        onChanged: (_) {
                          widget.onItemChanged();
                          setState(() {});
                        },
                      );

                      final reasonField = TextFormField(
                        controller: item.rejectionReasonController,
                        style: const TextStyle(fontSize: 12),
                        decoration: InputDecoration(
                          labelText: 'Rejection Reason (Audit Trail)',
                          hintText: 'e.g. Broken seal, temperature breach',
                          isDense: true,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        ),
                      );

                      final batchField = TextFormField(
                        controller: item.batchController,
                        style: const TextStyle(fontSize: 12),
                        decoration: InputDecoration(
                          labelText: 'Batch / Lot #',
                          hintText: 'e.g. BATCH-NOV16',
                          isDense: true,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        ),
                        onChanged: (_) => setState(() {}),
                      );

                      final expiryBtn = InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: item.expiryDate ?? DateTime.now().add(const Duration(days: 30)),
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 1800)),
                          );
                          if (picked != null) {
                            setState(() => item.expiryDate = picked);
                            widget.onItemChanged();
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF0F172A) : Colors.white,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.event_available, size: 14, color: Color(0xFF10B981)),
                              const SizedBox(width: 4),
                              Text(
                                item.expiryDate != null ? _dateFormat.format(item.expiryDate!) : 'Expiry (FEFO)',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: item.expiryDate != null ? FontWeight.bold : FontWeight.normal,
                                  color: item.expiryDate != null ? const Color(0xFF10B981) : Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF0F172A) : Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: hasRejection
                                ? Colors.orange.withValues(alpha: 0.5)
                                : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                          ),
                        ),
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              child: isNarrow
                                  ? Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(child: itemTitleBlock),
                                            const SizedBox(width: 6),
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.end,
                                              children: [
                                                Text('Ord: ${item.orderedQty.toStringAsFixed(1)} ${item.unit}', style: const TextStyle(fontSize: 10.5, color: Colors.grey)),
                                                totalLabel,
                                              ],
                                            ),
                                            expandBtn,
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Expanded(
                                              flex: 2,
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  const Text('RECEIVED', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Color(0xFF10B981))),
                                                  const SizedBox(height: 3),
                                                  receivedField,
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              flex: 3,
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  const Text('PRICE', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Colors.grey)),
                                                  const SizedBox(height: 3),
                                                  priceField,
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              flex: 2,
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  const Text('GST %', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Color(0xFFF59E0B))),
                                                  const SizedBox(height: 3),
                                                  gstDropdown,
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    )
                                  : Row(
                                      children: [
                                        Expanded(flex: 5, child: itemTitleBlock),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          flex: 2,
                                          child: Text(
                                            '${item.orderedQty.toStringAsFixed(1)} ${item.unit}',
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(flex: 2, child: receivedField),
                                        const SizedBox(width: 8),
                                        Expanded(flex: 2, child: priceField),
                                        const SizedBox(width: 8),
                                        Expanded(flex: 2, child: gstDropdown),
                                        const SizedBox(width: 8),
                                        Expanded(flex: 3, child: totalLabel),
                                        expandBtn,
                                      ],
                                    ),
                            ),
                            if (isExpanded)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF1E293B).withValues(alpha: 0.5) : const Color(0xFFF1F5F9),
                                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(8)),
                                  border: Border(top: BorderSide(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0), width: 0.5)),
                                ),
                                child: isNarrow
                                    ? Column(
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(child: rejectedField),
                                              const SizedBox(width: 8),
                                              Expanded(child: batchField),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          reasonField,
                                          const SizedBox(height: 8),
                                          Align(alignment: Alignment.centerLeft, child: expiryBtn),
                                        ],
                                      )
                                    : Row(
                                        children: [
                                          SizedBox(width: 110, child: rejectedField),
                                          const SizedBox(width: 10),
                                          Expanded(flex: 3, child: reasonField),
                                          const SizedBox(width: 10),
                                          Expanded(flex: 2, child: batchField),
                                          const SizedBox(width: 10),
                                          expiryBtn,
                                        ],
                                      ),
                              ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
