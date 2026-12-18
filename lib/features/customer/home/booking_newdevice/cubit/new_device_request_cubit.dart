import 'package:dio/dio.dart';
import 'package:fixhome/features/customer/home/booking/cubit/booking_state.dart';
import 'package:fixhome/features/customer/home/booking_newdevice/api/new_device_request_api.dart';
import 'package:fixhome/features/customer/home/booking_newdevice/model/new_device_request_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum NewDeviceRequestStatus { initial, submitting, success, failure }

class NewDeviceRequestState {
  final NewDeviceRequestStatus status;
  final NewDeviceRequestModel? request;
  final String? errorMessage;

  const NewDeviceRequestState({
    this.status = NewDeviceRequestStatus.initial,
    this.request,
    this.errorMessage,
  });
}

class NewDeviceRequestCubit extends Cubit<NewDeviceRequestState> {
  final NewDeviceRequestApi _api;

  NewDeviceRequestCubit(this._api) : super(const NewDeviceRequestState());

  Future<void> submit({
    required int categoryId,
    required String deviceName,
    required BookingState booking,
  }) async {
    emit(
      const NewDeviceRequestState(status: NewDeviceRequestStatus.submitting),
    );

    final requestBody = <String, dynamic>{
      'category_id': categoryId,
      'device_name': deviceName.trim(),
      'issue_description': booking.issueDescription.trim(),
      'media_ids': booking.mediaIds,
      'requested_time_type': booking.requestedTimeType,
      'scheduled_at': booking.requestedTimeType == 'SCHEDULED'
          ? booking.scheduledAt?.toUtc().toIso8601String()
          : null,
      'ward_code': booking.wardCode.trim().isEmpty
          ? '20200'
          : booking.wardCode.trim(),
      'address': booking.address.trim(),
      'latitude': booking.latitude,
      'longitude': booking.longitude,
      'contact_name': booking.contactName.trim(),
      'contact_phone': booking.contactPhone.trim(),
      'customer_note': booking.customerNote.trim(),
    };

    try {
      final request = await _api.createRequest(requestBody);
      emit(
        NewDeviceRequestState(
          status: NewDeviceRequestStatus.success,
          request: request,
        ),
      );
    } on DioException catch (error) {
      final response = error.response?.data;
      final message = response is Map
          ? response['message']?.toString()
          : error.message;
      debugPrint(
        'CREATE NEW DEVICE REQUEST ERROR: '
        '${error.response?.statusCode} - ${error.response?.data}',
      );
      emit(
        NewDeviceRequestState(
          status: NewDeviceRequestStatus.failure,
          errorMessage: message ?? error.toString(),
        ),
      );
    } catch (error) {
      debugPrint('CREATE NEW DEVICE REQUEST ERROR: $error');
      emit(
        NewDeviceRequestState(
          status: NewDeviceRequestStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }
}
