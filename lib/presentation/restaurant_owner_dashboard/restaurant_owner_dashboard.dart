import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_bottom_bar.dart';
import './widgets/earnings_widget.dart';
import './widgets/menu_quick_edit_widget.dart';
import './widgets/order_card_widget.dart';
import './widgets/status_toggle_widget.dart';

class RestaurantOwnerDashboard extends StatefulWidget {
  const RestaurantOwnerDashboard({super.key});

  @override
  State<RestaurantOwnerDashboard> createState() =>
      _RestaurantOwnerDashboardState();
}

class _RestaurantOwnerDashboardState extends State<RestaurantOwnerDashboard>
    with TickerProviderStateMixin {
  late TabController _tabController;
  bool _isRestaurantOpen = true;
  int _currentBottomIndex = 0;

  // Mock data for restaurant dashboard
  final List<Map<String, dynamic>> _incomingOrders = [
    {
      "orderId": "#ORD001",
      "customerName": "Sarah Johnson",
      "items": [
        {"name": "Margherita Pizza", "quantity": 1, "price": 18.99},
        {"name": "Caesar Salad", "quantity": 1, "price": 12.50},
        {"name": "Garlic Bread", "quantity": 2, "price": 6.99},
      ],
      "totalAmount": 38.48,
      "estimatedTime": "25-30 min",
      "deliveryAddress": "123 Oak Street, Downtown, City 12345",
      "specialInstructions": "Extra cheese on pizza, no croutons in salad",
      "timeAgo": "2 min ago",
      "status": "pending",
    },
    {
      "orderId": "#ORD002",
      "customerName": "Michael Chen",
      "items": [
        {"name": "Chicken Alfredo", "quantity": 1, "price": 22.99},
        {"name": "Tiramisu", "quantity": 1, "price": 8.50},
      ],
      "totalAmount": 31.49,
      "estimatedTime": "20-25 min",
      "deliveryAddress": "456 Pine Avenue, Westside, City 12345",
      "specialInstructions": "",
      "timeAgo": "5 min ago",
      "status": "accepted",
    },
    {
      "orderId": "#ORD003",
      "customerName": "Emily Rodriguez",
      "items": [
        {"name": "Beef Burger", "quantity": 2, "price": 15.99},
        {"name": "French Fries", "quantity": 2, "price": 7.99},
        {"name": "Chocolate Shake", "quantity": 1, "price": 5.99},
      ],
      "totalAmount": 45.96,
      "estimatedTime": "15-20 min",
      "deliveryAddress": "789 Maple Drive, Eastside, City 12345",
      "specialInstructions": "Medium rare burger, extra crispy fries",
      "timeAgo": "8 min ago",
      "status": "preparing",
    },
  ];

  final Map<String, dynamic> _earningsData = {
    "todayRevenue": 1247.85,
    "todayOrders": 23,
    "averageOrder": 54.25,
    "weeklyGrowth": 12.5,
  };

  final List<Map<String, dynamic>> _menuItems = [
    {
      "id": "item_001",
      "name": "Margherita Pizza",
      "price": 18.99,
      "isAvailable": true,
      "imageUrl":
          "https://images.unsplash.com/photo-1604382354936-07c5d9983bd3?w=400&h=300&fit=crop",
    },
    {
      "id": "item_002",
      "name": "Chicken Alfredo",
      "price": 22.99,
      "isAvailable": true,
      "imageUrl":
          "https://images.unsplash.com/photo-1621996346565-e3dbc353d2e5?w=400&h=300&fit=crop",
    },
    {
      "id": "item_003",
      "name": "Caesar Salad",
      "price": 12.50,
      "isAvailable": false,
      "imageUrl":
          "https://images.unsplash.com/photo-1546793665-c74683f339c1?w=400&h=300&fit=crop",
    },
    {
      "id": "item_004",
      "name": "Beef Burger",
      "price": 15.99,
      "isAvailable": true,
      "imageUrl":
          "https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400&h=300&fit=crop",
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _simulateOrderNotifications();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _simulateOrderNotifications() {
    // Simulate new order notifications with haptic feedback
    Future.delayed(const Duration(seconds: 30), () {
      if (mounted && _isRestaurantOpen) {
        HapticFeedback.mediumImpact();
        _showNewOrderNotification();
      }
    });
  }

  void _showNewOrderNotification() {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            CustomIconWidget(
              iconName: 'notifications',
              color: AppTheme.lightTheme.colorScheme.onPrimary,
              size: 5.w,
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Text(
                "New order received! \$42.50 from David Wilson",
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14.sp,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: "View",
          textColor: AppTheme.lightTheme.colorScheme.onPrimary,
          onPressed: () {
            // Handle view order action
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: const CustomAppBar(
        title: "Restaurant Dashboard",
        variant: CustomAppBarVariant.restaurant,
        centerTitle: false,
      ),
      body: Column(
        children: [
          Container(
            color: theme.colorScheme.surface,
            child: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: "Orders"),
                Tab(text: "Menu"),
                Tab(text: "Analytics"),
                Tab(text: "Profile"),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildOrdersTab(),
                _buildMenuTab(),
                _buildAnalyticsTab(),
                _buildProfileTab(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: CustomBottomBar(
        variant: CustomBottomBarVariant.restaurant,
        currentIndex: _currentBottomIndex,
        onTap: (index) {
          setState(() {
            _currentBottomIndex = index;
          });
        },
      ),
    );
  }

  Widget _buildOrdersTab() {
    return RefreshIndicator(
      onRefresh: () async {
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) {
          setState(() {
            // Refresh orders data
          });
        }
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            SizedBox(height: 1.h),
            StatusToggleWidget(
              isOpen: _isRestaurantOpen,
              restaurantName: "Bella Vista Restaurant",
              onToggle: (value) {
                setState(() {
                  _isRestaurantOpen = value;
                });
                HapticFeedback.lightImpact();

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      value
                          ? "Restaurant is now open for orders"
                          : "Restaurant is now closed",
                    ),
                    backgroundColor: value
                        ? AppTheme.successLight
                        : Theme.of(context).colorScheme.error,
                  ),
                );
              },
            ),
            if (_isRestaurantOpen) ...[
              SizedBox(height: 2.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'restaurant',
                      color: Theme.of(context).colorScheme.primary,
                      size: 5.w,
                    ),
                    SizedBox(width: 2.w),
                    Text(
                      "Incoming Orders",
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const Spacer(),
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        "${_incomingOrders.length} Active",
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 1.h),
              ..._incomingOrders
                  .map((order) => OrderCardWidget(
                        order: order,
                        onAccept: () => _handleOrderAction(order, "accept"),
                        onReject: () => _handleOrderAction(order, "reject"),
                        onTap: () => _showOrderDetails(order),
                      ))
                  .toList(),
            ] else ...[
              SizedBox(height: 10.h),
              Center(
                child: Column(
                  children: [
                    CustomIconWidget(
                      iconName: 'store',
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.4),
                      size: 20.w,
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      "Restaurant Closed",
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.6),
                                fontWeight: FontWeight.w600,
                              ),
                    ),
                    SizedBox(height: 1.h),
                    Text(
                      "Turn on restaurant status to start receiving orders",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.5),
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: 2.h),
          MenuQuickEditWidget(
            menuItems: _menuItems,
            onAvailabilityToggle: (itemId, isAvailable) {
              setState(() {
                final itemIndex = _menuItems
                    .indexWhere((item) => (item["id"] as String?) == itemId);
                if (itemIndex != -1) {
                  _menuItems[itemIndex]["isAvailable"] = isAvailable;
                }
              });

              HapticFeedback.lightImpact();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isAvailable
                        ? "Item marked as available"
                        : "Item marked as unavailable",
                  ),
                ),
              );
            },
            onPriceUpdate: (itemId, newPrice) {
              setState(() {
                final itemIndex = _menuItems
                    .indexWhere((item) => (item["id"] as String?) == itemId);
                if (itemIndex != -1) {
                  _menuItems[itemIndex]["price"] = newPrice;
                }
              });

              HapticFeedback.lightImpact();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content:
                      Text("Price updated to \$${newPrice.toStringAsFixed(2)}"),
                ),
              );
            },
          ),
          SizedBox(height: 2.h),
        ],
      ),
    );
  }

  Widget _buildAnalyticsTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: 2.h),
          EarningsWidget(
            earningsData: _earningsData,
            onTap: () {
              // Navigate to detailed analytics
            },
          ),
          SizedBox(height: 2.h),
        ],
      ),
    );
  }

  Widget _buildProfileTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: 4.h),
          Center(
            child: Column(
              children: [
                Container(
                  width: 25.w,
                  height: 25.w,
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: CustomIconWidget(
                    iconName: 'restaurant',
                    color: Theme.of(context).colorScheme.primary,
                    size: 12.w,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  "Bella Vista Restaurant",
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                SizedBox(height: 1.h),
                Text(
                  "Italian Cuisine • Premium Dining",
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.6),
                      ),
                ),
              ],
            ),
          ),
          SizedBox(height: 4.h),
          _buildProfileOption("Restaurant Settings", "settings", () {}),
          _buildProfileOption("Menu Management", "restaurant_menu", () {}),
          _buildProfileOption("Staff Management", "people", () {}),
          _buildProfileOption("Payment Settings", "payment", () {}),
          _buildProfileOption("Reports & Analytics", "analytics", () {}),
          _buildProfileOption("Help & Support", "help", () {}),
          SizedBox(height: 4.h),
        ],
      ),
    );
  }

  Widget _buildProfileOption(
      String title, String iconName, VoidCallback onTap) {
    final theme = Theme.of(context);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 0.5.h),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            children: [
              CustomIconWidget(
                iconName: iconName,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                size: 6.w,
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              CustomIconWidget(
                iconName: 'chevron_right',
                color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                size: 5.w,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleOrderAction(Map<String, dynamic> order, String action) {
    HapticFeedback.mediumImpact();

    if (action == "accept") {
      setState(() {
        order["status"] = "accepted";
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Order ${order["orderId"]} accepted"),
          backgroundColor: AppTheme.successLight,
        ),
      );
    } else if (action == "reject") {
      _showRejectOrderDialog(order);
    }
  }

  void _showRejectOrderDialog(Map<String, dynamic> order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Reject Order"),
        content:
            Text("Are you sure you want to reject order ${order["orderId"]}?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _incomingOrders
                    .removeWhere((o) => o["orderId"] == order["orderId"]);
              });

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Order ${order["orderId"]} rejected"),
                  backgroundColor: Theme.of(context).colorScheme.error,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text("Reject"),
          ),
        ],
      ),
    );
  }

  void _showOrderDetails(Map<String, dynamic> order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (context, scrollController) => Container(
          padding: EdgeInsets.all(4.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 10.w,
                  height: 0.5.h,
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .outline
                        .withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              SizedBox(height: 3.h),
              Text(
                "Order Details",
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              SizedBox(height: 2.h),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildOrderDetailSection(
                          "Customer", order["customerName"] as String),
                      _buildOrderDetailSection(
                          "Order ID", order["orderId"] as String),
                      _buildOrderDetailSection(
                          "Address", order["deliveryAddress"] as String),
                      _buildOrderDetailSection("Total",
                          "\$${((order["totalAmount"] as num?) ?? 0.0).toStringAsFixed(2)}"),
                      if ((order["specialInstructions"] as String?)
                              ?.isNotEmpty ==
                          true)
                        _buildOrderDetailSection("Instructions",
                            order["specialInstructions"] as String),
                      SizedBox(height: 2.h),
                      Text(
                        "Items",
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                      ),
                      SizedBox(height: 1.h),
                      ...(order["items"] as List<dynamic>).map((item) {
                        final Map<String, dynamic> itemMap =
                            item as Map<String, dynamic>;
                        return Container(
                          margin: EdgeInsets.only(bottom: 1.h),
                          padding: EdgeInsets.all(3.w),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Theme.of(context)
                                  .colorScheme
                                  .outline
                                  .withValues(alpha: 0.2),
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(
                                "${itemMap["quantity"]}x",
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                    ),
                              ),
                              SizedBox(width: 3.w),
                              Expanded(
                                child: Text(
                                  itemMap["name"] as String,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                              Text(
                                "\$${((itemMap["price"] as num?) ?? 0.0).toStringAsFixed(2)}",
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderDetailSection(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 2.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.6),
                  fontWeight: FontWeight.w500,
                ),
          ),
          SizedBox(height: 0.5.h),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}
