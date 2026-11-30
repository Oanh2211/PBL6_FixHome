import 'package:fixhome/features/customer/activity/model/repair_order_model.dart';
import 'package:fixhome/features/shared/tracking/model/tracking_models.dart';

abstract class OrderTrackingState {}

class OrderTrackingInitial extends OrderTrackingState {}

class OrderTrackingLoading extends OrderTrackingState {}

class OrderTrackingLoaded extends OrderTrackingState {
  final RepairOrderModel order;
  final bool isConfirming;
  final String? actionError;
  final bool isConfirmSuccess;
  final CurrentTracking? tracking;
  final TrackingConnectionStatus trackingConnection;
  final String? trackingError;

  OrderTrackingLoaded(
    this.order, {
    this.isConfirming = false,
    this.actionError,
    this.isConfirmSuccess = false,
    this.tracking,
    this.trackingConnection = TrackingConnectionStatus.idle,
    this.trackingError,
  });

  OrderTrackingLoaded copyWith({
    RepairOrderModel? order,
    bool? isConfirming,
    String? actionError,
    bool? isConfirmSuccess,
    CurrentTracking? tracking,
    bool clearTracking = false,
    TrackingConnectionStatus? trackingConnection,
    String? trackingError,
  }) {
    return OrderTrackingLoaded(
      order ?? this.order,
      isConfirming: isConfirming ?? this.isConfirming,
      actionError: actionError,
      isConfirmSuccess: isConfirmSuccess ?? this.isConfirmSuccess,
      tracking: clearTracking ? null : tracking ?? this.tracking,
      trackingConnection: trackingConnection ?? this.trackingConnection,
      trackingError: trackingError,
    );
  }
}

class OrderTrackingError extends OrderTrackingState {
  final String message;
  OrderTrackingError(this.message);
}
