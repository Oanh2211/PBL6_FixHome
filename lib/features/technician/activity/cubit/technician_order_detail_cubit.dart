import 'dart:convert';
import 'dart:core';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:fixhome/features/technician/activity/api/technician_activity_api.dart';
import 'package:fixhome/features/technician/activity/api/technician_location_tracking_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/technician_order_model.dart';

abstract class TechnicianOrderDetailState {}

class OrderDetailInitial extends TechnicianOrderDetailState {}

class OrderDetailLoading extends TechnicianOrderDetailState {}

class OrderDetailLoaded extends TechnicianOrderDetailState {
  final TechnicianOrderModel order;
  final bool isUpdating;
  final String? actionSuccessMessage;
  final String? actionErrorMessage;

  // State cục bộ quản lý luồng Chốt giá -> Nghiệm thu -> Hoàn thành
  final bool isQuoteSubmitted;
  final bool isCompletedLocally;
  final double savedFinalAmount;
  final String savedWorkPerformed;
  final int savedWarrantyDays;

  OrderDetailLoaded({
    required this.order,
    this.isUpdating = false,
    this.actionSuccessMessage,
    this.actionErrorMessage,
    this.isQuoteSubmitted = false,
    this.isCompletedLocally = false,
    this.savedFinalAmount = 0,
    this.savedWorkPerformed = '',
    this.savedWarrantyDays = 30,
  });

  OrderDetailLoaded copyWith({
    TechnicianOrderModel? order,
    bool? isUpdating,
    String? actionSuccessMessage,
    String? actionErrorMessage,
    bool? isQuoteSubmitted,
    bool? isCompletedLocally,
    double? savedFinalAmount,
    String? savedWorkPerformed,
    int? savedWarrantyDays,
  }) {
    return OrderDetailLoaded(
      order: order ?? this.order,
      isUpdating: isUpdating ?? this.isUpdating,
      actionSuccessMessage: actionSuccessMessage,
      actionErrorMessage: actionErrorMessage,
      isQuoteSubmitted: isQuoteSubmitted ?? this.isQuoteSubmitted,
      isCompletedLocally: isCompletedLocally ?? this.isCompletedLocally,
      savedFinalAmount: savedFinalAmount ?? this.savedFinalAmount,
      savedWorkPerformed: savedWorkPerformed ?? this.savedWorkPerformed,
      savedWarrantyDays: savedWarrantyDays ?? this.savedWarrantyDays,
    );
  }
}

class OrderDetailError extends TechnicianOrderDetailState {
  final String message;
  OrderDetailError(this.message);
}

class TechnicianOrderDetailCubit extends Cubit<TechnicianOrderDetailState> {
  final TechnicianActivityApi _api;

  TechnicianOrderDetailCubit(this._api) : super(OrderDetailInitial());

  String _quoteCacheKey(int orderId) => 'tech_final_quote_$orderId';

  Future<void> _saveQuoteCache({
    required int orderId,
    required double finalAmount,
    required String workPerformed,
    required int warrantyDays,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _quoteCacheKey(orderId),
      jsonEncode({
        'isQuoteSubmitted': true,
        'finalAmount': finalAmount,
        'workPerformed': workPerformed,
        'warrantyDays': warrantyDays,
      }),
    );
  }

