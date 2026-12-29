import 'package:easy_localization/easy_localization.dart';
import 'package:fixhome/common/constants/app_color.dart';
import 'package:fixhome/features/customer/activity/model/repair_order_model.dart';
import 'package:fixhome/features/customer/activity/warranty/api/warranty_api_service.dart';
import 'package:fixhome/features/customer/activity/warranty/cubit/warranty_detail_cubit.dart';
import 'package:fixhome/features/customer/activity/warranty/cubit/warranty_detail_state.dart';
import 'package:fixhome/features/customer/activity/warranty/model/warranty_request_model.dart';
import 'package:fixhome/features/customer/activity/warranty/page/warranty_device_header_card.dart';
import 'package:fixhome/features/customer/main/page/customer_main_page.dart';
import 'package:fixhome/features/shared/widget/app_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

class WarrantyTrackingPage extends StatelessWidget {
  final int warrantyId;
  final RepairOrderModel? order;

  const WarrantyTrackingPage({super.key, required this.warrantyId, this.order});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          WarrantyDetailCubit(WarrantyApiService())..loadDetail(warrantyId),
      child: _WarrantyTrackingView(warrantyId: warrantyId, order: order),
    );
  }
}

class _WarrantyTrackingView extends StatelessWidget {
  final int warrantyId;
  final RepairOrderModel? order;

  const _WarrantyTrackingView({required this.warrantyId, this.order});

  int _resolveCurrentStep(WarrantyRequestModel warranty) {
    final status = warranty.status.trim().toUpperCase();
    if (warranty.isCompletedOrClosed ||
        status == 'IN_PROGRESS' ||
        status == 'INSPECTING' ||
        status == 'REPAIRING') {
      return 2;
    }
    if (warranty.scheduledAt != null ||
        warranty.customerConfirmedAt != null ||
        status == 'SCHEDULED' ||
        status == 'CONTACTED' ||
        warranty.assignmentStatus.toUpperCase() == 'ACCEPTED') {
      return 1;
    }
    return 0;
  }

