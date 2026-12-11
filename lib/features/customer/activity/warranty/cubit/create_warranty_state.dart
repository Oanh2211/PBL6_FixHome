import 'dart:io';

import 'package:fixhome/features/customer/activity/warranty/model/warranty_request_model.dart';
import 'package:fixhome/features/customer/home/booking/models/media_model.dart';

class UploadedWarrantyMediaItem {
  final File localFile;
  final MediaModel remoteMedia;

  const UploadedWarrantyMediaItem({
    required this.localFile,
    required this.remoteMedia,
  });
}

class CreateWarrantyState {
  final List<UploadedWarrantyMediaItem> mediaItems;
  final bool isUploadingMedia;
  final bool isSubmitting;
  final WarrantyRequestModel? createdWarranty;
  final String? errorMessage;

  const CreateWarrantyState({
    this.mediaItems = const [],
    this.isUploadingMedia = false,
    this.isSubmitting = false,
    this.createdWarranty,
    this.errorMessage,
  });

  CreateWarrantyState copyWith({
    List<UploadedWarrantyMediaItem>? mediaItems,
    bool? isUploadingMedia,
    bool? isSubmitting,
    WarrantyRequestModel? createdWarranty,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CreateWarrantyState(
      mediaItems: mediaItems ?? this.mediaItems,
      isUploadingMedia: isUploadingMedia ?? this.isUploadingMedia,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      createdWarranty: createdWarranty ?? this.createdWarranty,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
