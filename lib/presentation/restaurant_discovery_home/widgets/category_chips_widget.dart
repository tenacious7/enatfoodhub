import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class CategoryChipsWidget extends StatefulWidget {
  final Function(String)? onCategorySelected;

  const CategoryChipsWidget({
    super.key,
    this.onCategorySelected,
  });

  @override
  State<CategoryChipsWidget> createState() => _CategoryChipsWidgetState();
}

class _CategoryChipsWidgetState extends State<CategoryChipsWidget> {
  String _selectedCategory = 'All';

  final List<Map<String, dynamic>> _categories = [
    {"name": "All", "icon": "restaurant", "color": 0xFFFF6B35},
    {"name": "Pizza", "icon": "local_pizza", "color": 0xFFE74C3C},
    {"name": "Chinese", "icon": "ramen_dining", "color": 0xFFF39C12},
    {"name": "Fast Food", "icon": "fastfood", "color": 0xFF27AE60},
    {"name": "Desserts", "icon": "cake", "color": 0xFF9B59B6},
    {"name": "Coffee", "icon": "local_cafe", "color": 0xFF8B4513},
    {"name": "Healthy", "icon": "eco", "color": 0xFF2ECC71},
    {"name": "Indian", "icon": "curry", "color": 0xFFE67E22},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 12.h,
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 4.w),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = _selectedCategory == category["name"];

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedCategory = category["name"] as String;
              });
              if (widget.onCategorySelected != null) {
                widget.onCategorySelected!(category["name"] as String);
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: EdgeInsets.only(right: 3.w),
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme.lightTheme.colorScheme.primary
                    : AppTheme.lightTheme.colorScheme.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isSelected
                      ? AppTheme.lightTheme.colorScheme.primary
                      : AppTheme.lightTheme.colorScheme.outline
                          .withValues(alpha: 0.3),
                  width: 1.5,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppTheme.lightTheme.colorScheme.primary
                              .withValues(alpha: 0.3),
                          offset: const Offset(0, 4),
                          blurRadius: 8,
                          spreadRadius: 0,
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomIconWidget(
                    iconName: category["icon"] as String,
                    color: isSelected
                        ? Colors.white
                        : Color(category["color"] as int),
                    size: 20,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    category["name"] as String,
                    style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                      color: isSelected
                          ? Colors.white
                          : AppTheme.lightTheme.colorScheme.onSurface,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
