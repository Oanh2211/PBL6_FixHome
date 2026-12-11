import 'package:dio/dio.dart';
import 'package:fixhome/features/customer/activity/warranty/api/warranty_api_service.dart';
import 'package:fixhome/features/customer/activity/warranty/cubit/warranty_detail_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class WarrantyDetailCubit extends Cubit<WarrantyDetailState> {
  final WarrantyApiService _apiService;

  WarrantyDetailCubit(this._apiService) : super(WarrantyDetailInitial());

  Future<void> loadDetail(int warrantyId) async {
    emit(WarrantyDetailLoading());
    try {
      final warranty = await _apiService.getWarrantyDetail(warrantyId);
      emit(WarrantyDetailLoaded(warranty: warranty));
    } on DioException catch (e) {
      emit(WarrantyDetailError(_extractError(e)));
    } catch (e) {
      emit(WarrantyDetailError(e.toString()));
    }
  }

  Future<void> refresh(int warrantyId) async {
    try {
      final warranty = await _apiService.getWarrantyDetail(warrantyId);
      emit(WarrantyDetailLoaded(warranty: warranty));
    } catch (_) {}
  }

  Future<void> confirmSchedule() async {
    final current = state;
    if (current is! WarrantyDetailLoaded || current.isConfirmingSchedule) {
      return;
    }

    emit(current.copyWith(isConfirmingSchedule: true, clearActionError: true));
    try {
      final updated = await _apiService.confirmSchedule(
        warrantyId: current.warranty.id,
        scheduleVersion: current.warranty.scheduleVersion,
      );
      // Reload full detail so all enriched fields remain populated
      try {
        final detail = await _apiService.getWarrantyDetail(current.warranty.id);
        emit(WarrantyDetailLoaded(warranty: detail));
      } catch (_) {
        emit(WarrantyDetailLoaded(warranty: updated));
      }
    } on DioException catch (e) {
      emit(
        current.copyWith(
          isConfirmingSchedule: false,
          actionError: _extractError(e),
        ),
      );
    } catch (e) {
      emit(
        current.copyWith(
          isConfirmingSchedule: false,
          actionError: e.toString(),
        ),
      );
    }
  }

  String _extractError(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic> && data['message'] != null) {
      return data['message'].toString();
    }
    return e.message ?? 'Request failed';
  }
}
