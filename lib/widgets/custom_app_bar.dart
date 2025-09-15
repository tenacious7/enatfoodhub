import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum CustomAppBarVariant {
  customer,
  restaurant,
  rider,
  minimal,
}

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final CustomAppBarVariant variant;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final bool centerTitle;
  final double? elevation;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const CustomAppBar({
    super.key,
    required this.title,
    this.variant = CustomAppBarVariant.customer,
    this.actions,
    this.leading,
    this.showBackButton = true,
    this.onBackPressed,
    this.centerTitle = true,
    this.elevation,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AppBar(
      title: Text(
        title,
        style: _getTitleStyle(theme),
      ),
      leading: _buildLeading(context),
      actions: _buildActions(context),
      centerTitle: centerTitle,
      elevation: elevation ?? _getElevation(),
      backgroundColor: backgroundColor ?? _getBackgroundColor(colorScheme),
      foregroundColor: foregroundColor ?? _getForegroundColor(colorScheme),
      surfaceTintColor: Colors.transparent,
      shadowColor: colorScheme.shadow,
      toolbarHeight: _getToolbarHeight(),
    );
  }

  Widget? _buildLeading(BuildContext context) {
    if (leading != null) return leading;

    if (showBackButton && Navigator.of(context).canPop()) {
      return IconButton(
        icon: const Icon(Icons.arrow_back_ios_new),
        onPressed: onBackPressed ?? () => Navigator.of(context).pop(),
        tooltip: 'Back',
      );
    }

    // Add menu icon for specific variants
    if (variant == CustomAppBarVariant.customer) {
      return IconButton(
        icon: const Icon(Icons.menu),
        onPressed: () => Scaffold.of(context).openDrawer(),
        tooltip: 'Menu',
      );
    }

    return null;
  }

  List<Widget>? _buildActions(BuildContext context) {
    if (actions != null) return actions;

    switch (variant) {
      case CustomAppBarVariant.customer:
        return [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () =>
                Navigator.pushNamed(context, '/restaurant-discovery-home'),
            tooltip: 'Search restaurants',
          ),
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () => Navigator.pushNamed(context, '/order-tracking'),
            tooltip: 'View cart',
          ),
          const SizedBox(width: 8),
        ];

      case CustomAppBarVariant.restaurant:
        return [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () =>
                Navigator.pushNamed(context, '/restaurant-owner-dashboard'),
            tooltip: 'Notifications',
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () =>
                Navigator.pushNamed(context, '/restaurant-owner-dashboard'),
            tooltip: 'Settings',
          ),
          const SizedBox(width: 8),
        ];

      case CustomAppBarVariant.rider:
        return [
          IconButton(
            icon: const Icon(Icons.navigation_outlined),
            onPressed: () =>
                Navigator.pushNamed(context, '/delivery-navigation'),
            tooltip: 'Navigation',
          ),
          IconButton(
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () =>
                Navigator.pushNamed(context, '/delivery-rider-dashboard'),
            tooltip: 'Profile',
          ),
          const SizedBox(width: 8),
        ];

      case CustomAppBarVariant.minimal:
        return null;
    }
  }

  TextStyle _getTitleStyle(ThemeData theme) {
    switch (variant) {
      case CustomAppBarVariant.customer:
        return GoogleFonts.inter(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.onSurface,
        );

      case CustomAppBarVariant.restaurant:
        return GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.onSurface,
        );

      case CustomAppBarVariant.rider:
        return GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.onSurface,
        );

      case CustomAppBarVariant.minimal:
        return GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.w500,
          color: theme.colorScheme.onSurface,
        );
    }
  }

  double _getElevation() {
    switch (variant) {
      case CustomAppBarVariant.customer:
        return 2.0;
      case CustomAppBarVariant.restaurant:
        return 4.0;
      case CustomAppBarVariant.rider:
        return 4.0;
      case CustomAppBarVariant.minimal:
        return 0.0;
    }
  }

  Color _getBackgroundColor(ColorScheme colorScheme) {
    switch (variant) {
      case CustomAppBarVariant.customer:
        return colorScheme.surface;
      case CustomAppBarVariant.restaurant:
        return colorScheme.surface;
      case CustomAppBarVariant.rider:
        return colorScheme.surface;
      case CustomAppBarVariant.minimal:
        return Colors.transparent;
    }
  }

  Color _getForegroundColor(ColorScheme colorScheme) {
    return colorScheme.onSurface;
  }

  double _getToolbarHeight() {
    switch (variant) {
      case CustomAppBarVariant.customer:
        return 64.0;
      case CustomAppBarVariant.restaurant:
        return 56.0;
      case CustomAppBarVariant.rider:
        return 56.0;
      case CustomAppBarVariant.minimal:
        return 56.0;
    }
  }

  @override
  Size get preferredSize => Size.fromHeight(_getToolbarHeight());
}
