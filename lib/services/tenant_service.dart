/// Tenant Service for Multi-Tenant API Support
///
/// Handles tenant identification and storage for multi-tenant deployments.
/// Used across Web (subdomain extraction), Desktop (.exe), and Mobile (APK) platforms.
library;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';
import '../config/api_client.dart';

class TenantService {
  static const String defaultAppTitle = 'SirfBill Restaurant';
  static final ValueNotifier<String> appTitleNotifier =
      ValueNotifier<String>(defaultAppTitle);
  static const String _tenantSubdomainKey = 'tenant_subdomain';
  static const String _tenantNameKey = 'tenant_name';
  static const String _tenantIdKey = 'tenant_id';

  /// Initialize tenant context from stored preferences or extract from web hostname
  /// Returns the tenant subdomain if available, null otherwise
  static Future<String?> initializeTenant() async {
    final prefs = await SharedPreferences.getInstance();
    final subdomain = prefs.getString(_tenantSubdomainKey);

    if (subdomain != null && subdomain.isNotEmpty) {
      return subdomain;
    }

    // On web, try to extract from hostname
    if (!const String.fromEnvironment('dart.tool.product').contains('apk') &&
        !const String.fromEnvironment('dart.tool.product').contains('exe')) {
      // Web platform - subdomain extraction is handled in ApiClient
      return null;
    }

    return null;
  }

  /// Save tenant context for desktop/mobile deployments
  static Future<void> setTenantContext({
    required String subdomain,
    String? name,
    String? id,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tenantSubdomainKey, subdomain.trim().toLowerCase());
    if (name != null) await prefs.setString(_tenantNameKey, name);
    if (id != null) await prefs.setString(_tenantIdKey, id);
    _updateAppTitle(name);
  }

  static void _updateAppTitle(String? restaurantName) {
    final trimmed = restaurantName?.trim() ?? '';
    final title = trimmed.isNotEmpty ? '$trimmed - $defaultAppTitle' : defaultAppTitle;
    appTitleNotifier.value = title;
    if (kIsWeb) {
      SystemChrome.setApplicationSwitcherDescription(
        ApplicationSwitcherDescription(label: title),
      );
    }
  }

  /// Get current tenant subdomain from storage
  static Future<String?> getTenantSubdomain() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tenantSubdomainKey);
  }

  /// Get current tenant name from storage
  static Future<String?> getTenantName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tenantNameKey);
  }

  /// Clear tenant context (logout)
  static Future<void> clearTenantContext() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tenantSubdomainKey);
    await prefs.remove(_tenantNameKey);
    await prefs.remove(_tenantIdKey);
    _updateAppTitle(null);
  }

  /// Check if tenant context is set
  static Future<bool> hasTenantContext() async {
    final subdomain = await getTenantSubdomain();
    return subdomain != null && subdomain.isNotEmpty;
  }

  /// Register a new restaurant tenant via POST /api/tenants/register.
  /// Does not send db_name; stores returned tenant_id and subdomain.
  static Future<Map<String, dynamic>> registerTenant({
    required String restaurantName,
    required String adminName,
    required String adminPhone,
    required String adminEmail,
    required String adminPassword,
  }) async {
    final response = await ApiClient().dio.post(
      '/api/tenants/register',
      data: {
        'restaurant_name': restaurantName.trim(),
        'admin_name': adminName.trim(),
        'admin_phone': adminPhone.trim(),
        'admin_email': adminEmail.trim(),
        'admin_password': adminPassword,
      },
    );

    final data = Map<String, dynamic>.from(response.data as Map);
    final subdomain = data['subdomain']?.toString() ?? '';
    final tenantId = data['tenant_id']?.toString();

    if (subdomain.isNotEmpty) {
      await setTenantContext(
        subdomain: subdomain,
        name: restaurantName.trim(),
        id: tenantId,
      );
    }

    return data;
  }

  /// Set the native Windows title bar and Web tab title with tenant/branch context.
  static Future<void> setWindowTitleWithTenant({
    String appName = defaultAppTitle,
    String? tenantName,
    String? branchName,
  }) async {
    final parts = <String>[appName];
    if (tenantName != null && tenantName.trim().isNotEmpty) {
      parts.add(tenantName.trim());
    }
    if (branchName != null && branchName.trim().isNotEmpty) {
      parts.add(branchName.trim());
    }
    final title = parts.join(' | ');
    appTitleNotifier.value = title;

    if (kIsWeb) {
      SystemChrome.setApplicationSwitcherDescription(
        ApplicationSwitcherDescription(label: title),
      );
      return;
    }

    if (defaultTargetPlatform == TargetPlatform.windows) {
      try {
        await windowManager.setTitle(title);
      } catch (_) {
        // window_manager might not be initialized yet
      }
    }
  }
}