  Future<Map<String, dynamic>?> _readQuoteCache(int orderId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_quoteCacheKey(orderId));
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> _clearQuoteCache(int orderId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_quoteCacheKey(orderId));
  }

  Future<void> fetchDetail(int orderId) async {
    emit(OrderDetailLoading());
    try {
      final order = await _api.getOrderDetail(orderId);
      final cachedQuote = await _readQuoteCache(orderId);

      final isDone =
          order.status == 'COMPLETED' || order.status == 'PENDING_ACCEPTANCE';

      if (isDone) {
        await _clearQuoteCache(orderId);
      }

      final hasSubmittedQuote =
          !isDone &&
          (order.isQuoteSubmitted ||
              (cachedQuote?['isQuoteSubmitted'] == true));

      final resolvedFinalAmount =
          order.finalAmount ??
          (cachedQuote?['finalAmount'] as num?)?.toDouble() ??
          0;

      final resolvedWork =
          (cachedQuote?['workPerformed'] as String?) ??
          (order.workPerformed.isNotEmpty
              ? order.workPerformed
              : order.issueDescription);

      final resolvedWarranty =
          (cachedQuote?['warrantyDays'] as num?)?.toInt() ??
          order.warrantyDurationDays;

      emit(
        OrderDetailLoaded(
          order: order.copyWith(
            finalAmount: resolvedFinalAmount > 0 ? resolvedFinalAmount : null,
            isQuoteSubmitted: hasSubmittedQuote,
          ),
          isQuoteSubmitted: hasSubmittedQuote || isDone,
          isCompletedLocally: isDone,
          savedFinalAmount: resolvedFinalAmount,
          savedWorkPerformed: resolvedWork,
          savedWarrantyDays: resolvedWarranty,
        ),
      );
      if (order.status == 'TRAVELLING') {
        await _startLocationTracking(order.id);
      }
    } catch (e) {
      emit(OrderDetailError(e.toString()));
    }
  }

  Future<bool> _startLocationTracking(int orderId) async {
    try {
      await TechnicianLocationTrackingService.instance.start(
        orderId,
        onUploadError: _showLocationUploadError,
      );
      return true;
    } on LocationTrackingException catch (error) {
      final messageKey = switch (error.code) {
        'permission_denied' =>
          'technician.activity.tracking.permission_required',
        'location_disabled' => 'technician.activity.tracking.location_disabled',
        'location_timeout' => 'technician.activity.tracking.location_timeout',
        _ => 'technician.activity.tracking.location_unavailable',
      };
      final currentState = state;
      if (currentState is OrderDetailLoaded) {
        emit(currentState.copyWith(actionErrorMessage: messageKey));
      }
      return false;
    } catch (_) {
      final currentState = state;
      if (currentState is OrderDetailLoaded) {
        emit(
          currentState.copyWith(
            actionErrorMessage:
                'technician.activity.tracking.location_unavailable',
          ),
        );
      }
      return false;
    }
  }

  void _showLocationUploadError() {
    if (isClosed) return;
    final currentState = state;
    if (currentState is OrderDetailLoaded) {
      emit(
        currentState.copyWith(
          actionErrorMessage: 'technician.activity.tracking.upload_failed',
        ),
      );
    }
  }

  Future<bool> cancelOrder({required String reason}) async {
    final currentState = state;
    if (currentState is! OrderDetailLoaded) return false;
    final order = currentState.order;
    if (!order.canBeCancelledByTechnician || currentState.isQuoteSubmitted) {
      emit(
        currentState.copyWith(
          actionErrorMessage: 'technician.activity.detail.cancel_not_allowed',
        ),
      );
      return false;
    }

    emit(currentState.copyWith(isUpdating: true));
    try {
      final updated = await _api.cancelOrder(order.id, reason: reason);
      if (order.status == 'TRAVELLING') {
        await TechnicianLocationTrackingService.instance.stop();
      }
      emit(
        currentState.copyWith(
          order: updated.copyWith(
            status: 'CANCELLED',
            categoryName: order.categoryName,
            deviceName: order.deviceName,
            deviceIconUrl: order.deviceIconUrl,
          ),
          isUpdating: false,
          actionSuccessMessage: 'technician.activity.detail.cancel_success',
        ),
      );
      return true;
    } catch (error) {
      emit(
        currentState.copyWith(
          isUpdating: false,
          actionErrorMessage: _apiErrorMessage(error),
        ),
      );
      return false;
    }
  }

  String _apiErrorMessage(Object error) {
    if (error is DioException && error.response != null) {
      final response = error.response!;
      final data = response.data;
      String? detail;
      if (data is Map) {
        detail =
            data['message']?.toString() ??
            data['detail']?.toString() ??
            data['error']?.toString();
      } else if (data is String && data.trim().isNotEmpty) {
        detail = data.trim();
      }
      final status = 'HTTP ${response.statusCode}';
      return detail == null || detail.isEmpty ? status : '$status: $detail';
    }
    return error.toString();
  }

  /// Chuyển trạng thái các bước đầu: TECHNICIAN_SELECTED -> TRAVELLING -> ARRIVED -> REPAIRING
  Future<void> progressNextStatus() async {
    final currentState = state;
    if (currentState is! OrderDetailLoaded) return;
    final order = currentState.order;

    emit(currentState.copyWith(isUpdating: true));
    try {
      TechnicianOrderModel updated;
      var finalLocationSynced = true;
      switch (order.status) {
        case 'TECHNICIAN_SELECTED':
          updated = await _api.startTravelling(order.id);
          final trackingStarted = await _startLocationTracking(order.id);
          final trackingState = state;
          if (!trackingStarted) {
            final failedState = state;
            if (failedState is OrderDetailLoaded) {
              emit(
                failedState.copyWith(
                  order: updated,
                  isUpdating: false,
                  actionErrorMessage: failedState.actionErrorMessage,
                ),
              );
            }
            return;
          }
          if (trackingState is OrderDetailLoaded &&
              trackingState.actionErrorMessage != null) {
            emit(
              trackingState.copyWith(
                order: updated,
                isUpdating: false,
                actionErrorMessage: trackingState.actionErrorMessage,
              ),
            );
            return;
          }
          break;
        case 'TRAVELLING':
          try {
            finalLocationSynced = await TechnicianLocationTrackingService
                .instance
                .stopAndFlush();
          } catch (_) {
            finalLocationSynced = false;
          }
          try {
            updated = await _api.arriveAtLocation(order.id);
          } catch (error) {
            await _startLocationTracking(order.id);
            final latestState = state;
            final errorMessage = latestState is OrderDetailLoaded
                ? latestState.actionErrorMessage ?? error.toString()
                : error.toString();
            if (latestState is OrderDetailLoaded) {
              emit(
                latestState.copyWith(
                  order: order,
                  isUpdating: false,
                  actionErrorMessage: errorMessage,
                ),
              );
            }
            return;
          }
          break;
        case 'ARRIVED':
          updated = await _api.startRepair(order.id);
          break;
        default:
          updated = order;
      }

      updated = updated.copyWith(
        categoryName: order.categoryName,
        deviceName: order.deviceName,
        deviceIconUrl: order.deviceIconUrl,
        issueMedia: updated.issueMedia.isEmpty
            ? order.issueMedia
            : updated.issueMedia,
      );

      try {
        final fresh = await _api.getOrderDetail(order.id);
        if (fresh.issueMedia.isNotEmpty) {
          updated = fresh.copyWith(
            status: updated.status,
            categoryName: order.categoryName,
            deviceName: order.deviceName,
            deviceIconUrl: order.deviceIconUrl,
            issueMedia: fresh.issueMedia,
          );
        }
      } catch (_) {}

      emit(
        currentState.copyWith(
          order: updated,
          isUpdating: false,
          actionSuccessMessage: finalLocationSynced
              ? 'technician.activity.detail.status_updated'
              : 'technician.activity.tracking.final_location_not_sent',
        ),
      );
    } catch (e) {
      emit(
        currentState.copyWith(
          isUpdating: false,
          actionErrorMessage: e.toString(),
        ),
      );
    }
  }

  /// Bước 4 -> 5: Gửi chốt giá (PUT /quote) & lưu lại giá tổng cuối cùng, cập nhật thẳng UI sang bước Nghiệm thu
  Future<bool> submitFinalQuote(FinalQuoteRequestModel request) async {
    final currentState = state;
    if (currentState is! OrderDetailLoaded) return false;
    final order = currentState.order;

    emit(currentState.copyWith(isUpdating: true));
    try {
      await _api.submitFinalQuote(order.id, request);

      final summaryWork = request.items
          .map((e) => '${e.itemName} (x${e.quantity})')
          .join(', ');
      final resolvedWork = summaryWork.isNotEmpty ? summaryWork : request.note;

      // Lưu bền vững vào SharedPreferences để thoát ra quay lại vẫn giữ trạng thái đã chốt giá
      await _saveQuoteCache(
        orderId: order.id,
        finalAmount: request.estimatedMaxAmount,
        workPerformed: resolvedWork,
        warrantyDays: request.warrantyDurationDays,
      );

      emit(
        currentState.copyWith(
          order: order.copyWith(
            finalAmount: request.estimatedMaxAmount,
            isQuoteSubmitted: true,
            workPerformed: resolvedWork,
            warrantyDurationDays: request.warrantyDurationDays,
          ),
          isUpdating: false,
          isQuoteSubmitted: true,
          savedFinalAmount: request.estimatedMaxAmount,
          savedWorkPerformed: resolvedWork,
          savedWarrantyDays: request.warrantyDurationDays,
          actionSuccessMessage:
              'technician.activity.final_quote.submit_success',
        ),
      );
      return true;
    } catch (e) {
      emit(
        currentState.copyWith(
          isUpdating: false,
          actionErrorMessage: e.toString(),
        ),
      );
      return false;
    }
  }

  /// Bước 5 -> 6: Upload ảnh nghiệm thu lấy media_ids -> Gọi POST /complete kèm savedFinalAmount -> Cập nhật UI Hoàn thành
  Future<bool> submitAcceptanceAndComplete({
    required String workPerformed,
    required String completionNote,
    required List<File> evidenceFiles,
  }) async {
    final currentState = state;
    if (currentState is! OrderDetailLoaded) return false;
    final order = currentState.order;

    emit(currentState.copyWith(isUpdating: true));
    try {
      final updated = await _api.completeOrder(
        order.id,
        finalAmount: currentState.savedFinalAmount,
        workPerformed: workPerformed,
        completionNote: completionNote,
        warrantyDurationDays: currentState.savedWarrantyDays,
        evidenceFiles: evidenceFiles,
      );

      await TechnicianLocationTrackingService.instance.stop();
      await _clearQuoteCache(order.id);

      emit(
        currentState.copyWith(
          order: updated.copyWith(
            status: 'COMPLETED',
            categoryName: order.categoryName,
            deviceName: order.deviceName,
            deviceIconUrl: order.deviceIconUrl,
            finalAmount: currentState.savedFinalAmount,
            isQuoteSubmitted: true,
            issueMedia: updated.issueMedia.isEmpty
                ? order.issueMedia
                : updated.issueMedia,
          ),
          isUpdating: false,
          isCompletedLocally: true,
          actionSuccessMessage: 'technician.activity.detail.status_updated',
        ),
      );
      return true;
    } catch (e) {
      emit(
        currentState.copyWith(
          isUpdating: false,
          actionErrorMessage: e.toString(),
        ),
      );
      return false;
    }
  }

  @override
  Future<void> close() async {
    TechnicianLocationTrackingService.instance.detachErrorListener();
    return super.close();
  }
}
