import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/theme_provider.dart';
import '../../services/windows_auto_updater.dart';
import '../../widgets/restaurant_module_card.dart';
import '../../widgets/exit_confirmation_dialog.dart';
import 'widgets/dashboard_components.dart';
import 'widgets/hardware_promo_banner.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  bool _isCheckingUpdate = false;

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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        WindowsAutoUpdater.checkAndShowUpdateIfAvailable(context);
      }
    });
  }

  final List<ModuleCardData> _modules = const [
    ModuleCardData(
      indexText: '01',
      title: 'Restaurant POS',
      description: 'Billing, dine-in, takeaway and payments.',
      icon: Icons.restaurant_menu_rounded,
      primaryColor: Color(0xFF10B981), // Emerald green
      nextRoute: '/counter/billing',
    ),
    ModuleCardData(
      indexText: '02',
      title: 'Kitchen Display',
      description: 'Manage KOTs and live kitchen orders.',
      icon: Icons.soup_kitchen_rounded,
      primaryColor: Color(0xFFF97316), // Warm orange
      nextRoute: '/kitchen',
      isComingSoon: false,
    ),
    ModuleCardData(
      indexText: '03',
      title: 'Inventory & Purchase',
      description: 'Ingredients, recipes, suppliers and stock.',
      icon: Icons.inventory_2_rounded,
      primaryColor: Color(0xFF3B82F6), // Blue
      nextRoute: '/inventory',
    ),
    ModuleCardData(
      indexText: '04',
      title: 'CRM & Reports',
      description: 'Customers, loyalty and sales performance.',
      icon: Icons.groups_rounded,
      primaryColor: Color(0xFF8B5CF6), // Royal purple
      nextRoute: '/crm',
    ),
    ModuleCardData(
      indexText: '05',
      title: 'Waiter / Captain',
      description: 'Table order taking & automated KOT dispatch.',
      icon: Icons.room_service_rounded,
      primaryColor: Color(0xFFF59E0B), // Amber
      nextRoute: '/waiter',
    ),
    ModuleCardData(
      indexText: '06',
      title: 'Admin Panel',
      description: 'Manage outlets, branches, staff roles and users.',
      icon: Icons.admin_panel_settings_rounded,
      primaryColor: Color(0xFF6366F1), // Indigo
      nextRoute: '/admin',
    ),
  ];

  Future<void> _onModuleSelected(ModuleCardData module, bool isDark) async {
    if (module.isComingSoon) {
      showDialog(
        context: context,
        builder: (context) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            width: 400,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.soup_kitchen_rounded, size: 48, color: module.primaryColor),
                const SizedBox(height: 24),
                Text(
                  'Kitchen Display (KDS)',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'KDS live board and station management are being connected for Phase 3.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 28),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: module.primaryColor,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Got it'),
                ),
              ],
            ),
          ),
        ),
      );
    } else {
      if (mounted) {
        final encodedRole = Uri.encodeComponent(module.title);
        final encodedRoute = Uri.encodeComponent(module.nextRoute);
        context.push(
          '/role_login?roleName=$encodedRole&nextRoute=$encodedRoute',
          extra: {
            'roleName': module.title,
            'themeColor': module.primaryColor,
            'nextRoute': module.nextRoute,
          },
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeMode.dark;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        ExitConfirmationDialog.show(
          context: context,
          title: 'Exit SirfBill?',
          message: 'Are you sure you want to close and exit the application?',
          confirmText: 'Exit App',
          icon: Icons.power_settings_new_rounded,
        ).then((confirmed) {
          if (confirmed) {
            SystemNavigator.pop();
          }
        });
      },
      child: Scaffold(
        backgroundColor: isDark
            ? const Color(0xFF0B132B)
            : const Color(0xFFF1F8F5),
        body: SafeArea(
          child: CustomPaint(
            painter: DotGridPainter(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : const Color(0xFFD1E8DE),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final screenWidth = constraints.maxWidth;
                final screenHeight = constraints.maxHeight;
                final isWeb = screenWidth > 900;
                final isMobile = screenWidth < 500;
                final isTablet = screenWidth >= 500 && screenWidth <= 1100;
                final isCompactHeight = screenHeight < 720;

                return SingleChildScrollView(
                  physics: (isMobile || isCompactHeight || screenWidth < 700)
                      ? const ClampingScrollPhysics()
                      : const NeverScrollableScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: screenHeight),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // 1. Top Bar: Update button + Server config + Theme toggle
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: isWeb ? 48.0 : (isMobile ? 12.0 : 16.0),
                            vertical: isMobile ? 4.0 : (isTablet ? 6.0 : (isCompactHeight ? 6.0 : 12.0)),
                          ),
                          child: DashboardTopBar(
                            isDark: isDark,
                            isMobile: isMobile,
                            isCheckingUpdate: _isCheckingUpdate,
                            onCheckUpdate: _manualCheckUpdate,
                            onToggleTheme: () => ref.read(themeProvider.notifier).toggleTheme(),
                          ),
                        ),

                        // 2. Center Content: Logo, Welcome Title & 6-Module Grid
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: isWeb ? 36.0 : (isMobile ? 12.0 : 16.0),
                            vertical: isMobile ? 2.0 : (isTablet ? 4.0 : (isCompactHeight ? 8.0 : 16.0)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              DashboardHeader(
                                isDark: isDark,
                                isMobile: isMobile,
                                isTablet: isTablet,
                                isWeb: isWeb,
                                isCompactHeight: isCompactHeight,
                              ),
                              SizedBox(height: isMobile ? 10 : (isTablet ? (isCompactHeight ? 12 : 18) : (isCompactHeight ? 24 : 36))),

                              // Responsive Cards Grid: 6 Cards in 1 Row on Desktop, 3x2 on Tablet, 2x3 on Mobile
                              Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 1560),
                                  child: LayoutBuilder(
                                    builder: (context, cardConstraints) {
                                      final width = cardConstraints.maxWidth;

                                      if (width < 580) {
                                        final singleColumn = width < 310;
                                        const gap = 8.0;
                                        final cardW = singleColumn ? width : (width - gap) / 2;
                                        return Wrap(
                                          spacing: gap,
                                          runSpacing: gap,
                                          children: _modules.map((module) {
                                            return SizedBox(
                                              width: cardW,
                                              child: ConstrainedBox(
                                                constraints: const BoxConstraints(minHeight: 142),
                                                child: RestaurantModuleCard(
                                                  data: module,
                                                  onTap: () => _onModuleSelected(module, isDark),
                                                  isDark: isDark,
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        );
                                      }

                                      final int crossAxisCount;
                                      final double childAspectRatio;

                                      if (width >= 1050) {
                                        crossAxisCount = 6;
                                        final colWidth = (width - 60) / 6;
                                        final targetHeight = isCompactHeight ? 200.0 : 225.0;
                                        childAspectRatio = colWidth / targetHeight;
                                      } else {
                                        crossAxisCount = 3;
                                        final colWidth = (width - 24) / 3;
                                        final targetHeight = isCompactHeight ? 185.0 : 205.0;
                                        childAspectRatio = colWidth / targetHeight;
                                      }

                                      return GridView.builder(
                                        shrinkWrap: true,
                                        clipBehavior: Clip.none,
                                        physics: const NeverScrollableScrollPhysics(),
                                        itemCount: _modules.length,
                                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: crossAxisCount,
                                          crossAxisSpacing: 12,
                                          mainAxisSpacing: 12,
                                          childAspectRatio: childAspectRatio,
                                        ),
                                        itemBuilder: (context, index) {
                                          final module = _modules[index];
                                          return RestaurantModuleCard(
                                            data: module,
                                            onTap: () => _onModuleSelected(module, isDark),
                                            isDark: isDark,
                                          );
                                        },
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // 3. Hardware Store Promo Banner
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: isWeb ? 36.0 : (isMobile ? 12.0 : 16.0),
                            vertical: isMobile ? 4.0 : (isCompactHeight ? 4.0 : 8.0),
                          ),
                          child: HardwarePromoBanner(
                            isDark: isDark,
                            isMobile: isMobile,
                            isCompactHeight: isCompactHeight,
                          ),
                        ),

                        // 4. Footer Branding
                        Container(
                          padding: EdgeInsets.symmetric(
                            vertical: isMobile ? 6 : (isTablet ? (isCompactHeight ? 6 : 10) : (isCompactHeight ? 10 : 18)),
                          ),
                          child: DashboardFooter(
                            isDark: isDark,
                            isMobile: isMobile,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
