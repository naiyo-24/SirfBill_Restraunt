/// Tenant Selection Dialog for Desktop (.exe) and Mobile (.apk) deployments
library;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../services/tenant_service.dart';

class TenantSelectionDialog extends StatefulWidget {
  final VoidCallback? onTenantSelected;

  const TenantSelectionDialog({super.key, this.onTenantSelected});

  static Future<String?> show(BuildContext context, {VoidCallback? onTenantSelected}) {
    return showDialog<String?>(
      context: context,
      barrierDismissible: false,
      builder: (context) => TenantSelectionDialog(onTenantSelected: onTenantSelected),
    );
  }

  @override
  State<TenantSelectionDialog> createState() => _TenantSelectionDialogState();
}

class _TenantSelectionDialogState extends State<TenantSelectionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _subdomainCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSavedTenant();
  }

  Future<void> _loadSavedTenant() async {
    final prefs = await SharedPreferences.getInstance();
    final subdomain = prefs.getString('tenant_subdomain');
    final name = prefs.getString('tenant_name');

    if (subdomain != null && subdomain.isNotEmpty) {
      _subdomainCtrl.text = subdomain;
    }
    if (name != null && name.isNotEmpty) {
      _nameCtrl.text = name;
    }
  }

  @override
  void dispose() {
    _subdomainCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveTenant() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);

    try {
      final subdomain = _subdomainCtrl.text.trim().toLowerCase();
      final name = _nameCtrl.text.trim();

      await TenantService.setTenantContext(subdomain: subdomain, name: name);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tenant context saved successfully!'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.of(context).pop(subdomain);
        widget.onTenantSelected?.call();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }


  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;

    return AlertDialog(
      backgroundColor: cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Icon(Icons.business_outlined, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          const Text('Select Restaurant'),
        ],
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _subdomainCtrl,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'Restaurant ID / Subdomain',
                hintText: 'e.g., my_restaurant',
                prefixIcon: const Icon(Icons.storefront),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.content_copy),
                  onPressed: () {
                    Clipboard.setData(const ClipboardData(text: ''));
                  },
                ),
              ),
              validator: (v) => v!.isEmpty ? 'Enter Restaurant ID' : null,
              onFieldSubmitted: (_) => _saveTenant(),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Restaurant Name (Optional)',
                hintText: 'Display name',
                prefixIcon: Icon(Icons.title),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton.icon(
          onPressed: _isLoading ? null : _saveTenant,
          icon: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.save),
          label: const Text('Save'),
        ),
      ],
    );
  }
}