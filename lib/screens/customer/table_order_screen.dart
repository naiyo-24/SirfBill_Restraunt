import 'dart:async';
import 'package:flutter/material.dart';
import '../../services/restaurant/customer_dining_service.dart';
import 'models/customer_cart_item.dart';
import 'widgets/customer_menu_card.dart';
import 'widgets/customer_cart_sheet.dart';
import 'widgets/customer_cart_bottom_bar.dart';
import 'widgets/customer_dish_detail_sheet.dart';
import 'widgets/customer_menu_filters.dart';
import 'widgets/customer_menu_header.dart';
import 'widgets/customer_order_status_view.dart';
import 'widgets/customer_order_status_bar.dart';
import 'widgets/customer_feedback_dialog.dart';

class TableOrderScreen extends StatefulWidget {
  final String? outletId;
  final String? tableId;

  const TableOrderScreen({
    super.key,
    this.outletId,
    this.tableId,
  });

  @override
  State<TableOrderScreen> createState() => _TableOrderScreenState();
}

class _TableOrderScreenState extends State<TableOrderScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  Map<String, dynamic>? _tableInfo;
  List<Map<String, dynamic>> _menuItems = [];
  List<String> _categories = ['All'];
  String _selectedCategory = 'All';
  String _searchQuery = '';
  bool _vegOnly = false;

  final List<CustomerCartItem> _cartItems = [];
  Map<String, dynamic>? _activePlacedOrder;
  Map<String, dynamic>? _lastOrder;
  String? _savedCustomerName;
  String? _savedCustomerPhone;
  final ScrollController _scrollController = ScrollController();
  int _visibleCount = 12;
  Timer? _tableSyncTimer;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadData();
    _startTableSync();
  }

  @override
  void dispose() {
    _tableSyncTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _startTableSync() {
    _tableSyncTimer = Timer.periodic(const Duration(seconds: 4), (_) async {
      final tId = widget.tableId;
      if (tId == null || tId.isEmpty || !mounted) return;
      final tableData = await CustomerDiningService.fetchTableInfo(tId);
      if (tableData != null && mounted) {
        final activeOrdId = tableData['active_order_id']?.toString();
        if (activeOrdId != null && activeOrdId.isNotEmpty) {
          final updatedOrder = await CustomerDiningService.fetchOrderStatus(activeOrdId);
          if (updatedOrder != null && mounted) {
            final ordSt = (updatedOrder['status'] ?? '').toString().toUpperCase();
            final paySt = (updatedOrder['payment_status'] ?? '').toString().toUpperCase();
            final isSettled = ordSt == 'COMPLETED' || ordSt == 'PAID' || paySt == 'PAID' || tableData['is_settled'] == true;
            setState(() {
              _tableInfo = tableData;
              _lastOrder = updatedOrder;
              if (isSettled) {
                _lastOrder = null;
                _activePlacedOrder = null;
              } else if (_activePlacedOrder != null) {
                _activePlacedOrder = updatedOrder;
              }
            });
            return;
          }
        } else {
          final directOrder = await CustomerDiningService.fetchTableActiveOrder(tId);
          if (directOrder != null && mounted) {
            setState(() {
              _tableInfo = tableData;
              _lastOrder = directOrder;
              if (_activePlacedOrder != null) _activePlacedOrder = directOrder;
            });
            return;
          }

          if (_activePlacedOrder != null) {
            final placedId = _activePlacedOrder!['id']?.toString() ?? _activePlacedOrder!['order_number']?.toString();
            if (placedId != null) {
              final checkPlaced = await CustomerDiningService.fetchOrderStatus(placedId);
              if (checkPlaced != null && mounted) {
                setState(() {
                  _tableInfo = tableData;
                  _lastOrder = checkPlaced;
                  _activePlacedOrder = checkPlaced;
                });
                return;
              }
            }
          }

          if (mounted && (_lastOrder != null || _activePlacedOrder != null)) {
            setState(() {
              _tableInfo = tableData;
              _lastOrder = null;
              _activePlacedOrder = null;
            });
          }
        }
      }
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 250) {
      final total = _filteredItems.length;
      if (_visibleCount < total) {
        setState(() => _visibleCount = (_visibleCount + 12).clamp(12, total));
      }
    }
  }

  Future<void> _loadData() async {
    final tId = widget.tableId;
    if (tId == null || tId.isEmpty) {
      setState(() {
        _errorMessage = 'Invalid QR code. Please scan the QR code located on your dining table.';
        _isLoading = false;
      });
      return;
    }

    setState(() => _isLoading = true);
    final tableData = await CustomerDiningService.fetchTableInfo(tId);
    if (tableData == null) {
      setState(() {
        _errorMessage = 'Could not find this table. Please ask restaurant staff for assistance.';
        _isLoading = false;
      });
      return;
    }

    final outId = widget.outletId ?? tableData['outlet_id']?.toString() ?? '';
    final menuData = await CustomerDiningService.fetchMenu(outId);

    Map<String, dynamic>? existingOrder;
    final activeOrdId = tableData['active_order_id']?.toString();
    if (activeOrdId != null && activeOrdId.isNotEmpty) {
      existingOrder = await CustomerDiningService.fetchOrderStatus(activeOrdId);
    } else {
      existingOrder = await CustomerDiningService.fetchTableActiveOrder(tId);
    }

    if (mounted) {
      final allItems = <Map<String, dynamic>>[];
      final catSet = <String>{'All'};

      if (menuData != null && menuData['categories'] is List) {
        for (final c in (menuData['categories'] as List)) {
          final cMap = c is Map ? c : {};
          final catName = cMap['name']?.toString() ?? 'Other';
          catSet.add(catName);
          final its = cMap['items'];
          if (its is List) {
            for (final it in its) {
              if (it is Map) {
                final itMap = Map<String, dynamic>.from(it);
                itMap['category_name'] = catName;
                allItems.add(itMap);
              }
            }
          }
        }
      }

      setState(() {
        _tableInfo = tableData;
        _menuItems = allItems;
        _categories = catSet.toList();
        if (existingOrder != null) {
          final ordSt = (existingOrder['status'] ?? '').toString().toUpperCase();
          final paySt = (existingOrder['payment_status'] ?? '').toString().toUpperCase();
          final isSettled = ordSt == 'COMPLETED' || ordSt == 'PAID' || paySt == 'PAID' || tableData['is_settled'] == true;
          if (!isSettled) {
            _lastOrder = existingOrder;
            _savedCustomerName = existingOrder['customer_name']?.toString();
            _savedCustomerPhone = existingOrder['customer_phone']?.toString();
          } else {
            _lastOrder = null;
            _activePlacedOrder = null;
          }
        } else {
          _lastOrder = null;
          _activePlacedOrder = null;
        }
        _isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> get _filteredItems {
    return _menuItems.where((it) {
      final name = (it['name'] ?? '').toString().toLowerCase();
      final cat = (it['category_name'] ?? '').toString();
      final isVeg = it['is_veg'] == true || it['food_type'] == 'VEG';

      if (_vegOnly && !isVeg) return false;
      if (_selectedCategory != 'All' && cat != _selectedCategory) return false;
      if (_searchQuery.isNotEmpty && !name.contains(_searchQuery.toLowerCase())) return false;
      return true;
    }).toList();
  }

  int get _cartItemCount => _cartItems.fold(0, (sum, it) => sum + it.quantity);

  double get _cartSubtotal => _cartItems.fold(0.0, (sum, it) => sum + it.totalPrice);

  int _getCartQtyForBaseItem(String itemId) {
    return _cartItems.where((it) => it.itemId == itemId).fold(0, (sum, it) => sum + it.quantity);
  }

  void _updateCartItem(Map<String, dynamic> item, int newQty, [List<Map<String, dynamic>>? addons]) {
    final itemId = item['id']?.toString() ?? '';
    final basePrice = double.tryParse((item['price'] ?? 0).toString()) ?? 0.0;
    final name = item['name']?.toString() ?? 'Dish';
    final selectedAddons = addons ?? [];

    final targetKey = CustomerCartItem(
      itemId: itemId,
      name: name,
      basePrice: basePrice,
      addons: selectedAddons,
    ).cartKey;

    setState(() {
      final existingIdx = _cartItems.indexWhere((it) => it.cartKey == targetKey);
      if (existingIdx >= 0) {
        if (newQty <= 0) {
          _cartItems.removeAt(existingIdx);
        } else {
          _cartItems[existingIdx].quantity = newQty;
        }
      } else if (newQty > 0) {
        _cartItems.add(CustomerCartItem(
          itemId: itemId,
          name: name,
          basePrice: basePrice,
          addons: selectedAddons,
          quantity: newQty,
        ));
      }
    });
  }

  void _handleQuickQuantityChange(Map<String, dynamic> item, int newQty) {
    final itemId = item['id']?.toString() ?? '';
    final existingWithItem = _cartItems.where((it) => it.itemId == itemId).toList();

    if (existingWithItem.isEmpty && newQty > 0) {
      _updateCartItem(item, newQty, []);
    } else if (existingWithItem.length == 1) {
      final current = existingWithItem.first;
      setState(() {
        if (newQty <= 0) {
          _cartItems.remove(current);
        } else {
          current.quantity = newQty;
        }
      });
    } else {
      _openDetailSheet(item);
    }
  }

  void _openDetailSheet(Map<String, dynamic> item) {
    final itemId = item['id']?.toString() ?? '';
    final totalQty = _getCartQtyForBaseItem(itemId);
    CustomerDishDetailSheet.show(
      context,
      item: item,
      initialQuantity: totalQty > 0 ? totalQty : 1,
      onQuantityChanged: (q) => _handleQuickQuantityChange(item, q),
      onAddWithCustomization: (q, addons) => _updateCartItem(item, q, addons),
    );
  }

  Future<void> _handlePlaceOrder({
    required String customerName,
    required String customerPhone,
    required String notes,
  }) async {
    final tId = widget.tableId ?? _tableInfo?['table_id']?.toString();
    final outId = widget.outletId ?? _tableInfo?['outlet_id']?.toString();
    if (tId == null || outId == null) return;

    final orderItems = _cartItems.where((it) => it.quantity > 0).map((it) => it.toOrderLineJson()).toList();
    if (orderItems.isEmpty) return;

    try {
      final placed = await CustomerDiningService.placeOrder(
        outletId: outId,
        tableId: tId,
        customerName: customerName,
        customerPhone: customerPhone,
        notes: notes,
        items: orderItems,
      );

      if (placed != null && mounted) {
        setState(() {
          _activePlacedOrder = placed;
          _lastOrder = placed;
          if (customerName.trim().isNotEmpty) _savedCustomerName = customerName.trim();
          if (customerPhone.trim().isNotEmpty) _savedCustomerPhone = customerPhone.trim();
          _cartItems.clear();
        });
      }
    } catch (e) {
      if (mounted) {
        CustomerFeedbackDialog.showError(
          context,
          title: 'Order Could Not Be Sent',
          error: e,
          buttonText: 'Check & Retry',
        );
      }
    }
  }

  void _showCartSheet() {
    CustomerCartSheet.show(
      context,
      tableInfo: _tableInfo!,
      cartItems: _cartItems,
      initialCustomerName: _savedCustomerName,
      initialCustomerPhone: _savedCustomerPhone,
      onCartUpdated: (updatedList) => setState(() {
        _cartItems.clear();
        _cartItems.addAll(updatedList);
      }),
      onPlaceOrder: _handlePlaceOrder,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF8FAFC),
        body: Center(child: CircularProgressIndicator(color: Color(0xFF10B981))),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.qr_code_rounded, size: 60, color: Color(0xFF94A3B8)),
                const SizedBox(height: 14),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: _loadData,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_activePlacedOrder != null) {
      return CustomerOrderStatusView(
        initialOrder: _activePlacedOrder!,
        tableInfo: _tableInfo ?? {},
        onOrderMore: () => setState(() {
          _activePlacedOrder = null;
          _searchQuery = '';
        }),
        onStartNewOrder: () => setState(() {
          _activePlacedOrder = null;
          _lastOrder = null;
          _searchQuery = '';
        }),
      );
    }

    final items = _filteredItems;
    final outletName = _tableInfo?['outlet_name']?.toString() ?? 'Restaurant';
    final outletAddress = _tableInfo?['outlet_address']?.toString() ?? '';
    final rawLogo = _tableInfo?['outlet_logo'] ??
        _tableInfo?['logo_url'] ??
        _tableInfo?['logo'] ??
        _tableInfo?['image_url'] ??
        _tableInfo?['image'];
    final outletLogo = rawLogo?.toString().trim() ?? '';
    final tableCode = _tableInfo?['table_code']?.toString() ?? 'T1';
    final section = _tableInfo?['section']?.toString() ?? 'Dining Room';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: CustomerMenuHeader(
        outletName: outletName,
        outletAddress: outletAddress,
        outletLogo: outletLogo,
        tableCode: tableCode,
        section: section,
      ),
      body: Column(
        children: [
          CustomerMenuFilters(
            categories: _categories,
            selectedCategory: _selectedCategory,
            vegOnly: _vegOnly,
            onSearchChanged: (q) => setState(() {
              _searchQuery = q;
              _visibleCount = 12;
            }),
            onVegChanged: (val) => setState(() {
              _vegOnly = val;
              _visibleCount = 12;
            }),
            onCategorySelected: (c) => setState(() {
              _selectedCategory = c;
              _visibleCount = 12;
            }),
          ),
          if (_lastOrder != null)
            CustomerOrderStatusBar(
              lastOrder: _lastOrder!,
              onTap: () => setState(() => _activePlacedOrder = _lastOrder),
            ),
          Expanded(
            child: items.isEmpty
                ? const Center(
                    child: Text('No dishes found in this category.', style: TextStyle(color: Color(0xFF94A3B8))),
                  )
                : RefreshIndicator(
                    color: const Color(0xFF10B981),
                    onRefresh: () async {
                      await _loadData();
                    },
                    child: ListView.builder(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: items.length > _visibleCount ? _visibleCount + 1 : items.length,
                      padding: const EdgeInsets.only(bottom: 90),
                      itemBuilder: (context, idx) {
                        if (idx >= _visibleCount) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 18),
                            child: Center(child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF10B981))),
                          );
                        }
                        final item = items[idx];
                        final itemId = item['id']?.toString() ?? '';
                        final qty = _getCartQtyForBaseItem(itemId);

                        return CustomerMenuCard(
                          item: item,
                          quantity: qty,
                          onTap: () => _openDetailSheet(item),
                          onCustomiseTap: () => _openDetailSheet(item),
                          onQuantityChanged: (newQty) => _handleQuickQuantityChange(item, newQty),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
      bottomSheet: _cartItemCount > 0
          ? CustomerCartBottomBar(
              cartItemCount: _cartItemCount,
              cartSubtotal: _cartSubtotal,
              onViewCart: _showCartSheet,
            )
          : null,
    );
  }
  
  
}
