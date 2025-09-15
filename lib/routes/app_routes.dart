import 'package:flutter/material.dart';
import '../presentation/delivery_navigation/delivery_navigation.dart';
import '../presentation/restaurant_owner_dashboard/restaurant_owner_dashboard.dart';
import '../presentation/restaurant_discovery_home/restaurant_discovery_home.dart';
import '../presentation/delivery_rider_dashboard/delivery_rider_dashboard.dart';
import '../presentation/customer_registration/customer_registration.dart';
import '../presentation/order_tracking/order_tracking.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String deliveryNavigation = '/delivery-navigation';
  static const String restaurantOwnerDashboard = '/restaurant-owner-dashboard';
  static const String restaurantDiscoveryHome = '/restaurant-discovery-home';
  static const String deliveryRiderDashboard = '/delivery-rider-dashboard';
  static const String customerRegistration = '/customer-registration';
  static const String orderTracking = '/order-tracking';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const DeliveryNavigation(),
    deliveryNavigation: (context) => const DeliveryNavigation(),
    restaurantOwnerDashboard: (context) => const RestaurantOwnerDashboard(),
    restaurantDiscoveryHome: (context) => const RestaurantDiscoveryHome(),
    deliveryRiderDashboard: (context) => const DeliveryRiderDashboard(),
    customerRegistration: (context) => const CustomerRegistration(),
    orderTracking: (context) => const OrderTracking(),
    // TODO: Add your other routes here
  };
}
