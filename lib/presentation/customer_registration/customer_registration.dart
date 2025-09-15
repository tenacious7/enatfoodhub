import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:google_fonts/google_fonts.dart'; // Add this import

import '../../core/app_export.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/location_permission_widget.dart';
import './widgets/registration_form_widget.dart';
import './widgets/social_login_widget.dart';
import 'widgets/location_permission_widget.dart';
import 'widgets/registration_form_widget.dart';
import 'widgets/social_login_widget.dart';

class CustomerRegistration extends StatefulWidget {
  const CustomerRegistration({super.key});

  @override
  State<CustomerRegistration> createState() => _CustomerRegistrationState();
}

class _CustomerRegistrationState extends State<CustomerRegistration>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  bool _showLocationPermission = false;
  bool _registrationComplete = false;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.2, 1.0, curve: Curves.easeOutCubic),
    ));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleRegistrationSuccess() {
    setState(() {
      _registrationComplete = true;
      _showLocationPermission = true;
    });

    // Show welcome animation
    _showWelcomeAnimation();
  }

  void _showWelcomeAnimation() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Success Icon with Animation
            TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 600),
              tween: Tween(begin: 0.0, end: 1.0),
              builder: (context, value, child) {
                return Transform.scale(
                  scale: value,
                  child: Container(
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.colorScheme.primary
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: CustomIconWidget(
                      iconName: 'check_circle',
                      color: AppTheme.lightTheme.colorScheme.primary,
                      size: 12.w,
                    ),
                  ),
                );
              },
            ),
            SizedBox(height: 3.h),

            Text(
              'Welcome to EnatFoodHub!',
              style: GoogleFonts.inter(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: AppTheme.lightTheme.colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 1.h),

            Text(
              'Your account has been created successfully. Let\'s set up your location for better delivery experience.',
              style: GoogleFonts.inter(
                fontSize: 12.sp,
                color: AppTheme.lightTheme.colorScheme.onSurface
                    .withValues(alpha: 0.7),
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 3.h),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text(
                  'Continue',
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleLocationPermissionGranted() {
    // Navigate to restaurant discovery after location permission
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/restaurant-discovery-home');
      }
    });
  }

  void _handleSocialLogin() {
    // Handle social login success
    setState(() {
      _registrationComplete = true;
      _showLocationPermission = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: SingleChildScrollView(
                    padding:
                        EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Back Button
                        Row(
                          children: [
                            IconButton(
                              onPressed: () => Navigator.of(context).pop(),
                              icon: CustomIconWidget(
                                iconName: 'arrow_back_ios',
                                color:
                                    AppTheme.lightTheme.colorScheme.onSurface,
                                size: 6.w,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 2.h),

                        // App Logo
                        Center(
                          child: Container(
                            padding: EdgeInsets.all(4.w),
                            decoration: BoxDecoration(
                              color: AppTheme.lightTheme.colorScheme.primary
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: CustomIconWidget(
                              iconName: 'restaurant',
                              color: AppTheme.lightTheme.colorScheme.primary,
                              size: 12.w,
                            ),
                          ),
                        ),
                        SizedBox(height: 3.h),

                        // Title and Subtitle
                        Text(
                          'Create Your Account',
                          style: GoogleFonts.inter(
                            fontSize: 24.sp,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.lightTheme.colorScheme.onSurface,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 1.h),

                        Text(
                          'Join EnatFoodHub and discover amazing food from local restaurants',
                          style: GoogleFonts.inter(
                            fontSize: 14.sp,
                            color: AppTheme.lightTheme.colorScheme.onSurface
                                .withValues(alpha: 0.7),
                            height: 1.4,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 4.h),

                        // Registration Form
                        if (!_showLocationPermission) ...[
                          RegistrationFormWidget(
                            onRegistrationSuccess: _handleRegistrationSuccess,
                          ),
                          SizedBox(height: 4.h),

                          // Social Login Options
                          SocialLoginWidget(
                            onGoogleSignIn: _handleSocialLogin,
                            onAppleSignIn: _handleSocialLogin,
                          ),
                          SizedBox(height: 4.h),

                          // Already have account
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Already have an account? ',
                                style: GoogleFonts.inter(
                                  fontSize: 12.sp,
                                  color: AppTheme
                                      .lightTheme.colorScheme.onSurface
                                      .withValues(alpha: 0.6),
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  // Navigate to login screen
                                  Navigator.of(context).pop();
                                },
                                child: Text(
                                  'Sign In',
                                  style: GoogleFonts.inter(
                                    fontSize: 12.sp,
                                    color:
                                        AppTheme.lightTheme.colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],

                        // Location Permission Card
                        if (_showLocationPermission) ...[
                          LocationPermissionWidget(
                            onPermissionGranted:
                                _handleLocationPermissionGranted,
                          ),
                          SizedBox(height: 4.h),

                          // Skip for now button
                          TextButton(
                            onPressed: () {
                              Navigator.pushReplacementNamed(
                                  context, '/restaurant-discovery-home');
                            },
                            child: Text(
                              'Skip for now',
                              style: GoogleFonts.inter(
                                fontSize: 14.sp,
                                color: AppTheme.lightTheme.colorScheme.onSurface
                                    .withValues(alpha: 0.6),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],

                        SizedBox(height: 4.h),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}