import 'package:fixhome/features/customer/activity/warranty/model/warranty_request_model.dart';

abstract class WarrantyDetailState {}

class WarrantyDetailInitial extends WarrantyDetailState {}

class WarrantyDetailLoading extends WarrantyDetailState {}

class WarrantyDetailLoaded extends WarrantyDetailState {
  final WarrantyRequestModel warranty;
  final bool isConfirmingSchedule;
  final String? actionError;

  WarrantyDetailLoaded({
    required this.warranty,
    this.isConfirmingSchedule = false,
    this.actionError,
  });

  WarrantyDetailLoaded copyWith({
    WarrantyRequestModel? warranty,
    bool? isConfirmingSchedule,
    String? actionError,
    bool clearActionError = false,
  }) {
    return WarrantyDetailLoaded(
      warranty: warranty ?? this.warranty,
      isConfirmingSchedule: isConfirmingSchedule ?? this.isConfirmingSchedule,
      actionError: clearActionError ? null : (actionError ?? this.actionError),
    );
  }
}

class WarrantyDetailError extends WarrantyDetailState {
  final String message;

  WarrantyDetailError(this.message);
}
