import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../api/technician_warranty_api.dart';
import '../model/warranty_request_model.dart';

abstract class TechnicianWarrantyState {}

class TechnicianWarrantyInitial extends TechnicianWarrantyState {}

class TechnicianWarrantyLoading extends TechnicianWarrantyState {}

class TechnicianWarrantyLoaded extends TechnicianWarrantyState {
  final List<TechnicianWarrantyRequestModel> requests;
  final String searchQuery;

  TechnicianWarrantyLoaded({required this.requests, this.searchQuery = ''});

  List<TechnicianWarrantyRequestModel> get filteredRequests {
    if (searchQuery.isEmpty) return requests;
    final query = searchQuery.toLowerCase();
    return requests.where((item) {
      return item.orderCode.toLowerCase().contains(query) ||
          item.customer.displayName.toLowerCase().contains(query) ||
          item.customer.phone.toLowerCase().contains(query) ||
          item.device.deviceTypeName.toLowerCase().contains(query);
    }).toList();
  }
}

class TechnicianWarrantyError extends TechnicianWarrantyState {
  final String message;
  TechnicianWarrantyError(this.message);
}

class TechnicianWarrantyCubit extends Cubit<TechnicianWarrantyState> {
  final TechnicianWarrantyApi _api;
  String _searchQuery = '';
  List<TechnicianWarrantyRequestModel> _requests = [];

  TechnicianWarrantyCubit(this._api) : super(TechnicianWarrantyInitial());

  Future<void> load({String? status}) async {
    emit(TechnicianWarrantyLoading());
    try {
      _requests = await _api.getRequests(status: status);
      _emitLoaded();
    } catch (e) {
      emit(TechnicianWarrantyError(_extractError(e)));
    }
  }

  void search(String query) {
    _searchQuery = query.trim().toLowerCase();
    _emitLoaded();
  }

  Future<TechnicianWarrantyRequestModel?> accept(
    TechnicianWarrantyRequestModel request,
  ) async {
    try {
      final updated = request.isTransferred
          ? await _api.accept(request.id)
          : await _api.acknowledge(request.id);
      await load();
      return updated;
    } catch (_) {
      return null;
    }
  }

  Future<bool> decline({required int id, required String reason}) async {
    try {
      await _api.decline(id: id, reason: reason);
      await load();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> proposeSchedule({
    required int id,
    required DateTime scheduledAt,
  }) async {
    try {
      await _api.proposeSchedule(id: id, scheduledAt: scheduledAt);
      await load();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> complete({
    required int id,
    required bool covered,
    required String result,
    String? notCoveredReason,
  }) async {
    try {
      await _api.complete(
        id: id,
        covered: covered,
        result: result,
        notCoveredReason: notCoveredReason,
      );
      await load();
      return true;
    } catch (_) {
      return false;
    }
  }

  void _emitLoaded() {
    emit(
      TechnicianWarrantyLoaded(requests: _requests, searchQuery: _searchQuery),
    );
  }

  String _extractError(Object error) {
    if (error is! DioException) {
      return 'technician.activity.warranty.action_error';
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
      case DioExceptionType.unknown:
        return 'technician.activity.warranty.network_error';
      case DioExceptionType.badResponse:
        switch (error.response?.statusCode) {
          case 401:
          case 403:
            return 'technician.activity.warranty.auth_error';
          case 502:
          case 503:
          case 504:
            return 'technician.activity.warranty.server_error';
          default:
            final data = error.response?.data;
            if (data is Map<String, dynamic>) {
              final message = data['message']?.toString();
              if (message != null && message.isNotEmpty) {
                return message;
              }
            }
            return 'technician.activity.warranty.action_error';
        }
      default:
        return 'technician.activity.warranty.action_error';
    }
  }
}
