import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_bottom_bar.dart';
import './widgets/category_chips_widget.dart';
import './widgets/floating_map_button_widget.dart';
import './widgets/hero_banner_widget.dart';
import './widgets/location_header_widget.dart';
import './widgets/restaurant_card_widget.dart';

class RestaurantDiscoveryHome extends StatefulWidget {
  const RestaurantDiscoveryHome({super.key});

  @override
  State<RestaurantDiscoveryHome> createState() =>
      _RestaurantDiscoveryHomeState();
}

class _RestaurantDiscoveryHomeState extends State<RestaurantDiscoveryHome> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey =
      GlobalKey<RefreshIndicatorState>();

  bool _isLoading = false;
  bool _isMapView = false;
  String _selectedCategory = 'All';
  String _currentLocation = '123 Main Street, Downtown';

  List<Map<String, dynamic>> _restaurants = [];
  List<Map<String, dynamic>> _filteredRestaurants = [];

  @override
  void initState() {
    super.initState();
    _initializeData();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _initializeData() {
    _restaurants = [
      {
        "id": 1,
        "name": "Mario's Italian Kitchen",
        "cuisine": "Italian • Pizza • Pasta",
        "image":
            "https://images.unsplash.com/photo-1565299624946-b28f40a0ca4b?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
        "rating": 4.5,
        "deliveryTime": "25-35 min",
        "minimumOrder": "\$15.00",
        "deliveryFee": "\$2.99",
        "isOpen": true,
        "isFavorite": false,
        "discount": "20% OFF",
        "category": "Pizza",
      },
      {
        "id": 2,
        "name": "Golden Dragon",
        "cuisine": "Chinese • Asian Fusion",
        "image":
            "https://images.pexels.com/photos/1640777/pexels-photo-1640777.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
        "rating": 4.2,
        "deliveryTime": "30-45 min",
        "minimumOrder": "\$20.00",
        "deliveryFee": "\$0.00",
        "isOpen": true,
        "isFavorite": true,
        "category": "Chinese",
      },
      {
        "id": 3,
        "name": "Burger Palace",
        "cuisine": "American • Burgers • Fast Food",
        "image":
            "https://cdn.pixabay.com/photo/2016/03/05/19/02/hamburger-1238246_1280.jpg",
        "rating": 4.0,
        "deliveryTime": "15-25 min",
        "minimumOrder": "\$12.00",
        "deliveryFee": "\$1.99",
        "isOpen": true,
        "isFavorite": false,
        "discount": "Free Delivery",
        "category": "Fast Food",
      },
      {
        "id": 4,
        "name": "Sweet Dreams Bakery",
        "cuisine": "Desserts • Cakes • Pastries",
        "image":
            "https://images.pexels.com/photos/291528/pexels-photo-291528.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
        "rating": 4.7,
        "deliveryTime": "20-30 min",
        "minimumOrder": "\$10.00",
        "deliveryFee": "\$2.49",
        "isOpen": false,
        "isFavorite": false,
        "category": "Desserts",
      },
      {
        "id": 5,
        "name": "Spice Route",
        "cuisine": "Indian • Curry • Vegetarian",
        "image":
            "https://cdn.pixabay.com/photo/2017/06/16/11/38/indian-food-2408748_1280.jpg",
        "rating": 4.3,
        "deliveryTime": "35-50 min",
        "minimumOrder": "\$18.00",
        "deliveryFee": "\$3.49",
        "isOpen": true,
        "isFavorite": true,
        "category": "Indian",
      },
      {
        "id": 6,
        "name": "Green Leaf Cafe",
        "cuisine": "Healthy • Salads • Smoothies",
        "image":
            "https://images.pexels.com/photos/1640772/pexels-photo-1640772.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
        "rating": 4.4,
        "deliveryTime": "20-30 min",
        "minimumOrder": "\$14.00",
        "deliveryFee": "\$2.99",
        "isOpen": true,
        "isFavorite": false,
        "category": "Healthy",
      },
    ];

    _filteredRestaurants = List.from(_restaurants);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreRestaurants();
    }
  }

  Future<void> _refreshData() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    // Update restaurant availability and delivery times
    for (var restaurant in _restaurants) {
      restaurant["deliveryTime"] = _getRandomDeliveryTime();
      restaurant["isOpen"] =
          DateTime.now().hour >= 8 && DateTime.now().hour <= 22;
    }

    _filterRestaurants();

    setState(() {
      _isLoading = false;
    });
  }

  String _getRandomDeliveryTime() {
    final times = [
      "15-25 min",
      "20-30 min",
      "25-35 min",
      "30-45 min",
      "35-50 min"
    ];
    return times[DateTime.now().millisecond % times.length];
  }

  void _loadMoreRestaurants() {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    // Simulate loading more restaurants
    Future.delayed(const Duration(seconds: 1), () {
      final moreRestaurants = [
        {
          "id": _restaurants.length + 1,
          "name": "Ocean Breeze Seafood",
          "cuisine": "Seafood • Fish • Grilled",
          "image":
              "https://images.pexels.com/photos/566566/pexels-photo-566566.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
          "rating": 4.1,
          "deliveryTime": "40-55 min",
          "minimumOrder": "\$25.00",
          "deliveryFee": "\$3.99",
          "isOpen": true,
          "isFavorite": false,
          "category": "All",
        },
      ];

      setState(() {
        _restaurants.addAll(moreRestaurants);
        _filterRestaurants();
        _isLoading = false;
      });
    });
  }

  void _filterRestaurants() {
    setState(() {
      if (_selectedCategory == 'All') {
        _filteredRestaurants = List.from(_restaurants);
      } else {
        _filteredRestaurants = _restaurants
            .where((restaurant) => restaurant["category"] == _selectedCategory)
            .toList();
      }
    });
  }

  void _onCategorySelected(String category) {
    setState(() {
      _selectedCategory = category;
    });
    _filterRestaurants();
  }

  void _toggleFavorite(int restaurantId) {
    setState(() {
      final index = _restaurants.indexWhere((r) => r["id"] == restaurantId);
      if (index != -1) {
        _restaurants[index]["isFavorite"] =
            !(_restaurants[index]["isFavorite"] as bool);
        _filterRestaurants();
      }
    });
  }

  void _shareRestaurant(Map<String, dynamic> restaurant) {
    // Implement share functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sharing ${restaurant["name"]}...'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _navigateToRestaurantDetail(Map<String, dynamic> restaurant) {
    // Navigate to restaurant detail screen
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening ${restaurant["name"]}...'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _changeLocation() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: 40.h,
        margin: EdgeInsets.all(4.w),
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Container(
              width: 12.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              'Change Delivery Location',
              style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 3.h),
            TextField(
              decoration: InputDecoration(
                hintText: 'Enter new address...',
                prefixIcon: Padding(
                  padding: EdgeInsets.all(3.w),
                  child: CustomIconWidget(
                    iconName: 'search',
                    color: AppTheme.lightTheme.colorScheme.onSurface
                        .withValues(alpha: 0.6),
                    size: 20,
                  ),
                ),
              ),
            ),
            SizedBox(height: 3.h),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _currentLocation = '456 Oak Avenue, Uptown';
                });
                Navigator.pop(context);
                _refreshData();
              },
              child: const Text('Update Location'),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleMapView() {
    setState(() {
      _isMapView = !_isMapView;
    });

    if (_isMapView) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Map view coming soon!'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          Column(
            children: [
              LocationHeaderWidget(
                currentLocation: _currentLocation,
                onLocationTap: _changeLocation,
              ),
              Expanded(
                child: RefreshIndicator(
                  key: _refreshIndicatorKey,
                  onRefresh: _refreshData,
                  color: AppTheme.lightTheme.colorScheme.primary,
                  child: _filteredRestaurants.isEmpty && !_isLoading
                      ? _buildEmptyState()
                      : CustomScrollView(
                          controller: _scrollController,
                          slivers: [
                            SliverToBoxAdapter(
                              child: Column(
                                children: [
                                  const HeroBannerWidget(),
                                  CategoryChipsWidget(
                                    onCategorySelected: _onCategorySelected,
                                  ),
                                  SizedBox(height: 1.h),
                                ],
                              ),
                            ),
                            SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  if (index < _filteredRestaurants.length) {
                                    final restaurant =
                                        _filteredRestaurants[index];
                                    return RestaurantCardWidget(
                                      restaurant: restaurant,
                                      onTap: () => _navigateToRestaurantDetail(
                                          restaurant),
                                      onFavoriteToggle: () => _toggleFavorite(
                                          restaurant["id"] as int),
                                      onShare: () =>
                                          _shareRestaurant(restaurant),
                                    );
                                  } else if (_isLoading) {
                                    return _buildLoadingCard();
                                  }
                                  return null;
                                },
                                childCount: _filteredRestaurants.length +
                                    (_isLoading ? 2 : 0),
                              ),
                            ),
                            SliverToBoxAdapter(
                              child: SizedBox(height: 12.h),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
          FloatingMapButtonWidget(
            isMapView: _isMapView,
            onMapToggle: _toggleMapView,
          ),
        ],
      ),
      bottomNavigationBar: const CustomBottomBar(
        variant: CustomBottomBarVariant.customer,
        currentIndex: 0,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(8.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'restaurant',
              color: AppTheme.lightTheme.colorScheme.onSurface
                  .withValues(alpha: 0.3),
              size: 80,
            ),
            SizedBox(height: 3.h),
            Text(
              'No restaurants found',
              style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurface
                    .withValues(alpha: 0.6),
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              'Try expanding your delivery area or changing your location',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurface
                    .withValues(alpha: 0.5),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 4.h),
            ElevatedButton(
              onPressed: _changeLocation,
              child: const Text('Change Location'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingCard() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            height: 20.h,
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.onSurface
                  .withValues(alpha: 0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(4.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 60.w,
                  height: 2.h,
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.onSurface
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                SizedBox(height: 1.h),
                Container(
                  width: 40.w,
                  height: 1.5.h,
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.onSurface
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                SizedBox(height: 2.h),
                Row(
                  children: [
                    Container(
                      width: 20.w,
                      height: 1.5.h,
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.colorScheme.onSurface
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    SizedBox(width: 3.w),
                    Container(
                      width: 15.w,
                      height: 1.5.h,
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.colorScheme.onSurface
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}