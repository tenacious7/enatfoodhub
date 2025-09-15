import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class MenuQuickEditWidget extends StatefulWidget {
  final List<Map<String, dynamic>> menuItems;
  final Function(String itemId, bool isAvailable)? onAvailabilityToggle;
  final Function(String itemId, double newPrice)? onPriceUpdate;

  const MenuQuickEditWidget({
    super.key,
    required this.menuItems,
    this.onAvailabilityToggle,
    this.onPriceUpdate,
  });

  @override
  State<MenuQuickEditWidget> createState() => _MenuQuickEditWidgetState();
}

class _MenuQuickEditWidgetState extends State<MenuQuickEditWidget> {
  final Map<String, TextEditingController> _priceControllers = {};

  @override
  void initState() {
    super.initState();
    for (var item in widget.menuItems) {
      final String itemId = (item["id"] as String?) ?? "";
      final double price = ((item["price"] as num?) ?? 0.0).toDouble();
      _priceControllers[itemId] =
          TextEditingController(text: price.toStringAsFixed(2));
    }
  }

  @override
  void dispose() {
    for (var controller in _priceControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      child: Card(
        elevation: 2.0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Container(
          padding: EdgeInsets.all(4.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(theme, colorScheme),
              SizedBox(height: 3.h),
              _buildMenuItems(theme, colorScheme),
              SizedBox(height: 2.h),
              _buildFullMenuButton(theme, colorScheme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, ColorScheme colorScheme) {
    return Row(
      children: [
        Container(
          width: 12.w,
          height: 12.w,
          decoration: BoxDecoration(
            color: AppTheme.warningLight.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: CustomIconWidget(
            iconName: 'restaurant_menu',
            color: AppTheme.warningLight,
            size: 6.w,
          ),
        ),
        SizedBox(width: 3.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Menu Quick Edit",
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 0.5.h),
              Text(
                "Toggle availability & update prices",
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
        CustomIconWidget(
          iconName: 'edit',
          color: colorScheme.onSurface.withValues(alpha: 0.4),
          size: 5.w,
        ),
      ],
    );
  }

  Widget _buildMenuItems(ThemeData theme, ColorScheme colorScheme) {
    return Column(
      children: widget.menuItems.take(4).map((item) {
        final String itemId = (item["id"] as String?) ?? "";
        final String itemName = (item["name"] as String?) ?? "Unknown Item";
        final String imageUrl = (item["imageUrl"] as String?) ?? "";
        final bool isAvailable = (item["isAvailable"] as bool?) ?? true;
        final double price = ((item["price"] as num?) ?? 0.0).toDouble();

        return Container(
          margin: EdgeInsets.only(bottom: 2.h),
          padding: EdgeInsets.all(3.w),
          decoration: BoxDecoration(
            color: isAvailable
                ? colorScheme.surface
                : colorScheme.onSurface.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: colorScheme.outline.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 15.w,
                height: 15.w,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: colorScheme.onSurface.withValues(alpha: 0.1),
                ),
                child: imageUrl.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: CustomImageWidget(
                          imageUrl: imageUrl,
                          width: 15.w,
                          height: 15.w,
                          fit: BoxFit.cover,
                        ),
                      )
                    : CustomIconWidget(
                        iconName: 'fastfood',
                        color: colorScheme.onSurface.withValues(alpha: 0.4),
                        size: 6.w,
                      ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      itemName,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isAvailable
                            ? colorScheme.onSurface
                            : colorScheme.onSurface.withValues(alpha: 0.5),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 1.h),
                    Row(
                      children: [
                        Text(
                          "\$",
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(width: 1.w),
                        Container(
                          width: 20.w,
                          height: 5.h,
                          child: TextFormField(
                            controller: _priceControllers[itemId],
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            enabled: isAvailable,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colorScheme.primary,
                            ),
                            decoration: InputDecoration(
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 2.w,
                                vertical: 1.h,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                                borderSide: BorderSide(
                                  color: colorScheme.outline
                                      .withValues(alpha: 0.3),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                                borderSide: BorderSide(
                                  color: colorScheme.outline
                                      .withValues(alpha: 0.3),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                                borderSide: BorderSide(
                                  color: colorScheme.primary,
                                ),
                              ),
                              disabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                                borderSide: BorderSide(
                                  color: colorScheme.outline
                                      .withValues(alpha: 0.1),
                                ),
                              ),
                            ),
                            onFieldSubmitted: (value) {
                              final double? newPrice = double.tryParse(value);
                              if (newPrice != null &&
                                  widget.onPriceUpdate != null) {
                                widget.onPriceUpdate!(itemId, newPrice);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: 3.w),
              Column(
                children: [
                  Text(
                    isAvailable ? "Available" : "Unavailable",
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isAvailable
                          ? AppTheme.successLight
                          : colorScheme.error,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Switch(
                    value: isAvailable,
                    onChanged: (value) {
                      if (widget.onAvailabilityToggle != null) {
                        widget.onAvailabilityToggle!(itemId, value);
                      }
                    },
                    activeColor: AppTheme.successLight,
                    inactiveThumbColor: colorScheme.error,
                    inactiveTrackColor:
                        colorScheme.error.withValues(alpha: 0.3),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFullMenuButton(ThemeData theme, ColorScheme colorScheme) {
    return Container(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () {
          // Navigate to full menu management
        },
        style: OutlinedButton.styleFrom(
          foregroundColor: AppTheme.warningLight,
          side: BorderSide(color: AppTheme.warningLight),
          padding: EdgeInsets.symmetric(vertical: 2.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'restaurant_menu',
              color: AppTheme.warningLight,
              size: 4.w,
            ),
            SizedBox(width: 2.w),
            Text(
              "Manage Full Menu",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
