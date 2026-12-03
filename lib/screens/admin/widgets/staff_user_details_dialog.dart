import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../services/admin_staff_service.dart';
import '../../../services/shop_service.dart';
import '../../../widgets/app_toast.dart';

/// Displays account metadata, branch assignment, and role permissions for a staff user.
class StaffUserDetailsDialog extends StatelessWidget {
  final RestaurantStaffUser user;
  final List<Shop> branches;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const StaffUserDetailsDialog({
    super.key,
    required this.user,
    this.branches = const [],
    this.onEdit,
    this.onDelete,
  });

  static Future<void> show(
    BuildContext context, {
    required RestaurantStaffUser user,
    List<Shop> branches = const [],
    VoidCallback? onEdit,
    VoidCallback? onDelete,
  }) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => StaffUserDetailsDialog(
        user: user,
        branches: branches,
        onEdit: onEdit,
        onDelete: onDelete,
      ),
    );
  }

  static Color roleColorFor(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return const Color(0xFF6366F1);
      case 'manager':
        return const Color(0xFF8B5CF6);
      case 'chef':
      case 'kitchen':
        return const Color(0xFFF97316);
      case 'inventory':
        return const Color(0xFF3B82F6);
      case 'waiter':
        return const Color(0xFFEC4899);
      default:
        return const Color(0xFF10B981);
    }
  }

  static String _roleTitle(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return 'Super Admin';
      case 'manager':
        return 'Store Manager';
      case 'chef':
      case 'kitchen':
        return 'Kitchen Chef (KDS)';
      case 'inventory':
        return 'Inventory Manager';
      case 'waiter':
        return 'Waiter / Captain';
      case 'cashier':
        return 'Billing Cashier';
      default:
        return role.toUpperCase();
    }
  }

  static List<String> _rolePermissions(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return const [
          'Full multi-outlet & branch control',
          'Create, edit & manage all staff roles',
          'Access POS billing, Kitchen KDS, Inventory & CRM',
          'View Executive Financial Reports & Subscriptions',
        ];
      case 'manager':
        return const [
          'Manage outlet daily POS & table operations',
          'Access CRM guests, Khata & Executive Reports',
          'Approve stock audits, wastage & attendance logs',
        ];
      case 'chef':
      case 'kitchen':
        return const [
          'View live Kitchen Display System (KDS) tickets',
          'Update KOT preparation & Food Ready status',
          'Monitor dish prep queue & kitchen timings',
        ];
      case 'inventory':
        return const [
          'Manage raw ingredients, recipes & par levels',
          'Create Purchase Orders & verify GRN receipts',
          'Log wastage, spoilage & physical stock audits',
        ];
      case 'waiter':
        return const [
          'Create dine-in & takeaway customer orders',
          'Manage table assignments & order modifications',
          'Send instant KOT tickets to kitchen display',
        ];
      case 'cashier':
      default:
        return const [
          'Operate POS Billing Counter & print receipts',
          'Settle Cash, UPI, Card & split payments',
          'Hold/recall bills & manage counter transactions',
        ];
    }
  }

  String _resolveBranchDisplay() {
    if (user.branchId != null && user.branchId!.isNotEmpty) {
      for (final b in branches) {
        if (b.id == user.branchId) {
          return '${b.name} (${b.code})';
        }
      }
    }
    if (user.branchName != null && user.branchName!.trim().isNotEmpty) {
      return user.branchName!.trim();
    }
    if (user.branchId != null && user.branchId!.trim().isNotEmpty) {
      return user.branchId!.trim();
    }
    return 'All Branches / Global';
  }

  void _copyValue(BuildContext context, String label, String value) {
    Clipboard.setData(ClipboardData(text: value));
    AppToast.info(context, '$label copied to clipboard');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final panelBg = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subtitleColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    final roleColor = roleColorFor(user.role);
    final roleTitle = _roleTitle(user.role);
    final permissions = _rolePermissions(user.role);
    final branchDisplay = _resolveBranchDisplay();
    final phoneDisplay = (user.phone != null && user.phone!.trim().isNotEmpty)
        ? user.phone!.trim()
        : 'Not provided';
    final canDelete = onDelete != null && user.role.toLowerCase() != 'admin';

    return Dialog(
      backgroundColor: bg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: roleColor.withValues(alpha: 0.15),
                    child: Text(
                      user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: roleColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: roleColor.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                roleTitle.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: roleColor,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: (user.isActive ? const Color(0xFF10B981) : const Color(0xFFEF4444))
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                user.isActive ? 'ACTIVE' : 'INACTIVE',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: user.isActive ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded, color: subtitleColor),
                    tooltip: 'Close',
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Divider(height: 1, color: borderColor),
              const SizedBox(height: 16),

              // Account Details Section
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: panelBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  children: [
                    _buildDetailRow(
                      context,
                      icon: Icons.badge_outlined,
                      label: 'Username / Login ID',
                      value: user.username.isNotEmpty ? user.username : 'N/A',
                      textColor: textColor,
                      subtitleColor: subtitleColor,
                      canCopy: user.username.isNotEmpty,
                      onCopy: () => _copyValue(context, 'Username', user.username),
                    ),
                    const SizedBox(height: 10),
                    _buildDetailRow(
                      context,
                      icon: Icons.phone_outlined,
                      label: 'Phone Number',
                      value: phoneDisplay,
                      textColor: textColor,
                      subtitleColor: subtitleColor,
                      canCopy: user.phone != null && user.phone!.trim().isNotEmpty,
                      onCopy: () => _copyValue(context, 'Phone number', phoneDisplay),
                    ),
                    const SizedBox(height: 10),
                    _buildDetailRow(
                      context,
                      icon: Icons.storefront_outlined,
                      label: 'Assigned Outlet',
                      value: branchDisplay,
                      textColor: textColor,
                      subtitleColor: subtitleColor,
                    ),
                    const SizedBox(height: 10),
                    _buildDetailRow(
                      context,
                      icon: Icons.admin_panel_settings_outlined,
                      label: 'Security Role',
                      value: '$roleTitle (${user.role.toUpperCase()})',
                      textColor: textColor,
                      subtitleColor: subtitleColor,
                    ),
                    if (user.id.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _buildDetailRow(
                        context,
                        icon: Icons.fingerprint_rounded,
                        label: 'Staff ID',
                        value: user.id,
                        textColor: textColor,
                        subtitleColor: subtitleColor,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Permissions Overview
              Text(
                'ROLE ACCESS & PERMISSIONS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                  color: subtitleColor,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: roleColor.withValues(alpha: isDark ? 0.1 : 0.06),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: roleColor.withValues(alpha: 0.25)),
                ),
                child: Column(
                  children: permissions
                      .map(
                        (perm) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.check_circle_rounded, size: 15, color: roleColor),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  perm,
                                  style: TextStyle(fontSize: 12.5, color: textColor, height: 1.3),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 18),

              // Actions Row
              Row(
                children: [
                  if (canDelete) ...[
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        onDelete!();
                      },
                      icon: const Icon(Icons.delete_outline_rounded, size: 16),
                      label: const Text('Delete'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFEF4444),
                        side: const BorderSide(color: Color(0xFFEF4444)),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                  if (onEdit != null) ...[
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        onEdit!();
                      },
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('Edit Staff'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6366F1),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 0,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color textColor,
    required Color subtitleColor,
    bool canCopy = false,
    VoidCallback? onCopy,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 16, color: subtitleColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: subtitleColor),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: textColor),
              ),
            ],
          ),
        ),
        if (canCopy && onCopy != null)
          IconButton(
            icon: Icon(Icons.copy_rounded, size: 15, color: subtitleColor),
            tooltip: 'Copy $label',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            onPressed: onCopy,
          ),
      ],
    );
  }
}
