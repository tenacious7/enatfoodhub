import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum CustomBottomBarVariant {
  customer,
  restaurant,
  rider,
}

class CustomBottomBar extends StatefulWidget {
  final CustomBottomBarVariant variant;
  final int currentIndex;
  final ValueChanged<int>? onTap;
  final Color? backgroundColor;
  final Color? selectedItemColor;
  final Color? unselectedItemColor;

  const CustomBottomBar({
    super.key,
    required this.variant,
    this.currentIndex = 0,
    this.onTap,
    this.backgroundColor,
    this.selectedItemColor,
    this.unselectedItemColor,
  });

  @override
  State<CustomBottomBar> createState() => _CustomBottomBarState();
}

class _CustomBottomBarState extends State<CustomBottomBar>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.08),
            offset: const Offset(0, -2),
            blurRadius: 8,
            spreadRadius: 0,
          ),
        ],
      ),
      child: SafeArea(
        child: Container(
          height: 72,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: _buildBottomBarItems(context),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildBottomBarItems(BuildContext context) {
    final items = _getBottomBarItems();
    return items.asMap().entries.map((entry) {
      final index = entry.key;
      final item = entry.value;
      final isSelected = index == widget.currentIndex;

      return Expanded(
        child: GestureDetector(
          onTap: () => _handleTap(context, index),
          onTapDown: (_) => _animationController.forward(),
          onTapUp: (_) => _animationController.reverse(),
          onTapCancel: () => _animationController.reverse(),
          child: AnimatedBuilder(
            animation: _scaleAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: isSelected ? _scaleAnimation.value : 1.0,
                child: _buildBottomBarItem(context, item, isSelected),
              );
            },
          ),
        ),
      );
    }).toList();
  }

  Widget _buildBottomBarItem(
    BuildContext context,
    _BottomBarItemData item,
    bool isSelected,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final selectedColor = widget.selectedItemColor ?? colorScheme.primary;
    final unselectedColor = widget.unselectedItemColor ??
        colorScheme.onSurface.withValues(alpha: 0.6);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isSelected
                  ? selectedColor.withValues(alpha: 0.1)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              item.icon,
              size: 24,
              color: isSelected ? selectedColor : unselectedColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.label,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              color: isSelected ? selectedColor : unselectedColor,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  void _handleTap(BuildContext context, int index) {
    if (widget.onTap != null) {
      widget.onTap!(index);
    } else {
      _navigateToRoute(context, index);
    }
  }

  void _navigateToRoute(BuildContext context, int index) {
    final routes = _getRoutes();
    if (index < routes.length) {
      Navigator.pushNamed(context, routes[index]);
    }
  }

  List<_BottomBarItemData> _getBottomBarItems() {
    switch (widget.variant) {
      case CustomBottomBarVariant.customer:
        return [
          _BottomBarItemData(
            icon: Icons.home_outlined,
            selectedIcon: Icons.home,
            label: 'Home',
          ),
          _BottomBarItemData(
            icon: Icons.search_outlined,
            selectedIcon: Icons.search,
            label: 'Search',
          ),
          _BottomBarItemData(
            icon: Icons.receipt_long_outlined,
            selectedIcon: Icons.receipt_long,
            label: 'Orders',
          ),
          _BottomBarItemData(
            icon: Icons.person_outline,
            selectedIcon: Icons.person,
            label: 'Profile',
          ),
        ];

      case CustomBottomBarVariant.restaurant:
        return [
          _BottomBarItemData(
            icon: Icons.dashboard_outlined,
            selectedIcon: Icons.dashboard,
            label: 'Dashboard',
          ),
          _BottomBarItemData(
            icon: Icons.restaurant_menu_outlined,
            selectedIcon: Icons.restaurant_menu,
            label: 'Menu',
          ),
          _BottomBarItemData(
            icon: Icons.notifications_outlined,
            selectedIcon: Icons.notifications,
            label: 'Orders',
          ),
          _BottomBarItemData(
            icon: Icons.analytics_outlined,
            selectedIcon: Icons.analytics,
            label: 'Analytics',
          ),
        ];

      case CustomBottomBarVariant.rider:
        return [
          _BottomBarItemData(
            icon: Icons.delivery_dining_outlined,
            selectedIcon: Icons.delivery_dining,
            label: 'Deliveries',
          ),
          _BottomBarItemData(
            icon: Icons.navigation_outlined,
            selectedIcon: Icons.navigation,
            label: 'Navigate',
          ),
          _BottomBarItemData(
            icon: Icons.history_outlined,
            selectedIcon: Icons.history,
            label: 'History',
          ),
          _BottomBarItemData(
            icon: Icons.account_circle_outlined,
            selectedIcon: Icons.account_circle,
            label: 'Profile',
          ),
        ];
    }
  }

  List<String> _getRoutes() {
    switch (widget.variant) {
      case CustomBottomBarVariant.customer:
        return [
          '/restaurant-discovery-home',
          '/restaurant-discovery-home',
          '/order-tracking',
          '/customer-registration',
        ];

      case CustomBottomBarVariant.restaurant:
        return [
          '/restaurant-owner-dashboard',
          '/restaurant-owner-dashboard',
          '/restaurant-owner-dashboard',
          '/restaurant-owner-dashboard',
        ];

      case CustomBottomBarVariant.rider:
        return [
          '/delivery-rider-dashboard',
          '/delivery-navigation',
          '/delivery-rider-dashboard',
          '/delivery-rider-dashboard',
        ];
    }
  }
}

class _BottomBarItemData {
  final IconData icon;
  final IconData? selectedIcon;
  final String label;

  const _BottomBarItemData({
    required this.icon,
    this.selectedIcon,
    required this.label,
  });
}
