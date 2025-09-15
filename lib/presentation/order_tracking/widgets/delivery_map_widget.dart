import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class DeliveryMapWidget extends StatefulWidget {
  final LatLng restaurantLocation;
  final LatLng customerLocation;
  final LatLng? riderLocation;
  final String orderStatus;

  const DeliveryMapWidget({
    super.key,
    required this.restaurantLocation,
    required this.customerLocation,
    this.riderLocation,
    required this.orderStatus,
  });

  @override
  State<DeliveryMapWidget> createState() => _DeliveryMapWidgetState();
}

class _DeliveryMapWidgetState extends State<DeliveryMapWidget> {
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};

  @override
  void initState() {
    super.initState();
    _setupMarkers();
  }

  @override
  void didUpdateWidget(DeliveryMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.riderLocation != widget.riderLocation ||
        oldWidget.orderStatus != widget.orderStatus) {
      _setupMarkers();
    }
  }

  void _setupMarkers() {
    _markers.clear();
    _polylines.clear();

    // Restaurant marker
    _markers.add(
      Marker(
        markerId: const MarkerId('restaurant'),
        position: widget.restaurantLocation,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
        infoWindow: const InfoWindow(
          title: 'Restaurant',
          snippet: 'Pickup location',
        ),
      ),
    );

    // Customer marker
    _markers.add(
      Marker(
        markerId: const MarkerId('customer'),
        position: widget.customerLocation,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        infoWindow: const InfoWindow(
          title: 'Delivery Address',
          snippet: 'Your location',
        ),
      ),
    );

    // Rider marker (if available)
    if (widget.riderLocation != null) {
      _markers.add(
        Marker(
          markerId: const MarkerId('rider'),
          position: widget.riderLocation!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: const InfoWindow(
            title: 'Delivery Rider',
            snippet: 'On the way',
          ),
        ),
      );

      // Add route polyline
      _addRoutePolyline();
    }

    if (mounted) {
      setState(() {});
    }
  }

  void _addRoutePolyline() {
    if (widget.riderLocation == null) return;

    final routePoints = <LatLng>[];

    // Determine route based on order status
    if (widget.orderStatus.toLowerCase() == 'on_way') {
      // Route from rider to customer
      routePoints.addAll([
        widget.riderLocation!,
        widget.customerLocation,
      ]);
    } else {
      // Route from restaurant to rider to customer
      routePoints.addAll([
        widget.restaurantLocation,
        widget.riderLocation!,
        widget.customerLocation,
      ]);
    }

    _polylines.add(
      Polyline(
        polylineId: const PolylineId('delivery_route'),
        points: routePoints,
        color: AppTheme.lightTheme.primaryColor,
        width: 4,
        patterns: [PatternItem.dash(20), PatternItem.gap(10)],
      ),
    );
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    _fitMarkersInView();
  }

  void _fitMarkersInView() {
    if (_mapController == null || _markers.isEmpty) return;

    final bounds = _calculateBounds();
    _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 20.w),
    );
  }

  LatLngBounds _calculateBounds() {
    final positions = _markers.map((marker) => marker.position).toList();

    double minLat = positions.first.latitude;
    double maxLat = positions.first.latitude;
    double minLng = positions.first.longitude;
    double maxLng = positions.first.longitude;

    for (final position in positions) {
      minLat = minLat < position.latitude ? minLat : position.latitude;
      maxLat = maxLat > position.latitude ? maxLat : position.latitude;
      minLng = minLng < position.longitude ? minLng : position.longitude;
      maxLng = maxLng > position.longitude ? maxLng : position.longitude;
    }

    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: 40.h,
      width: double.infinity,
      decoration: BoxDecoration(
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3.w),
        child: Stack(
          children: [
            GoogleMap(
              onMapCreated: _onMapCreated,
              initialCameraPosition: CameraPosition(
                target: widget.restaurantLocation,
                zoom: 14.0,
              ),
              markers: _markers,
              polylines: _polylines,
              mapType: MapType.normal,
              myLocationEnabled: false,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
            ),
            Positioned(
              top: 2.h,
              right: 2.w,
              child: Column(
                children: [
                  _buildMapButton(
                    context,
                    icon: 'my_location',
                    onTap: _fitMarkersInView,
                    tooltip: 'Center map',
                  ),
                  SizedBox(height: 1.h),
                  _buildMapButton(
                    context,
                    icon: 'refresh',
                    onTap: () => _setupMarkers(),
                    tooltip: 'Refresh',
                  ),
                ],
              ),
            ),
            if (widget.riderLocation == null)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(3.w),
                      bottomRight: Radius.circular(3.w),
                    ),
                  ),
                  child: Row(
                    children: [
                      CustomIconWidget(
                        iconName: 'info_outline',
                        color: theme.colorScheme.primary,
                        size: 5.w,
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: Text(
                          'Waiting for rider assignment...',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapButton(
    BuildContext context, {
    required String icon,
    required VoidCallback onTap,
    required String tooltip,
  }) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 10.w,
        height: 10.w,
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(2.w),
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.shadow.withValues(alpha: 0.1),
              offset: const Offset(0, 2),
              blurRadius: 4,
              spreadRadius: 0,
            ),
          ],
        ),
        child: Center(
          child: CustomIconWidget(
            iconName: icon,
            color: theme.colorScheme.onSurface,
            size: 5.w,
          ),
        ),
      ),
    );
  }
}
