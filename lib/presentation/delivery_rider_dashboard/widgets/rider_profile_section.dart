import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/custom_icon_widget.dart';
import '../../../widgets/custom_image_widget.dart';

class RiderProfileSection extends StatelessWidget {
  final Map<String, dynamic> riderProfile;
  final VoidCallback? onEditProfile;
  final VoidCallback? onViewHistory;
  final VoidCallback? onSettings;
  final VoidCallback? onSupport;
  final VoidCallback? onLogout;

  const RiderProfileSection({
    super.key,
    required this.riderProfile,
    this.onEditProfile,
    this.onViewHistory,
    this.onSettings,
    this.onSupport,
    this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90.w,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(4.w),
        boxShadow: [
          BoxShadow(
            color:
                AppTheme.lightTheme.colorScheme.shadow.withValues(alpha: 0.1),
            offset: const Offset(0, 2),
            blurRadius: 8,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        children: [
          _buildProfileHeader(),
          SizedBox(height: 3.h),
          _buildProfileStats(),
          SizedBox(height: 3.h),
          _buildMenuOptions(),
        ],
      ),
    );
  }

  Widget _buildProfileHeader() {
    final profile = riderProfile;

    return Row(
      children: [
        Container(
          width: 20.w,
          height: 20.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppTheme.lightTheme.colorScheme.primary
                  .withValues(alpha: 0.3),
              width: 2,
            ),
          ),
          child: ClipOval(
            child: (profile["profile_image"] as String?) != null
                ? CustomImageWidget(
                    imageUrl: profile["profile_image"] as String,
                    width: 20.w,
                    height: 20.w,
                    fit: BoxFit.cover,
                  )
                : Container(
                    color: AppTheme.lightTheme.colorScheme.primary
                        .withValues(alpha: 0.1),
                    child: Center(
                      child: CustomIconWidget(
                        iconName: 'person',
                        color: AppTheme.lightTheme.colorScheme.primary,
                        size: 10.w,
                      ),
                    ),
                  ),
          ),
        ),
        SizedBox(width: 4.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                (profile["name"] as String?) ?? "Rider Name",
                style: GoogleFonts.inter(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                ),
              ),
              SizedBox(height: 0.5.h),
              Text(
                (profile["email"] as String?) ?? "rider@example.com",
                style: GoogleFonts.inter(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w400,
                  color: AppTheme.lightTheme.colorScheme.onSurface
                      .withValues(alpha: 0.6),
                ),
              ),
              SizedBox(height: 1.h),
              Row(
                children: [
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                    decoration: BoxDecoration(
                      color: AppTheme.successLight.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(1.5.w),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomIconWidget(
                          iconName: 'verified',
                          color: AppTheme.successLight,
                          size: 3.w,
                        ),
                        SizedBox(width: 1.w),
                        Text(
                          'Verified',
                          style: GoogleFonts.inter(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.successLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 2.w),
                  Row(
                    children: [
                      CustomIconWidget(
                        iconName: 'star',
                        color: AppTheme.warningLight,
                        size: 4.w,
                      ),
                      SizedBox(width: 1.w),
                      Text(
                        '${(profile["rating"] as double?)?.toStringAsFixed(1) ?? "0.0"}',
                        style: GoogleFonts.inter(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.warningLight,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: onEditProfile,
          child: Container(
            width: 10.w,
            height: 10.w,
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.primary
                  .withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: CustomIconWidget(
                iconName: 'edit',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 5.w,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileStats() {
    final profile = riderProfile;
    final totalDeliveries = (profile["total_deliveries"] as int?) ?? 0;
    final totalEarnings = (profile["total_earnings"] as double?) ?? 0.0;
    final memberSince = (profile["member_since"] as String?) ?? "2024";

    return Row(
      children: [
        Expanded(
          child: _buildStatItem(
            icon: 'delivery_dining',
            label: 'Total Deliveries',
            value: '$totalDeliveries',
            color: AppTheme.lightTheme.colorScheme.primary,
          ),
        ),
        SizedBox(width: 3.w),
        Expanded(
          child: _buildStatItem(
            icon: 'account_balance_wallet',
            label: 'Total Earnings',
            value: '\$${totalEarnings.toStringAsFixed(0)}',
            color: AppTheme.successLight,
          ),
        ),
        SizedBox(width: 3.w),
        Expanded(
          child: _buildStatItem(
            icon: 'calendar_today',
            label: 'Member Since',
            value: memberSince,
            color: AppTheme.warningLight,
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem({
    required String icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(3.w),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        children: [
          CustomIconWidget(
            iconName: icon,
            color: color,
            size: 6.w,
          ),
          SizedBox(height: 1.h),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 9.sp,
              fontWeight: FontWeight.w400,
              color: AppTheme.lightTheme.colorScheme.onSurface
                  .withValues(alpha: 0.6),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 0.5.h),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuOptions() {
    return Column(
      children: [
        _buildMenuOption(
          icon: 'history',
          title: 'Delivery History',
          subtitle: 'View your past deliveries',
          onTap: onViewHistory,
        ),
        SizedBox(height: 1.h),
        _buildMenuOption(
          icon: 'settings',
          title: 'Settings',
          subtitle: 'App preferences and notifications',
          onTap: onSettings,
        ),
        SizedBox(height: 1.h),
        _buildMenuOption(
          icon: 'support_agent',
          title: 'Support',
          subtitle: 'Get help and contact support',
          onTap: onSupport,
        ),
        SizedBox(height: 2.h),
        Divider(
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
          thickness: 1,
        ),
        SizedBox(height: 2.h),
        _buildMenuOption(
          icon: 'logout',
          title: 'Logout',
          subtitle: 'Sign out of your account',
          onTap: onLogout,
          isDestructive: true,
        ),
      ],
    );
  }

  Widget _buildMenuOption({
    required String icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    bool isDestructive = false,
  }) {
    final color = isDestructive
        ? AppTheme.errorLight
        : AppTheme.lightTheme.colorScheme.onSurface;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(3.w),
        decoration: BoxDecoration(
          color: isDestructive
              ? AppTheme.errorLight.withValues(alpha: 0.05)
              : AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.circular(3.w),
          border: Border.all(
            color: isDestructive
                ? AppTheme.errorLight.withValues(alpha: 0.2)
                : AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.1),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 10.w,
              height: 10.w,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: CustomIconWidget(
                  iconName: icon,
                  color: color,
                  size: 5.w,
                ),
              ),
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w400,
                      color: color.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            CustomIconWidget(
              iconName: 'chevron_right',
              color: color.withValues(alpha: 0.4),
              size: 5.w,
            ),
          ],
        ),
      ),
    );
  }
}