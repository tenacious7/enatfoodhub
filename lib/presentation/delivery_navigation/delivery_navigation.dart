import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/customer_info_card.dart';
import './widgets/delivery_photo_capture.dart';
import './widgets/delivery_status_controls.dart';
import './widgets/order_details_section.dart';

class DeliveryNavigation extends StatefulWidget {
  const DeliveryNavigation({super.key});

  @override
  State<DeliveryNavigation> createState() => _DeliveryNavigationState();
}

class _DeliveryNavigationState extends State<DeliveryNavigation>
    with TickerProviderStateMixin {
  GoogleMapController? _mapController;
  DeliveryStatus _currentStatus = DeliveryStatus.navigateToRestaurant;
  bool _showCustomerInfo = false;
  bool _showOrderDetails = false;
  bool _showPhotoCapture = false;
  bool _isNavigating = false;

  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  // Mock delivery data
  final Map<String, dynamic> _deliveryData = {
    "orderId": "ORD-2025-001",
    "customer": {
      "name": "Sarah Johnson",
      "phone": "+1 (555) 123-4567",
      "address": "123 Main Street, Downtown, City 12345",
      "instructions":
          "Please ring the doorbell twice and leave at the front door if no answer. Building entrance code is 1234.",
    },
    "restaurant": {
      "name": "Bella Italia Restaurant",
      "address": "456 Oak Avenue, Restaurant District",
      "phone": "+1 (555) 987-6543",
    },
    "order": {
      "restaurantName": "Bella Italia Restaurant",
      "orderId": "ORD-2025-001",
      "totalAmount": "\$42.50",
      "estimatedTime": "25 mins",
      "items": [
        {"name": "Margherita Pizza", "quantity": 1, "price": "\$18.99"},
        {"name": "Caesar Salad", "quantity": 1, "price": "\$12.99"},
        {"name": "Garlic Bread", "quantity": 2, "price": "\$5.99"},
        {"name": "Delivery Fee", "quantity": 1, "price": "\$4.53"},
      ],
    },
    "locations": {
      "restaurant": {"lat": 37.7749, "lng": -122.4194},
      "customer": {"lat": 37.7849, "lng": -122.4094},
    }
  };

  // Map markers
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeInOut,
    ));

    _initializeMap();
  }

  @override
  void dispose() {
    _slideController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  void _initializeMap() {
    _createMarkers();
    _createRoute();
  }

  void _createMarkers() {
    final restaurantLocation = _deliveryData['locations']['restaurant'];
    final customerLocation = _deliveryData['locations']['customer'];

    _markers = {
      Marker(
        markerId: const MarkerId('restaurant'),
        position: LatLng(restaurantLocation['lat'], restaurantLocation['lng']),
        infoWindow: InfoWindow(
          title: _deliveryData['restaurant']['name'],
          snippet: 'Pickup Location',
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
      ),
      Marker(
        markerId: const MarkerId('customer'),
        position: LatLng(customerLocation['lat'], customerLocation['lng']),
        infoWindow: InfoWindow(
          title: _deliveryData['customer']['name'],
          snippet: 'Delivery Location',
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      ),
    };
  }

  void _createRoute() {
    final restaurantLocation = _deliveryData['locations']['restaurant'];
    final customerLocation = _deliveryData['locations']['customer'];

    _polylines = {
      Polyline(
        polylineId: const PolylineId('delivery_route'),
        points: [
          LatLng(restaurantLocation['lat'], restaurantLocation['lng']),
          LatLng(customerLocation['lat'], customerLocation['lng']),
        ],
        color: AppTheme.lightTheme.colorScheme.primary,
        width: 4,
        patterns: [PatternItem.dash(20), PatternItem.gap(10)],
      ),
    };
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    _fitMarkersInView();
  }

  void _fitMarkersInView() {
    if (_mapController == null || _markers.isEmpty) return;

    final bounds = _calculateBounds();
    _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 100.0),
    );
  }

  LatLngBounds _calculateBounds() {
    final restaurantLocation = _deliveryData['locations']['restaurant'];
    final customerLocation = _deliveryData['locations']['customer'];

    final southwest = LatLng(
      [restaurantLocation['lat'], customerLocation['lat']]
          .reduce((a, b) => a < b ? a : b),
      [restaurantLocation['lng'], customerLocation['lng']]
          .reduce((a, b) => a < b ? a : b),
    );

    final northeast = LatLng(
      [restaurantLocation['lat'], customerLocation['lat']]
          .reduce((a, b) => a > b ? a : b),
      [restaurantLocation['lng'], customerLocation['lng']]
          .reduce((a, b) => a > b ? a : b),
    );

    return LatLngBounds(southwest: southwest, northeast: northeast);
  }

  void _handleStatusChange(DeliveryStatus newStatus) {
    setState(() {
      _currentStatus = newStatus;
    });

    switch (newStatus) {
      case DeliveryStatus.navigateToRestaurant:
        _startNavigation(isToRestaurant: true);
        break;
      case DeliveryStatus.arrivedAtRestaurant:
        _showArrivedDialog(isRestaurant: true);
        break;
      case DeliveryStatus.orderPickedUp:
        _showPickupConfirmation();
        break;
      case DeliveryStatus.navigateToCustomer:
        _startNavigation(isToRestaurant: false);
        break;
      case DeliveryStatus.arrivedAtCustomer:
        _showArrivedDialog(isRestaurant: false);
        break;
      case DeliveryStatus.delivered:
        _showDeliveryCompletion();
        break;
    }
  }

  void _startNavigation({required bool isToRestaurant}) {
    setState(() {
      _isNavigating = true;
    });

    final targetLocation = isToRestaurant
        ? _deliveryData['locations']['restaurant']
        : _deliveryData['locations']['customer'];

    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(targetLocation['lat'], targetLocation['lng']),
        16.0,
      ),
    );

    Fluttertoast.showToast(
      msg: isToRestaurant
          ? "Navigation started to restaurant"
          : "Navigation started to customer",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
    );
  }

  void _showArrivedDialog({required bool isRestaurant}) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          isRestaurant ? 'Arrived at Restaurant' : 'Arrived at Customer',
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          isRestaurant
              ? 'Please confirm your arrival at the restaurant to proceed with order pickup.'
              : 'Please confirm your arrival at the customer location to proceed with delivery.',
          style: AppTheme.lightTheme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurface
                    .withValues(alpha: 0.7),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              Fluttertoast.showToast(
                msg: isRestaurant
                    ? "Arrival confirmed at restaurant"
                    : "Arrival confirmed at customer location",
                toastLength: Toast.LENGTH_SHORT,
                gravity: ToastGravity.BOTTOM,
              );
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _showPickupConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Order Pickup',
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'Please confirm that you have picked up the order from ${_deliveryData['restaurant']['name']}.',
          style: AppTheme.lightTheme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurface
                    .withValues(alpha: 0.7),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              Fluttertoast.showToast(
                msg: "Order pickup confirmed",
                toastLength: Toast.LENGTH_SHORT,
                gravity: ToastGravity.BOTTOM,
              );
            },
            child: const Text('Confirm Pickup'),
          ),
        ],
      ),
    );
  }

  void _showDeliveryCompletion() {
    setState(() {
      _showPhotoCapture = true;
    });
  }

  void _handlePhotoTaken(XFile? photo) {
    setState(() {
      _showPhotoCapture = false;
    });

    if (photo != null) {
      _completeDelivery();
    }
  }

  void _completeDelivery() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(
          'Delivery Completed!',
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppTheme.lightTheme.colorScheme.primary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomIconWidget(
              iconName: 'check_circle',
              color: AppTheme.lightTheme.colorScheme.primary,
              size: 48,
            ),
            SizedBox(height: 2.h),
            Text(
              'Order #${_deliveryData['orderId']} has been successfully delivered.',
              style: AppTheme.lightTheme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 2.h),
            Container(
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.primary
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomIconWidget(
                    iconName: 'attach_money',
                    color: AppTheme.lightTheme.colorScheme.primary,
                    size: 20,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    'Earnings: \$8.50',
                    style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.lightTheme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.pushReplacementNamed(
                  context, '/delivery-rider-dashboard');
            },
            child: const Text('Back to Dashboard'),
          ),
        ],
      ),
    );
  }

  void _callCustomer() {
    Fluttertoast.showToast(
      msg: "Calling ${_deliveryData['customer']['name']}...",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
    );
  }

  void _messageCustomer() {
    Fluttertoast.showToast(
      msg: "Opening chat with ${_deliveryData['customer']['name']}...",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
    );
  }

  void _toggleCustomerInfo() {
    setState(() {
      _showCustomerInfo = !_showCustomerInfo;
      if (_showCustomerInfo) {
        _showOrderDetails = false;
        _slideController.forward();
      } else {
        _slideController.reverse();
      }
    });
  }

  void _toggleOrderDetails() {
    setState(() {
      _showOrderDetails = !_showOrderDetails;
      if (_showOrderDetails) {
        _showCustomerInfo = false;
        _slideController.forward();
      } else {
        _slideController.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showPhotoCapture) {
      return Scaffold(
        body: DeliveryPhotoCapture(
          onPhotoTaken: _handlePhotoTaken,
          onCancel: () {
            setState(() {
              _showPhotoCapture = false;
            });
          },
        ),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          // Google Maps
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(
              target: LatLng(
                _deliveryData['locations']['restaurant']['lat'],
                _deliveryData['locations']['restaurant']['lng'],
              ),
              zoom: 14.0,
            ),
            markers: _markers,
            polylines: _polylines,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
          ),

          // Top controls
          Positioned(
            top: MediaQuery.of(context).padding.top + 2.h,
            left: 4.w,
            right: 4.w,
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: EdgeInsets.all(3.w),
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.lightTheme.colorScheme.shadow
                              .withValues(alpha: 0.1),
                          offset: const Offset(0, 2),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: CustomIconWidget(
                      iconName: 'arrow_back',
                      color: AppTheme.lightTheme.colorScheme.onSurface,
                      size: 24,
                    ),
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: _toggleCustomerInfo,
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.lightTheme.colorScheme.shadow
                              .withValues(alpha: 0.1),
                          offset: const Offset(0, 2),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomIconWidget(
                          iconName: 'person',
                          color: AppTheme.lightTheme.colorScheme.primary,
                          size: 20,
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          'Customer',
                          style: AppTheme.lightTheme.textTheme.bodyMedium
                              ?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 2.w),
                GestureDetector(
                  onTap: _toggleOrderDetails,
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.lightTheme.colorScheme.shadow
                              .withValues(alpha: 0.1),
                          offset: const Offset(0, 2),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomIconWidget(
                          iconName: 'receipt',
                          color: AppTheme.lightTheme.colorScheme.primary,
                          size: 20,
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          'Order',
                          style: AppTheme.lightTheme.textTheme.bodyMedium
                              ?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom status controls
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: DeliveryStatusControls(
              currentStatus: _currentStatus,
              onStatusChange: _handleStatusChange,
            ),
          ),

          // Sliding panels
          if (_showCustomerInfo || _showOrderDetails)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: SlideTransition(
                position: _slideAnimation,
                child: Container(
                  height: 70.h,
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.surface,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: EdgeInsets.all(4.w),
                        child: Row(
                          children: [
                            Text(
                              _showCustomerInfo
                                  ? 'Customer Information'
                                  : 'Order Details',
                              style: AppTheme.lightTheme.textTheme.titleMedium
                                  ?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () {
                                _slideController.reverse();
                                setState(() {
                                  _showCustomerInfo = false;
                                  _showOrderDetails = false;
                                });
                              },
                              child: CustomIconWidget(
                                iconName: 'close',
                                color:
                                    AppTheme.lightTheme.colorScheme.onSurface,
                                size: 24,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.symmetric(vertical: 2.h),
                          child: _showCustomerInfo
                              ? CustomerInfoCard(
                                  customerData: _deliveryData['customer'],
                                  onCallCustomer: _callCustomer,
                                  onMessageCustomer: _messageCustomer,
                                )
                              : OrderDetailsSection(
                                  orderData: _deliveryData['order'],
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
