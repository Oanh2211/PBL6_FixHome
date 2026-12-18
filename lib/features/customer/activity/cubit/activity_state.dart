import 'package:fixhome/features/customer/activity/model/repair_order_model.dart';
import 'package:fixhome/features/customer/activity/warranty/model/warranty_request_model.dart';
import 'package:fixhome/features/customer/home/booking_newdevice/model/new_device_request_model.dart';

abstract class ActivityState {}

class ActivityInitial extends ActivityState {}

class ActivityLoading extends ActivityState {}

class ActivityLoaded extends ActivityState {
  final List<RepairOrderModel> activeOrders;
  final List<RepairOrderModel> completedOrders;
  final List<WarrantyRequestModel> warrantyRequests;
  final List<NewDeviceRequestModel> newDeviceRequests;
  final int
  selectedTabIndex; // 0: Đang tiến hành, 1: Lịch sử đã xong, 2: Bảo hành
  final int activeRequestFilter; // 0: Tất cả, 1: Yêu cầu thiết bị mới
  final int
  historyWarrantyFilter; // 0: Tất cả, 1: Còn bảo hành, 2: Hết bảo hành
  final int warrantyTabFilter; // 0: Tất cả, 1: Còn bảo hành, 2: Hết bảo hành

  ActivityLoaded({
    required this.activeOrders,
    required this.completedOrders,
    this.newDeviceRequests = const [],
    this.warrantyRequests = const [],
    this.selectedTabIndex = 0,
    this.activeRequestFilter = 0,
    this.historyWarrantyFilter = 0,
    this.warrantyTabFilter = 0,
  });

  List<WarrantyRequestModel> warrantiesForOrder(int orderId) {
    return warrantyRequests.where((w) => w.orderId == orderId).toList();
  }

  ActivityLoaded copyWith({
    List<RepairOrderModel>? activeOrders,
    List<RepairOrderModel>? completedOrders,
    List<NewDeviceRequestModel>? newDeviceRequests,
    List<WarrantyRequestModel>? warrantyRequests,
    int? selectedTabIndex,
    int? activeRequestFilter,
    int? historyWarrantyFilter,
    int? warrantyTabFilter,
  }) {
    return ActivityLoaded(
      activeOrders: activeOrders ?? this.activeOrders,
      completedOrders: completedOrders ?? this.completedOrders,
      newDeviceRequests: newDeviceRequests ?? this.newDeviceRequests,
      warrantyRequests: warrantyRequests ?? this.warrantyRequests,
      selectedTabIndex: selectedTabIndex ?? this.selectedTabIndex,
      activeRequestFilter: activeRequestFilter ?? this.activeRequestFilter,
      historyWarrantyFilter:
          historyWarrantyFilter ?? this.historyWarrantyFilter,
      warrantyTabFilter: warrantyTabFilter ?? this.warrantyTabFilter,
    );
  }
}

class ActivityError extends ActivityState {
  final String message;
  ActivityError(this.message);
}
