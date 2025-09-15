import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:google_fonts/google_fonts.dart'; // Add this import

import '../../core/app_export.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/active_delivery_card.dart';
import './widgets/delivery_request_card.dart';
import './widgets/earnings_summary.dart';
import './widgets/location_indicator.dart';
import './widgets/rider_profile_section.dart';
import './widgets/rider_status_toggle.dart';
import 'widgets/active_delivery_card.dart';
import 'widgets/delivery_request_card.dart';
import 'widgets/earnings_summary.dart';
import 'widgets/location_indicator.dart';
import 'widgets/rider_profile_section.dart';
import 'widgets/rider_status_toggle.dart';

class DeliveryRiderDashboard extends StatefulWidget {
  const DeliveryRiderDashboard({super.key});

  @override
  State<DeliveryRiderDashboard> createState() => _DeliveryRiderDashboardState();
}

class _DeliveryRiderDashboardState extends State<DeliveryRiderDashboard>
    with TickerProviderStateMixin {
  late TabController _tabController;
  bool _isOnline = false;
  bool _isLocationEnabled = true;
  String _selectedEarningsPeriod = 'Today';
  int _currentTabIndex = 0;

  // Mock data
  final List<Map<String, dynamic>> _availableDeliveries = [
    {
      "id": "DEL001",
      "restaurant_name": "Mario's Italian Kitchen",
      "restaurant_address": "123 Main St, Downtown",
      "customer_name": "Sarah Johnson",
      "customer_address": "456 Oak Avenue, Apt 2B",
      "distance": 2.3,
      "delivery_fee": 8.50,
      "estimated_time": 25,
      "pickup_time": "ASAP",
    },
    {
      "id": "DEL002",
      "restaurant_name": "Dragon Palace Chinese",
      "restaurant_address": "789 Food Court Plaza",
      "customer_name": "Michael Chen",
      "customer_address": "321 Pine Street, Unit 15",
      "distance": 1.8,
      "delivery_fee": 6.75,
      "estimated_time": 20,
      "pickup_time": "15 min",
    },
  ];

  final Map<String, dynamic> _activeDelivery = {
    "id": "DEL003",
    "restaurant_name": "Burger Palace",
    "restaurant_address": "555 Burger Lane",
    "customer_name": "Emily Davis",
    "customer_address": "777 Sunset Blvd, House 12",
    "order_id": "ORD12345",
    "status": "heading_to_restaurant",
    "distance": 3.2,
    "delivery_fee": 9.25,
  };

  final Map<String, dynamic> _earningsData = {
    "total_earnings": 127.50,
    "delivery_count": 8,
    "online_hours": 6.5,
    "completion_rate": 0.95,
    "rating": 4.8,
  };

  final Map<String, dynamic> _riderProfile = {
    "name": "Alex Rodriguez",
    "email": "alex.rodriguez@email.com",
    "profile_image":
        "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150&h=150&fit=crop&crop=face",
    "rating": 4.8,
    "total_deliveries": 342,
    "total_earnings": 2850.75,
    "member_since": "2023",
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _currentTabIndex = _tabController.index;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildHeader(),
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildAvailableTab(),
                _buildActiveTab(),
                _buildEarningsTab(),
                _buildProfileTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      elevation: 0,
      title: Text(
        'Rider Dashboard',
        style: GoogleFonts.inter(
          fontSize: 18.sp,
          fontWeight: FontWeight.w600,
          color: AppTheme.lightTheme.colorScheme.onSurface,
        ),
      ),
      actions: [
        IconButton(
          onPressed: () {
            // Emergency support
            _showEmergencySupport();
          },
          icon: CustomIconWidget(
            iconName: 'emergency',
            color: AppTheme.errorLight,
            size: 6.w,
          ),
          tooltip: 'Emergency Support',
        ),
        IconButton(
          onPressed: () {
            Navigator.pushNamed(context, '/delivery-navigation');
          },
          icon: CustomIconWidget(
            iconName: 'notifications',
            color: AppTheme.lightTheme.colorScheme.onSurface,
            size: 6.w,
          ),
          tooltip: 'Notifications',
        ),
        SizedBox(width: 2.w),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color:
                AppTheme.lightTheme.colorScheme.shadow.withValues(alpha: 0.05),
            offset: const Offset(0, 2),
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        children: [
          RiderStatusToggle(
            isOnline: _isOnline,
            onStatusChanged: (bool value) {
              setState(() {
                _isOnline = value;
              });
              _handleStatusChange(value);
            },
          ),
          SizedBox(height: 2.h),
          LocationIndicator(
            currentLocation: "Downtown Area, Main Street",
            isLocationEnabled: _isLocationEnabled,
            onLocationTap: _handleLocationTap,
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: AppTheme.lightTheme.colorScheme.surface,
      child: TabBar(
        controller: _tabController,
        labelColor: AppTheme.lightTheme.colorScheme.primary,
        unselectedLabelColor:
            AppTheme.lightTheme.colorScheme.onSurface.withValues(alpha: 0.6),
        indicatorColor: AppTheme.lightTheme.colorScheme.primary,
        indicatorWeight: 3,
        labelStyle: GoogleFonts.inter(
          fontSize: 12.sp,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: GoogleFonts.inter(
          fontSize: 12.sp,
          fontWeight: FontWeight.w400,
        ),
        tabs: const [
          Tab(text: 'Available'),
          Tab(text: 'Active'),
          Tab(text: 'Earnings'),
          Tab(text: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildAvailableTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!_isOnline)
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(4.w),
              margin: EdgeInsets.only(bottom: 2.h),
              decoration: BoxDecoration(
                color: AppTheme.warningLight.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(3.w),
                border: Border.all(
                  color: AppTheme.warningLight.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  CustomIconWidget(
                    iconName: 'info',
                    color: AppTheme.warningLight,
                    size: 5.w,
                  ),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: Text(
                      'You are currently offline. Go online to receive delivery requests.',
                      style: GoogleFonts.inter(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.warningLight,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Text(
            _isOnline ? 'Available Deliveries' : 'Recent Delivery Requests',
            style: GoogleFonts.inter(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 2.h),
          if (_isOnline && _availableDeliveries.isNotEmpty)
            ..._availableDeliveries.map((delivery) => DeliveryRequestCard(
                  deliveryRequest: delivery,
                  onAccept: () => _handleAcceptDelivery(delivery),
                  onDecline: () => _handleDeclineDelivery(delivery),
                ))
          else if (_isOnline)
            _buildEmptyState(
              icon: 'delivery_dining',
              title: 'No deliveries available',
              subtitle:
                  'New delivery requests will appear here when available.',
            )
          else
            _buildEmptyState(
              icon: 'offline_bolt',
              title: 'You are offline',
              subtitle: 'Go online to start receiving delivery requests.',
            ),
        ],
      ),
    );
  }

  Widget _buildActiveTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Active Delivery',
            style: GoogleFonts.inter(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 2.h),
          _activeDelivery.isNotEmpty
              ? ActiveDeliveryCard(
                  activeDelivery: _activeDelivery,
                  onNavigateToRestaurant: () => _handleNavigateToRestaurant(),
                  onPickupConfirmation: () => _handlePickupConfirmation(),
                  onNavigateToCustomer: () => _handleNavigateToCustomer(),
                  onDeliveryConfirmation: () => _handleDeliveryConfirmation(),
                  onCallCustomer: () => _handleCallCustomer(),
                  onMessageCustomer: () => _handleMessageCustomer(),
                )
              : _buildEmptyState(
                  icon: 'delivery_dining',
                  title: 'No active deliveries',
                  subtitle: 'Accept a delivery request to see it here.',
                ),
        ],
      ),
    );
  }

  Widget _buildEarningsTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(4.w),
      child: Column(
        children: [
          EarningsSummary(
            earningsData: _earningsData,
            selectedPeriod: _selectedEarningsPeriod,
            onPeriodChanged: (String period) {
              setState(() {
                _selectedEarningsPeriod = period;
              });
              _handleEarningsPeriodChange(period);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProfileTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(4.w),
      child: Column(
        children: [
          RiderProfileSection(
            riderProfile: _riderProfile,
            onEditProfile: () => _handleEditProfile(),
            onViewHistory: () => _handleViewHistory(),
            onSettings: () => _handleSettings(),
            onSupport: () => _handleSupport(),
            onLogout: () => _handleLogout(),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState({
    required String icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(8.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 20.w,
            height: 20.w,
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.primary
                  .withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: CustomIconWidget(
                iconName: icon,
                color: AppTheme.lightTheme.colorScheme.primary
                    .withValues(alpha: 0.6),
                size: 10.w,
              ),
            ),
          ),
          SizedBox(height: 3.h),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 1.h),
          Text(
            subtitle,
            style: GoogleFonts.inter(
              fontSize: 12.sp,
              fontWeight: FontWeight.w400,
              color: AppTheme.lightTheme.colorScheme.onSurface
                  .withValues(alpha: 0.6),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // Event handlers
  void _handleStatusChange(bool isOnline) {
    if (isOnline) {
      _showToast('You are now online and will receive delivery requests');
    } else {
      _showToast('You are now offline');
    }
  }

  void _handleLocationTap() {
    if (!_isLocationEnabled) {
      _showLocationDialog();
    }
  }

  void _handleAcceptDelivery(Map<String, dynamic> delivery) {
    setState(() {
      _activeDelivery.clear();
      _activeDelivery.addAll(delivery);
      _activeDelivery["status"] = "heading_to_restaurant";
      _availableDeliveries.remove(delivery);
      _tabController.animateTo(1); // Switch to Active tab
    });
    _showToast('Delivery accepted! Navigate to restaurant.');
  }

  void _handleDeclineDelivery(Map<String, dynamic> delivery) {
    setState(() {
      _availableDeliveries.remove(delivery);
    });
    _showToast('Delivery request declined');
  }

  void _handleNavigateToRestaurant() {
    Navigator.pushNamed(context, '/delivery-navigation');
  }

  void _handlePickupConfirmation() {
    setState(() {
      _activeDelivery["status"] = "heading_to_customer";
    });
    _showToast('Order picked up! Navigate to customer.');
  }

  void _handleNavigateToCustomer() {
    Navigator.pushNamed(context, '/delivery-navigation');
  }

  void _handleDeliveryConfirmation() {
    _showDeliveryConfirmationDialog();
  }

  void _handleCallCustomer() {
    _showToast('Calling customer...');
  }

  void _handleMessageCustomer() {
    _showToast('Opening chat with customer...');
  }

  void _handleEarningsPeriodChange(String period) {
    // Update earnings data based on selected period
    _showToast('Earnings updated for $period');
  }

  void _handleEditProfile() {
    _showToast('Edit profile feature coming soon');
  }

  void _handleViewHistory() {
    _showToast('Delivery history feature coming soon');
  }

  void _handleSettings() {
    _showToast('Settings feature coming soon');
  }

  void _handleSupport() {
    _showToast('Support feature coming soon');
  }

  void _handleLogout() {
    _showLogoutDialog();
  }

  // Dialog methods
  void _showEmergencySupport() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Emergency Support',
          style: GoogleFonts.inter(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'For immediate assistance, call our 24/7 support line at (555) 123-4567',
          style: GoogleFonts.inter(
            fontSize: 14.sp,
            fontWeight: FontWeight.w400,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showToast('Calling emergency support...');
            },
            child: Text('Call Now'),
          ),
        ],
      ),
    );
  }

  void _showLocationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Enable Location',
          style: GoogleFonts.inter(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'Location services are required to receive delivery requests and provide accurate navigation.',
          style: GoogleFonts.inter(
            fontSize: 14.sp,
            fontWeight: FontWeight.w400,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _isLocationEnabled = true;
              });
              _showToast('Location enabled');
            },
            child: Text('Enable'),
          ),
        ],
      ),
    );
  }

  void _showDeliveryConfirmationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Confirm Delivery',
          style: GoogleFonts.inter(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Please confirm that you have successfully delivered the order to the customer.',
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
              ),
            ),
            SizedBox(height: 2.h),
            Container(
              width: double.infinity,
              height: 20.h,
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(3.w),
                border: Border.all(
                  color: AppTheme.lightTheme.colorScheme.outline
                      .withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomIconWidget(
                    iconName: 'camera_alt',
                    color: AppTheme.lightTheme.colorScheme.primary,
                    size: 8.w,
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    'Take Photo (Optional)',
                    style: GoogleFonts.inter(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.lightTheme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _activeDelivery.clear();
              });
              _showToast('Delivery completed! Great job!');
            },
            child: Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Logout',
          style: GoogleFonts.inter(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'Are you sure you want to logout? You will stop receiving delivery requests.',
          style: GoogleFonts.inter(
            fontSize: 14.sp,
            fontWeight: FontWeight.w400,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/customer-registration');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorLight,
            ),
            child: Text('Logout'),
          ),
        ],
      ),
    );
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.inter(
            fontSize: 12.sp,
            fontWeight: FontWeight.w400,
          ),
        ),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(2.w),
        ),
      ),
    );
  }
}