import 'package:fixhome/features/customer/activity/api/activity_api_service.dart';
import 'package:fixhome/features/customer/activity/model/repair_order_model.dart';
import 'package:fixhome/features/customer/activity/warranty/api/warranty_api_service.dart';
import 'package:fixhome/features/customer/activity/warranty/model/warranty_request_model.dart';
import 'package:fixhome/features/customer/home/booking_newdevice/api/new_device_request_api.dart';
import 'package:fixhome/features/customer/home/booking_newdevice/model/new_device_request_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'activity_state.dart';

class ActivityCubit extends Cubit<ActivityState> {
  final ActivityApiService _apiService;
  final WarrantyApiService _warrantyApiService;
  final NewDeviceRequestApi _newDeviceRequestApi;

  ActivityCubit(
    this._apiService, {
    WarrantyApiService? warrantyApiService,
    NewDeviceRequestApi? newDeviceRequestApi,
  }) : _warrantyApiService = warrantyApiService ?? WarrantyApiService(),
       _newDeviceRequestApi = newDeviceRequestApi ?? NewDeviceRequestApi(),
       super(ActivityInitial());

  Future<void> loadOrders({int? preserveTabIndex}) async {
    final prevState = state;
    final selectedTab =
        preserveTabIndex ??
        (prevState is ActivityLoaded ? prevState.selectedTabIndex : 0);
    final historyFilter = prevState is ActivityLoaded
        ? prevState.historyWarrantyFilter
        : 0;
    final warrantyFilter = prevState is ActivityLoaded
        ? prevState.warrantyTabFilter
        : 0;
    final activeRequestFilter = prevState is ActivityLoaded
        ? prevState.activeRequestFilter
        : 0;

    if (prevState is! ActivityLoaded) {
      emit(ActivityLoading());
    }

    try {
      final results = await Future.wait([
        _apiService.getRepairOrders(page: 0, size: 50),
        _fetchWarrantyRequestsSafe(),
        _newDeviceRequestApi.getRequests(page: 0, size: 50),
      ]);

      final allValidOrders = results[0] as List<RepairOrderModel>;
      final warranties = results[1] as List<WarrantyRequestModel>;
      final newDeviceRequests = (results[2] as List<NewDeviceRequestModel>)
          .where((request) => !request.isApproved)
          .toList();

      final activeOrders = <RepairOrderModel>[];
      final completedOrders = <RepairOrderModel>[];

      for (final order in allValidOrders) {
        if (order.status.toUpperCase() == 'COMPLETED') {
          completedOrders.add(order);
        } else {
          activeOrders.add(order);
        }
      }

      emit(
        ActivityLoaded(
          activeOrders: activeOrders,
          completedOrders: completedOrders,
          newDeviceRequests: newDeviceRequests,
          warrantyRequests: warranties,
          selectedTabIndex: selectedTab,
          activeRequestFilter: activeRequestFilter,
          historyWarrantyFilter: historyFilter,
          warrantyTabFilter: warrantyFilter,
        ),
      );
    } catch (e) {
      emit(ActivityError(e.toString()));
    }
  }

  Future<List<WarrantyRequestModel>> _fetchWarrantyRequestsSafe() async {
    try {
      final page = await _warrantyApiService.getWarrantyRequests(
        page: 0,
        size: 50,
      );
      return page.content;
    } catch (_) {
      if (state is ActivityLoaded) {
        return (state as ActivityLoaded).warrantyRequests;
      }
      return [];
    }
  }

  Future<void> refreshWarranties() async {
    final currentState = state;
    if (currentState is! ActivityLoaded) return;

    try {
      final page = await _warrantyApiService.getWarrantyRequests(
        page: 0,
        size: 50,
      );
      final latestState = state;
      if (latestState is ActivityLoaded) {
        emit(latestState.copyWith(warrantyRequests: page.content));
      }
    } catch (_) {}
  }

  void addCreatedWarranty(WarrantyRequestModel warranty) {
    final currentState = state;
    if (currentState is! ActivityLoaded) return;

    final exists = currentState.warrantyRequests.any(
      (w) => w.id == warranty.id,
    );
    final updatedList = exists
        ? currentState.warrantyRequests
              .map((w) => w.id == warranty.id ? warranty : w)
              .toList()
        : [warranty, ...currentState.warrantyRequests];

    emit(currentState.copyWith(warrantyRequests: updatedList));
    refreshWarranties();
  }

  void switchTab(int index) {
    final currentState = state;
    if (currentState is ActivityLoaded) {
      emit(currentState.copyWith(selectedTabIndex: index));
    }
  }

  void switchActiveRequestFilter(int filter) {
    final currentState = state;
    if (currentState is ActivityLoaded) {
      emit(currentState.copyWith(activeRequestFilter: filter));
    }
  }

  void switchHistoryFilter(int filter) {
    final currentState = state;
    if (currentState is ActivityLoaded) {
      emit(currentState.copyWith(historyWarrantyFilter: filter));
    }
  }

  void switchWarrantyTabFilter(int filter) {
    final currentState = state;
    if (currentState is ActivityLoaded) {
      emit(currentState.copyWith(warrantyTabFilter: filter));
    }
  }
}
