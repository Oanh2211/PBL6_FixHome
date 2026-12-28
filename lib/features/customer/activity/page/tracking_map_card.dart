import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:fixhome/common/constants/app_color.dart';
import 'package:fixhome/features/customer/activity/model/repair_order_model.dart';
import 'package:fixhome/features/shared/tracking/model/tracking_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class TrackingMapCard extends StatefulWidget {
  final RepairOrderModel order;
  final CurrentTracking? tracking;
  final TrackingConnectionStatus connection;
  final String? error;

  const TrackingMapCard({
    super.key,
    required this.order,
    required this.tracking,
    required this.connection,
    required this.error,
  });

  @override
  State<TrackingMapCard> createState() => _TrackingMapCardState();
}

class _TrackingMapCardState extends State<TrackingMapCard> {
  final MapController _mapController = MapController();
  bool _mapReady = false;
  bool _initialCameraSet = false;
  bool _technicianCameraSet = false;

  LatLng? get _customerPosition {
    final latitude = widget.order.latitude;
    final longitude = widget.order.longitude;
    if (latitude == null ||
        longitude == null ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      return null;
    }
    return LatLng(latitude, longitude);
  }

  LatLng? get _technicianPosition {
    final location = widget.tracking?.location;
    final statusText = _statusText();
    if (location == null || !location.hasValidCoordinates) return null;
    return LatLng(location.latitude, location.longitude);
  }

  @override
  void didUpdateWidget(covariant TrackingMapCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tracking?.location == null &&
        widget.tracking?.location != null) {
      _fitToFirstTechnicianLocation();
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _onMapReady() {
    _mapReady = true;
    _fitInitialCamera();
  }

  void _fitInitialCamera() {
    if (!_mapReady || _initialCameraSet) return;
    final customer = _customerPosition;
    final technician = _technicianPosition;
    if (customer == null && technician == null) return;
    if (customer != null && technician != null) {
      _fitCustomerAndTechnician(customer, technician);
      _technicianCameraSet = true;
    } else {
      final position = technician ?? customer;
      if (position != null) _mapController.move(position, 14);
    }
    _initialCameraSet = true;
    if (technician != null) _technicianCameraSet = true;
  }

  void _fitToFirstTechnicianLocation() {
    if (!_mapReady || _technicianCameraSet) return;
    final customer = _customerPosition;
    final technician = _technicianPosition;
    if (technician == null) return;
    if (customer != null) {
      _fitCustomerAndTechnician(customer, technician);
    } else {
      _mapController.move(technician, 14);
    }
    _technicianCameraSet = true;
  }

  void _fitCustomerAndTechnician(LatLng customer, LatLng technician) {
    if ((customer.latitude - technician.latitude).abs() < 0.0001 &&
        (customer.longitude - technician.longitude).abs() < 0.0001) {
      _mapController.move(technician, 15);
      return;
    }
    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds.fromPoints([customer, technician]),
        padding: const EdgeInsets.all(48),
      ),
    );
  }

  Marker? _customerMarker() {
    final position = _customerPosition;
    if (position == null) return null;
    return Marker(
      point: position,
      width: 42,
      height: 42,
      child: const Icon(
        Icons.home_rounded,
        color: AppColors.error,
        size: 34,
      ),
    );
  }

  Marker? _technicianMarker(TrackingLocation? location) {
    final position = _technicianPosition;
    if (position == null) return null;
    return Marker(
      point: position,
      width: 46,
      height: 46,
      child: Transform.rotate(
        angle: (location?.heading ?? 0) * math.pi / 180,
        child: const Icon(
          Icons.navigation_rounded,
          color: AppColors.primary,
          size: 34,
        ),
      ),
    );
  }

  String? _statusText() {
    final tracking = widget.tracking;
    if (tracking?.status == 'ENDED') {
      return 'customer.activity.tracking.tracking_ended'.tr();
    }
    if (tracking?.isStale == true) {
      return 'customer.activity.tracking.location_stale'.tr();
    }
    if (widget.connection == TrackingConnectionStatus.reconnecting ||
        widget.connection == TrackingConnectionStatus.error) {
      return 'customer.activity.tracking.reconnecting'.tr();
    }
    if (tracking?.location != null) {
      return 'customer.activity.tracking.location_live'.tr();
    }
    return null;
  }

  Color _statusColor() {
    if (widget.tracking?.status == 'ENDED') return AppColors.textSecondary;
    if (widget.tracking?.isStale == true) return const Color(0xFFD97706);
    if (widget.tracking?.location != null) return AppColors.success;
    if (widget.connection == TrackingConnectionStatus.reconnecting ||
        widget.connection == TrackingConnectionStatus.error) {
      return const Color(0xFFD97706);
    }
    return AppColors.textSecondary;
  }

  @override
  Widget build(BuildContext context) {
    final customer = _customerPosition;
    final technician = _technicianPosition;
    final positions = [?customer, ?technician];
    final center = positions.isEmpty
        ? const LatLng(16.0544, 108.2022)
        : positions.first;
    final location = widget.tracking?.location;
    final statusText = _statusText();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'customer.activity.tracking.track_tech_on_way'.tr(),
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 210,
              width: double.infinity,
              child: FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: center,
                  initialZoom: 13,
                  onMapReady: _onMapReady,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.fixhome',
                  ),
                  MarkerLayer(
                    markers: [
                      ?_customerMarker(),
                      ?_technicianMarker(location),
                    ],
                  ),
                  RichAttributionWidget(
                    attributions: [
                      TextSourceAttribution(
                        'OpenStreetMap contributors',
                        onTap: () {},
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (statusText != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.circle, size: 9, color: _statusColor()),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    statusText,
                    style: TextStyle(
                      color: _statusColor(),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (location != null)
                  Text(
                    DateFormat.Hm().format(location.receivedAt.toLocal()),
                    style: const TextStyle(
                      color: AppColors.textHint,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ],
          if (widget.error != null) ...[
            const SizedBox(height: 6),
            Text(
              widget.error!.tr(),
              style: const TextStyle(color: AppColors.error, fontSize: 12),
            ),
          ],
          SizedBox(height: statusText != null ? 8 : 12),
          Row(
            children: [
              const Icon(Icons.home_rounded, color: AppColors.error, size: 17),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  widget.order.address,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
