import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/chat_widget.dart';
import './widgets/delivery_map_widget.dart';
import './widgets/order_details_widget.dart';
import './widgets/order_progress_widget.dart';
import './widgets/rider_info_widget.dart';

class OrderTracking extends StatefulWidget {
  const OrderTracking({super.key});

  @override
  State<OrderTracking> createState() => _OrderTrackingState();
}

class _OrderTrackingState extends State<OrderTracking>
    with TickerProviderStateMixin {
  late TabController _tabController;
  String _currentOrderStatus = 'on_way';
  bool _showChat = false;
  List<Map<String, dynamic>> _chatMessages = [];

  // Mock data
  final Map<String, dynamic> _orderData = {
    "orderId": "ORD12345",
    "restaurantName": "Delicious Bites Restaurant",
    "restaurantImage":
        "https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=200&h=200&fit=crop",
    "restaurantAddress": "123 Food Street, Downtown District",
    "restaurantRating": 4.7,
    "items": [
      {
        "name": "Margherita Pizza",
        "image":
            "https://images.unsplash.com/photo-1565299624946-b28f40a0ca4b?w=150&h=150&fit=crop",
        "quantity": 1,
        "price": 18.99,
        "customizations": "Extra cheese, thin crust"
      },
      {
        "name": "Caesar Salad",
        "image":
            "https://images.unsplash.com/photo-1546793665-c74683f339c1?w=150&h=150&fit=crop",
        "quantity": 1,
        "price": 12.50,
        "customizations": "No croutons"
      },
      {
        "name": "Garlic Bread",
        "image":
            "https://images.unsplash.com/photo-1573140247632-f8fd74997d5c?w=150&h=150&fit=crop",
        "quantity": 2,
        "price": 8.99,
        "customizations": null
      }
    ],
    "subtotal": 40.48,
    "deliveryFee": 3.99,
    "tax": 3.56,
    "total": 48.03
  };

  final Map<String, dynamic> _riderData = {
    "name": "Michael Rodriguez",
    "avatar":
        "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150&h=150&fit=crop&crop=face",
    "rating": 4.9,
    "totalDeliveries": 287,
    "eta": "8-12 mins",
    "vehicleType": "motorcycle",
    "vehicleNumber": "MH-12-AB-3456",
    "vehicleColor": "Red Honda CB",
    "riderId": "R2847"
  };

  final LatLng _restaurantLocation = const LatLng(40.7589, -73.9851);
  final LatLng _customerLocation = const LatLng(40.7505, -73.9934);
  final LatLng _riderLocation = const LatLng(40.7547, -73.9892);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _initializeMockMessages();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _initializeMockMessages() {
    _chatMessages = [
      {
        "message":
            "Hi! I'm on my way to pick up your order from Delicious Bites.",
        "isFromUser": false,
        "timestamp": DateTime.now().subtract(const Duration(minutes: 8)),
      },
      {
        "message": "Great! How long will it take?",
        "isFromUser": true,
        "timestamp": DateTime.now().subtract(const Duration(minutes: 7)),
      },
      {
        "message":
            "I'll be there in about 10-12 minutes. Traffic is light today!",
        "isFromUser": false,
        "timestamp": DateTime.now().subtract(const Duration(minutes: 5)),
      },
      {
        "message": "Perfect, thank you for the update!",
        "isFromUser": true,
        "timestamp": DateTime.now().subtract(const Duration(minutes: 4)),
      },
    ];
  }

  void _handleSendMessage(String message) {
    setState(() {
      _chatMessages.add({
        "message": message,
        "isFromUser": true,
        "timestamp": DateTime.now(),
      });
    });

    // Simulate rider response after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _chatMessages.add({
            "message": "Got it! I'll keep you updated.",
            "isFromUser": false,
            "timestamp": DateTime.now(),
          });
        });
      }
    });
  }

  void _handleCallRider() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Calling rider...'),
        backgroundColor: AppTheme.lightTheme.primaryColor,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _handleMessageRider() {
    setState(() {
      _showChat = !_showChat;
    });
  }

  void _handleRefresh() async {
    // Simulate refresh delay
    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Order status updated'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  // Add this method to handle refresh for RefreshIndicator
  Future<void> _handleRefreshAsync() async {
    // Simulate refresh delay
    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Order status updated'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _handleEmergencyContact() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Emergency Contact'),
        content: const Text('Do you need help with your order?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Contacting customer support...'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: const Text('Contact Support'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Order Tracking',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurface,
          ),
        ),
        backgroundColor: theme.colorScheme.surface,
        elevation: 2,
        shadowColor: theme.colorScheme.shadow.withValues(alpha: 0.1),
        leading: IconButton(
          icon: CustomIconWidget(
            iconName: 'arrow_back_ios',
            color: theme.colorScheme.onSurface,
            size: 5.w,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: CustomIconWidget(
              iconName: 'refresh',
              color: theme.colorScheme.onSurface,
              size: 5.w,
            ),
            onPressed: _handleRefresh,
          ),
          IconButton(
            icon: CustomIconWidget(
              iconName: 'support_agent',
              color: theme.colorScheme.onSurface,
              size: 5.w,
            ),
            onPressed: _handleEmergencyContact,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _handleRefreshAsync,
        color: theme.colorScheme.primary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(4.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Order Progress
              OrderProgressWidget(
                currentStatus: _currentOrderStatus,
                orderTime: DateTime.now().subtract(const Duration(minutes: 25)),
                estimatedDeliveryTime:
                    DateTime.now().add(const Duration(minutes: 10)),
              ),
              SizedBox(height: 4.h),

              // Delivery Map
              DeliveryMapWidget(
                restaurantLocation: _restaurantLocation,
                customerLocation: _customerLocation,
                riderLocation: _riderLocation,
                orderStatus: _currentOrderStatus,
              ),
              SizedBox(height: 4.h),

              // Rider Information
              RiderInfoWidget(
                riderData: _riderData,
                onCallPressed: _handleCallRider,
                onMessagePressed: _handleMessageRider,
              ),
              SizedBox(height: 4.h),

              // Tab Bar for Order Details and Chat
              Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(3.w),
                  boxShadow: [
                    BoxShadow(
                      color: theme.colorScheme.shadow.withValues(alpha: 0.08),
                      offset: const Offset(0, 2),
                      blurRadius: 8,
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    TabBar(
                      controller: _tabController,
                      labelColor: theme.colorScheme.primary,
                      unselectedLabelColor:
                          theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      indicatorColor: theme.colorScheme.primary,
                      indicatorWeight: 3,
                      labelStyle: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      unselectedLabelStyle:
                          theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w400,
                      ),
                      tabs: const [
                        Tab(text: 'Order Details'),
                        Tab(text: 'Chat'),
                      ],
                    ),
                    SizedBox(
                      height: _showChat ? 50.h : 60.h,
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          // Order Details Tab
                          Padding(
                            padding: EdgeInsets.all(4.w),
                            child: OrderDetailsWidget(orderData: _orderData),
                          ),

                          // Chat Tab
                          Padding(
                            padding: EdgeInsets.all(4.w),
                            child: ChatWidget(
                              messages: _chatMessages,
                              onSendMessage: _handleSendMessage,
                              isRiderOnline: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 4.h),

              // Emergency Contact Button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _handleEmergencyContact,
                  icon: CustomIconWidget(
                    iconName: 'support_agent',
                    color: theme.colorScheme.error,
                    size: 5.w,
                  ),
                  label: Text(
                    'Need Help? Contact Support',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.error,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                      color: theme.colorScheme.error,
                      width: 1.5,
                    ),
                    padding: EdgeInsets.symmetric(vertical: 3.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(3.w),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 2.h),
            ],
          ),
        ),
      ),
    );
  }
}