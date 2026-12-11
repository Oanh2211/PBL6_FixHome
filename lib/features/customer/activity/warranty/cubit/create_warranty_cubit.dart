import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fixhome/features/customer/activity/warranty/api/warranty_api_service.dart';
import 'package:fixhome/features/customer/activity/warranty/cubit/create_warranty_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CreateWarrantyCubit extends Cubit<CreateWarrantyState> {
  final WarrantyApiService _apiService;
  static const int maxMediaFiles = 4;

  CreateWarrantyCubit(this._apiService) : super(const CreateWarrantyState());

  Future<void> uploadMediaFile({
    required File file,
    required String mediaType,
  }) async {
    if (state.mediaItems.length >= maxMediaFiles || state.isUploadingMedia) {
      return;
    }

    emit(state.copyWith(isUploadingMedia: true, clearError: true));
    try {
      final media = await _apiService.uploadMedia(
        file: file,
        mediaType: mediaType,
      );
      final updated = [
        ...state.mediaItems,
        UploadedWarrantyMediaItem(localFile: file, remoteMedia: media),
      ];
      emit(state.copyWith(mediaItems: updated, isUploadingMedia: false));
    } on DioException catch (e) {
      emit(
        state.copyWith(
          isUploadingMedia: false,
          errorMessage: _extractError(e),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isUploadingMedia: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void removeMediaAt(int index) {
    if (index < 0 || index >= state.mediaItems.length) return;
    final updated = List<UploadedWarrantyMediaItem>.from(state.mediaItems)
      ..removeAt(index);
    emit(state.copyWith(mediaItems: updated, clearError: true));
  }

  Future<void> submit({
    required int orderId,
    required String issueDescription,
  }) async {
    if (state.isSubmitting || state.isUploadingMedia) return;

    emit(state.copyWith(isSubmitting: true, clearError: true));
    try {
      final mediaIds = state.mediaItems
          .map((item) => item.remoteMedia.id)
          .where((id) => id > 0)
          .toList();

      final created = await _apiService.createWarrantyRequest(
        orderId: orderId,
        issueDescription: issueDescription.trim(),
        mediaIds: mediaIds,
      );

      emit(
        state.copyWith(
          isSubmitting: false,
          createdWarranty: created,
        ),
      );
    } on DioException catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: _extractError(e),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: e.toString(),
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