  Future<void> _openIssueVideo(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('customer.activity.repair_report.video_error'.tr()),
        ),
      );
      return;
    }

    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('customer.activity.repair_report.video_error'.tr()),
          ),
        );
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('customer.activity.repair_report.video_error'.tr()),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'customer.activity.warranty.tracking_title'.tr(),
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: BlocConsumer<WarrantyDetailCubit, WarrantyDetailState>(
        listener: (context, state) {
          if (state is WarrantyDetailLoaded && state.actionError != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.actionError!),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is WarrantyDetailLoading ||
              state is WarrantyDetailInitial) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (state is WarrantyDetailError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.error),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => context
                          .read<WarrantyDetailCubit>()
                          .loadDetail(warrantyId),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      child: Text('common.retry'.tr()),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is WarrantyDetailLoaded) {
            final warranty = state.warranty;
            final currentStep = _resolveCurrentStep(warranty);
            final tech = order?.matchedQuote?.technician;
            final deviceName =
                warranty.device?.deviceTypeName.isNotEmpty == true
                ? warranty.device!.deviceTypeName
                : (order?.deviceTypeName ??
                      order?.categoryName ??
                      'customer.activity.default_category'.tr());

            return Column(
              children: [
                Expanded(
                  child: RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () =>
                        context.read<WarrantyDetailCubit>().refresh(warrantyId),
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        WarrantyDeviceHeaderCard(
                          deviceName: deviceName,
                          technicianName: tech?.fullName,
                          technicianAvatarUrl: tech?.avatarUrl,
                          technicianRating: tech?.averageRating,
                        ),
                        const SizedBox(height: 14),

                        // Tiến trình xử lý dự kiến
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.show_chart_rounded,
                                    color: AppColors.primary,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'customer.activity.warranty.expected_progress'
                                        .tr(),
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              _TimelineStepRow(
                                title: 'customer.activity.warranty.step_1_title'
                                    .tr(),
                                description:
                                    'customer.activity.warranty.step_1_desc'
                                        .tr(),
                                isDone: true,
                                isActive: currentStep == 0,
                                isLast: false,
                              ),
                              _TimelineStepRow(
                                title: 'customer.activity.warranty.step_2_title'
                                    .tr(),
                                description:
                                    'customer.activity.warranty.step_2_desc'
                                        .tr(),
                                isDone: currentStep >= 1,
                                isActive: currentStep == 0 || currentStep == 1,
                                isLast: false,
                                extraContent: warranty.scheduledAt != null
                                    ? _ScheduleBox(
                                        scheduledAt: warranty.scheduledAt!,
                                        isConfirmed:
                                            warranty.customerConfirmedAt !=
                                            null,
                                        isLoading: state.isConfirmingSchedule,
                                        onConfirm: () => context
                                            .read<WarrantyDetailCubit>()
                                            .confirmSchedule(),
                                      )
                                    : null,
                              ),
                              _TimelineStepRow(
                                title: 'customer.activity.warranty.step_3_title'
                                    .tr(),
                                description:
                                    'customer.activity.warranty.step_3_desc'
                                        .tr(),
                                isDone: warranty.isCompletedOrClosed,
                                isActive: currentStep == 2,
                                isLast: true,
                              ),
                            ],
                          ),
                        ),

                        if (warranty.issueDescription.isNotEmpty ||
                            warranty.issueMedia.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'customer.activity.warranty.issue_detail_title'
                                      .tr(),
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (warranty.issueDescription.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    warranty.issueDescription,
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 13.5,
                                      height: 1.45,
                                    ),
                                  ),
                                ],
                                if (warranty.issueMedia.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: warranty.issueMedia
                                        .where((m) => m.fileUrl.isNotEmpty)
                                        .map((m) {
                                          final lowerType = m.mediaType
                                              .toLowerCase();
                                          final lowerUrl = m.fileUrl
                                              .toLowerCase();
                                          final isVideo =
                                              lowerType == 'video' ||
                                              lowerType.startsWith('video/') ||
                                              lowerUrl.contains('.mp4') ||
                                              lowerUrl.contains('.mov') ||
                                              lowerUrl.contains('.webm');

                                          return ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            child: SizedBox(
                                              width: 72,
                                              height: 72,
                                              child: isVideo
                                                  ? InkWell(
                                                      onTap: () =>
                                                          _openIssueVideo(
                                                            context,
                                                            m.fileUrl,
                                                          ),
                                                      child: Container(
                                                        color: AppColors
                                                            .surfaceMuted,
                                                        child: const Icon(
                                                          Icons
                                                              .play_circle_fill_rounded,
                                                          color:
                                                              AppColors.primary,
                                                          size: 34,
                                                        ),
                                                      ),
                                                    )
                                                  : AppNetworkImage(
                                                      url: m.fileUrl,
                                                      width: 72,
                                                      height: 72,
                                                      fit: BoxFit.cover,
                                                    ),
                                            ),
                                          );
                                        })
                                        .toList(),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],

                        if ((warranty.result != null &&
                                warranty.result!.isNotEmpty) ||
                            (warranty.notCoveredReason != null &&
                                warranty.notCoveredReason!.isNotEmpty)) ...[
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (warranty.result != null &&
                                    warranty.result!.isNotEmpty) ...[
                                  Text(
                                    'customer.activity.warranty.result_label'
                                        .tr(),
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    warranty.result!,
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                                if (warranty.notCoveredReason != null &&
                                    warranty.notCoveredReason!.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  Text(
                                    'customer.activity.warranty.not_covered_label'
                                        .tr(),
                                    style: const TextStyle(
                                      color: AppColors.error,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    warranty.notCoveredReason!,
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                // Bottom Back to Home Button
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (_) =>
                                  const MainCustomerPage(initialIndex: 0),
                            ),
                            (route) => false,
                          );
                        },
                        icon: const Icon(Icons.home_outlined, size: 18),
                        label: Text(
                          'customer.activity.warranty.back_home'.tr(),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryLight.withValues(
                            alpha: 0.12,
                          ),
                          foregroundColor: AppColors.primaryDark,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _TimelineStepRow extends StatelessWidget {
  final String title;
  final String description;
  final bool isDone;
  final bool isActive;
  final bool isLast;
  final Widget? extraContent;

  const _TimelineStepRow({
    required this.title,
    required this.description,
    required this.isDone,
    required this.isActive,
    required this.isLast,
    this.extraContent,
  });

  @override
  Widget build(BuildContext context) {
    final Color dotColor;
    final IconData? dotIcon;
    if (isDone) {
      dotColor = AppColors.primaryDark;
      dotIcon = Icons.check;
    } else if (isActive) {
      dotColor = const Color(0xFFEA580C);
      dotIcon = Icons.sync;
    } else {
      dotColor = AppColors.border;
      dotIcon = null;
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
                child: dotIcon != null
                    ? Icon(dotIcon, color: Colors.white, size: 13)
                    : null,
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: isDone ? AppColors.primaryLight : AppColors.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: (!isDone && isActive)
                          ? const Color(0xFFEA580C)
                          : (isDone
                                ? AppColors.textPrimary
                                : AppColors.textSecondary),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    description,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12.5,
                      height: 1.4,
                    ),
                  ),
                  if (extraContent != null) ...[
                    const SizedBox(height: 10),
                    extraContent!,
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScheduleBox extends StatelessWidget {
  final DateTime scheduledAt;
  final bool isConfirmed;
  final bool isLoading;
  final VoidCallback onConfirm;

  const _ScheduleBox({
    required this.scheduledAt,
    required this.isConfirmed,
    required this.isLoading,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final formatted = DateFormat(
      'HH:mm dd/MM/yyyy',
    ).format(scheduledAt.toLocal());

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.primaryLight.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.primaryLight.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'customer.activity.warranty.scheduled_at_label'.tr(
              args: [formatted],
            ),
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          if (isConfirmed)
            Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.success,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  'customer.activity.warranty.schedule_confirmed_badge'.tr(),
                  style: const TextStyle(
                    color: AppColors.success,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            )
          else
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : onConfirm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: isLoading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        'customer.activity.warranty.confirm_schedule_btn'.tr(),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
        ],
      ),
    );
  }
}
