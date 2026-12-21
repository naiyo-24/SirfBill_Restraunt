import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../services/auth_service.dart';
import '../../services/tenant_service.dart';
import '../../services/windows_auto_updater.dart';
import '../../services/app_session_manager.dart';
import 'widgets/role_login_feature_panel.dart';
import 'widgets/role_login_form_card.dart';
import 'widgets/branch_subscription_expired_dialog.dart';
import 'widgets/tenant_selection_dialog.dart';
import '../home/widgets/hardware_store_dialog.dart';

class RoleLoginScreen extends ConsumerStatefulWidget {
  final String roleName;
  final Color themeColor;
  final String nextRoute;

  const RoleLoginScreen({
    super.key,
    required this.roleName,
    required this.themeColor,
    required this.nextRoute,
  });

  @override
  ConsumerState<RoleLoginScreen> createState() => _RoleLoginScreenState();
}

class _RoleLoginScreenState extends ConsumerState<RoleLoginScreen> {
  bool _isLoading = false;
  bool _isCheckingUpdate = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        WindowsAutoUpdater.checkAndShowUpdateIfAvailable(context);
        _checkAndInitializeTenantContext();
      }
    });
  }

  /// Check for tenant context on desktop/mobile; show dialog if missing
  Future<void> _checkAndInitializeTenantContext() async {
    if (kIsWeb) return; // Web extracts tenant from URL automatically in ApiClient

    final hasTenant = await TenantService.hasTenantContext();
    if (!hasTenant && mounted) {
      final result = await TenantSelectionDialog.show(context);
      if (result != null) {
        // Tenant saved, user can proceed
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tenant context saved! Please login.'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  Future<void> _manualCheckUpdate() async {
    setState(() => _isCheckingUpdate = true);
    try {
      await WindowsAutoUpdater.checkAndShowUpdateIfAvailable(
        context,
        showFeedbackWhenLatest: true,
      );
    } finally {
      if (mounted) setState(() => _isCheckingUpdate = false);
    }
  }

  /// Optional: Add tenant change option in settings/menu
  Future<void> _changeTenant() async {
    final newTenant = await TenantSelectionDialog.show(context);
    if (newTenant != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Tenant changed to: $newTenant')),
      );
    }
  }

  Future<void> _login(String rawEmail, String rawPass) async {
    setState(() => _isLoading = true);

    try {
      final success = await AuthService.loginForModule(rawEmail, rawPass, widget.roleName);
      if (success && mounted) {
        AppSessionManager.invalidateProviders(ref: ref);
        context.go(widget.nextRoute);
      }
    } catch (e) {
      if (mounted) {
        if (e is BranchSubscriptionExpiredException) {
          BranchSubscriptionExpiredDialog.show(
            context,
            outletId: e.outletId,
            outletName: e.outletName,
            message: e.message,
            onRenewed: () => _login(rawEmail, rawPass),
          );
        } else {
          final errStr = e.toString().replaceAll('Exception: ', '').trim();
          final isSubExp = errStr.toLowerCase().contains('subscription') ||
              errStr.toLowerCase().contains('unpaid') ||
              errStr.toLowerCase().contains('license');
          if (isSubExp) {
            BranchSubscriptionExpiredDialog.show(
              context,
              message: errStr,
              onRenewed: () => _login(rawEmail, rawPass),
            );
          } else {
            _showModernErrorDialog(context, errStr);
          }
        }
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showModernErrorDialog(BuildContext context, String message) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subtitleColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 380),
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.12),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.error_outline_rounded, color: Color(0xFFEF4444), size: 28),
              ),
              const SizedBox(height: 14),
              Text(
                'Login Failed',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                style: TextStyle(fontSize: 12.5, color: subtitleColor, height: 1.4),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 42,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E293B),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Try Again', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isWeb = size.width > 900;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final shaderColor = isDark ? const Color(0xFF0F172A) : Colors.white;

    return Stack(
      children: [
        Positioned.fill(child: Container(color: scaffoldBg)),
        Positioned.fill(
          child: ShaderMask(
            shaderCallback: (rect) => LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [shaderColor, shaderColor.withValues(alpha: 0.2)],
              stops: const [0.4, 1.0],
            ).createShader(rect),
            blendMode: BlendMode.dstOut,
            child: Image.asset(
              'assets/back.png',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  Container(color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0)),
            ),
          ),
        ),
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  scaffoldBg.withValues(alpha: 0.95),
                  scaffoldBg.withValues(alpha: 0.6),
                ],
              ),
            ),
          ),
        ),
        Scaffold(
          backgroundColor: Colors.transparent,
          body: Column(
            children: [
              _buildTopBar(isWeb),
              Expanded(child: isWeb ? _buildWebLayout() : _buildMobileLayout()),
              if (isWeb) _buildWebFooter(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTopBar(bool isWeb) {
    return FutureBuilder<String?>(
      future: TenantService.getTenantName(),
      builder: (context, snapshot) {
        final tenantName = snapshot.data;
        return Container(
          color: widget.themeColor,
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 4,
            bottom: 8,
            left: isWeb ? 24 : 12,
            right: isWeb ? 24 : 12,
          ),
          child: Row(
            children: [
              if (isWeb)
                TextButton.icon(
                  onPressed: () {
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    } else {
                      context.go('/dashboard');
                    }
                  },
                  icon: const Icon(Icons.arrow_back, color: Colors.white, size: 18),
                  label: const Text('Back', style: TextStyle(color: Colors.white)),
                )
              else
                IconButton(
                  onPressed: () {
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    } else {
                      context.go('/dashboard');
                    }
                  },
                  icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
                  tooltip: 'Back',
                ),
              const SizedBox(width: 4),
              if (!kIsWeb) ...[
                if (tenantName != null)
                  Chip(
                    label: Text(
                      '📍 $tenantName',
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    avatar: const Icon(Icons.restaurant_menu, size: 14, color: Colors.white),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  ),
                const SizedBox(width: 4),
              ],
              Expanded(
                child: Text(
                  '${widget.roleName} Login',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: isWeb ? 16 : 15),
                  overflow: TextOverflow.ellipsis,
                  textAlign: isWeb ? TextAlign.center : TextAlign.start,
                ),
              ),
              TextButton.icon(
                onPressed: () => HardwareStoreDialog.show(context),
                icon: const Icon(Icons.storefront_rounded, color: Colors.white, size: 16),
                label: Text(
                  isWeb ? 'Buy Hardware' : 'Store',
                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                ),
                style: TextButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.18),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              if (!kIsWeb) ...[
                const SizedBox(width: 4),
                // Tenant change button
                TextButton.icon(
                  onPressed: _changeTenant,
                  icon: const Icon(Icons.business_rounded, color: Colors.white, size: 14),
                  label: const Text(
                    'Switch',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.15),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                const SizedBox(width: 4),
                TextButton.icon(
                  onPressed: _isCheckingUpdate ? null : _manualCheckUpdate,
                  icon: _isCheckingUpdate
                      ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.system_update_alt_rounded, color: Colors.white, size: 16),
                  label: Text(
                    _isCheckingUpdate ? 'Checking...' : 'Updates',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.15),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildWebLayout() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 64.0, vertical: 16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 1,
                  child: RoleLoginFeaturePanel(
                    roleName: widget.roleName,
                    themeColor: widget.themeColor,
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Align(
                    alignment: Alignment.center,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 400),
                      child: RoleLoginFormCard(
                        roleName: widget.roleName,
                        themeColor: widget.themeColor,
                        isLoading: _isLoading,
                        onLogin: _login,
                        onCheckUpdate: _manualCheckUpdate,
                        isCheckingUpdate: _isCheckingUpdate,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileLayout() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompactHeight = constraints.maxHeight < 580 || isKeyboardOpen;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: SingleChildScrollView(
              physics: isCompactHeight ? const ClampingScrollPhysics() : const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: isCompactHeight ? 6.0 : 16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!isCompactHeight) ...[
                    Image.asset(isDark ? 'assets/LOGO_DM.png' : 'assets/LOGO.png', height: 58, fit: BoxFit.contain),
                    const SizedBox(height: 14),
                  ],
                  RoleLoginFormCard(
                    roleName: widget.roleName,
                    themeColor: widget.themeColor,
                    isLoading: _isLoading,
                    isMobile: true,
                    isCompactHeight: isCompactHeight,
                    onLogin: _login,
                    onCheckUpdate: _manualCheckUpdate,
                    isCheckingUpdate: _isCheckingUpdate,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWebFooter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            '© 2026 Sirfbill Restaurant • Naiyo24',
            style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
          ),
          InkWell(
            onTap: () => HardwareStoreDialog.show(context),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.storefront_rounded, size: 14, color: Color(0xFF10B981)),
                SizedBox(width: 4),
                Text(
                  'Need Hardware? Buy Thermal Printers & KOT Displays',
                  style: TextStyle(
                    color: Color(0xFF10B981),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ],
            ),
          ),
          const Text(
            'Smart Restaurant POS & Operations',
            style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
          ),
        ],
      ),
    );
  }
}
