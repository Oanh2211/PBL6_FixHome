import 'package:fixhome/features/customer/activity/model/repair_order_model.dart';
import 'package:fixhome/features/customer/activity/warranty/model/warranty_request_model.dart';

abstract class ActivityState {}

class ActivityInitial extends ActivityState {}

class ActivityLoading extends ActivityState {}

class ActivityLoaded extends ActivityState {
  final List<RepairOrderModel> activeOrders;
  final List<RepairOrderModel> completedOrders;
  final List<WarrantyRequestModel> warrantyRequests;
  final int selectedTabIndex; // 0: Đang tiến hành, 1: Lịch sử đã xong, 2: Bảo hành
  final int historyWarrantyFilter; // 0: Tất cả, 1: Còn bảo hành, 2: Hết bảo hành
  final int warrantyTabFilter; // 0: Tất cả, 1: Còn bảo hành, 2: Hết bảo hành

  ActivityLoaded({
    required this.activeOrders,
    required this.completedOrders,
    this.warrantyRequests = const [],
    this.selectedTabIndex = 0,
    this.historyWarrantyFilter = 0,
    this.warrantyTabFilter = 0,
  });

  List<WarrantyRequestModel> warrantiesForOrder(int orderId) {
    return warrantyRequests.where((w) => w.orderId == orderId).toList();
  }

  ActivityLoaded copyWith({
    List<RepairOrderModel>? activeOrders,
    List<RepairOrderModel>? completedOrders,
    List<WarrantyRequestModel>? warrantyRequests,
    int? selectedTabIndex,
    int? historyWarrantyFilter,
    int? warrantyTabFilter,
  }) {
    return ActivityLoaded(
      activeOrders: activeOrders ?? this.activeOrders,
      completedOrders: completedOrders ?? this.completedOrders,
      warrantyRequests: warrantyRequests ?? this.warrantyRequests,
      selectedTabIndex: selectedTabIndex ?? this.selectedTabIndex,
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
