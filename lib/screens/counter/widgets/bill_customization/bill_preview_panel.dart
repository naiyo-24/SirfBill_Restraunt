import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

class BillPreviewPanel extends StatelessWidget {
  final String previewFormat;
  final Uint8List? previewBytes;
  final bool isGenerating;
  final ValueChanged<String> onFormatChanged;
  final VoidCallback onGeneratePreview;

  const BillPreviewPanel({
    super.key,
    required this.previewFormat,
    required this.previewBytes,
    required this.isGenerating,
    required this.onFormatChanged,
    required this.onGeneratePreview,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      color: isDark ? const Color(0xFF1E293B) : Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final titleWidget = Text(
                  'Live Preview',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                  ),
                );

                final formatBadge = Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.3)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.receipt_long_rounded, size: 15, color: Color(0xFF10B981)),
                      SizedBox(width: 6),
                      Text(
                        'Thermal (80mm)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF10B981),
                        ),
                      ),
                    ],
                  ),
                );

                final generateBtn = ElevatedButton.icon(
                  onPressed: isGenerating ? null : onGeneratePreview,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Generate Preview', style: TextStyle(fontWeight: FontWeight.w600)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3B82F6),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    elevation: 0,
                  ),
                );

                if (constraints.maxWidth >= 460) {
                  return Row(
                    children: [
                      Expanded(child: titleWidget),
                      formatBadge,
                      const SizedBox(width: 12),
                      generateBtn,
                    ],
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: titleWidget),
                        const SizedBox(width: 8),
                        formatBadge,
                      ],
                    ),
                    const SizedBox(height: 12),
                    generateBtn,
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            Expanded(
              child: previewBytes == null
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'Click "Generate Preview" to see the bill format',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    )
                  : PdfPreview(
                      build: (format) async => previewBytes!,
                      canChangePageFormat: false,
                      canChangeOrientation: false,
                      canDebug: false,
                      allowPrinting: false,
                      allowSharing: false,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
