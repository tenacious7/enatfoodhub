import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class FloatingMapButtonWidget extends StatelessWidget {
  final VoidCallback? onMapToggle;
  final bool isMapView;

  const FloatingMapButtonWidget({
    super.key,
    this.onMapToggle,
    this.isMapView = false,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 12.h,
      right: 4.w,
      child: GestureDetector(
        onTap: onMapToggle,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
          decoration: BoxDecoration(
            color: isMapView
                ? AppTheme.lightTheme.colorScheme.surface
                : AppTheme.lightTheme.colorScheme.primary,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppTheme.lightTheme.colorScheme.shadow
                    .withValues(alpha: 0.15),
                offset: const Offset(0, 4),
                blurRadius: 12,
                spreadRadius: 0,
              ),
            ],
            border: isMapView
                ? Border.all(
                    color: AppTheme.lightTheme.colorScheme.outline
                        .withValues(alpha: 0.3),
                    width: 1,
                  )
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomIconWidget(
                iconName: isMapView ? 'list' : 'map',
                color: isMapView
                    ? AppTheme.lightTheme.colorScheme.onSurface
                    : Colors.white,
                size: 20,
              ),
              SizedBox(width: 2.w),
              Text(
                isMapView ? 'List View' : 'Map View',
                style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                  color: isMapView
                      ? AppTheme.lightTheme.colorScheme.onSurface
                      : Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
