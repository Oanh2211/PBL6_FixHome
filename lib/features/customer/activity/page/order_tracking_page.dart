import 'dart:async';

import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:fixhome/common/constants/app_color.dart';
import 'package:fixhome/features/customer/activity/api/activity_api_service.dart';
import 'package:fixhome/features/customer/activity/page/customer_review_page.dart';
import 'package:fixhome/features/customer/activity/page/quote_detail_page.dart';
import 'package:fixhome/features/customer/activity/page/repair_report_page.dart';
import 'package:fixhome/features/customer/activity/page/tracking_map_card.dart';
import 'package:fixhome/features/customer/chat/page/chat_page.dart';
import 'package:fixhome/features/customer/account/complaint/page/create_complaint_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../cubit/order_tracking_cubit.dart';
import '../cubit/order_tracking_state.dart';

class OrderTrackingPage extends StatelessWidget {
  final int orderId;

  const OrderTrackingPage({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          OrderTrackingCubit(ActivityApiService())..fetchOrderDetail(orderId),
      child: _OrderTrackingView(orderId: orderId),
    );
  }
}

class _OrderTrackingView extends StatefulWidget {
  final int orderId;

  const _OrderTrackingView({required this.orderId});

  @override
  State<_OrderTrackingView> createState() => _OrderTrackingViewState();
}

class _OrderTrackingViewState extends State<_OrderTrackingView> {
  bool _hasReviewed = false;
  bool _isCheckingReview = false;
  bool _reviewStatusChecked = false;
  bool _reviewStatusFailed = false;

  Future<void> _openIssueVideo(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  bool _isVideo(String mediaType, String url) {
    final type = mediaType.toLowerCase();
    final lowerUrl = url.toLowerCase();
    return type == 'video' ||
        type.startsWith('video/') ||
        lowerUrl.contains('.mp4') ||
        lowerUrl.contains('.mov') ||
        lowerUrl.contains('.webm');
  }

  Future<void> _checkReviewStatus(int orderId) async {
    setState(() => _isCheckingReview = true);
    try {
      final review = await ActivityApiService().getOrderReview(orderId);
      if (!mounted) return;
      setState(() {
        _hasReviewed = review != null;
        _reviewStatusChecked = true;
        _reviewStatusFailed = false;
      });
    } on DioException {
      if (!mounted) return;
      setState(() {
        _reviewStatusChecked = true;
        _reviewStatusFailed = true;
      });
    } on FormatException {
      if (!mounted) return;
      setState(() {
        _reviewStatusChecked = true;
        _reviewStatusFailed = true;
      });
    } finally {
      if (mounted) setState(() => _isCheckingReview = false);
    }
  }

  Future<void> _openReview({
    required int orderId,
    required String technicianName,
    String? technicianAvatarUrl,
  }) async {
    final submitted = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CustomerReviewPage(
          orderId: orderId,
          technicianName: technicianName,
          technicianAvatarUrl: technicianAvatarUrl,
        ),
      ),
    );
    if (!mounted || submitted != true) return;
    setState(() {
      _hasReviewed = true;
      _reviewStatusChecked = true;
      _reviewStatusFailed = false;
    });
  }

  int _getCurrentStepIndex(String status) {
    switch (status.toUpperCase()) {
      case 'TECHNICIAN_SELECTED':
        return 1;
      case 'TRAVELLING':
        return 2;
      case 'ARRIVED':
      case 'REPAIRING':
        return 3;
      case 'PENDING_ACCEPTANCE':
        // Đã xong bước 4 (KTV chốt giá) -> chuyển sang bước 5 (bước cuối chờ KH xác nhận)
        return 5;
      case 'COMPLETED':
        // Đã hoàn tất cả 5 bước
        return 6;
      default:
        return 1;
    }
  }

  String _formatCurrency(num amount) {
    final formatter = NumberFormat('#,###', 'vi_VN');
    return '${formatter.format(amount)}đ';
  }

  String _formatPriceRange(num minAmount, num maxAmount) {
    if (minAmount == maxAmount) {
      return _formatCurrency(minAmount);
    }
    return '${_formatCurrency(minAmount)} - ${_formatCurrency(maxAmount)}';
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OrderTrackingCubit, OrderTrackingState>(
      listener: (context, state) {
        if (state is OrderTrackingLoaded) {
          if (state.order.status.toUpperCase() == 'COMPLETED' &&
              !_reviewStatusChecked &&
              !_isCheckingReview) {
            unawaited(_checkReviewStatus(state.order.id));
          }
          if (state.actionError != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.actionError!),
                backgroundColor: AppColors.error,
              ),
            );
          } else if (state.isConfirmSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'customer.activity.tracking.confirm_success'.tr(),
                ),
                backgroundColor: Colors.green,
              ),
            );
          }
        }
      },
      builder: (context, state) {
        final isPendingAcceptance =
            state is OrderTrackingLoaded &&
            state.order.status.toUpperCase() == 'PENDING_ACCEPTANCE';

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.surface,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              'customer.activity.tracking.title'.tr(),
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          bottomNavigationBar: isPendingAcceptance
              ? SafeArea(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      border: Border(top: BorderSide(color: AppColors.border)),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: state.isConfirming
                            ? null
                            : () => context
                                  .read<OrderTrackingCubit>()
                                  .confirmCompletion(widget.orderId),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: state.isConfirming
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                'customer.activity.tracking.confirm_completion'
                                    .tr(),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),
                  ),
                )
              : null,
          body: _buildBody(context, state),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, OrderTrackingState state) {
    if (state is OrderTrackingLoading || state is OrderTrackingInitial) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (state is OrderTrackingError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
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
                    .read<OrderTrackingCubit>()
                    .fetchOrderDetail(widget.orderId),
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

    if (state is OrderTrackingLoaded) {
      final order = state.order;
      final quote = order.matchedQuote;
      final tech = quote?.technician;
      final currentStep = _getCurrentStepIndex(order.status);

      return RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () =>
            context.read<OrderTrackingCubit>().fetchOrderDetail(widget.orderId),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Card Thông tin KTV
              if (tech != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundColor: AppColors.surfaceMuted,
                            backgroundImage:
                                (tech.avatarUrl != null &&
                                    tech.avatarUrl!.startsWith('http'))
                                ? NetworkImage(tech.avatarUrl!)
                                : null,
                            child:
                                (tech.avatarUrl == null ||
                                    !tech.avatarUrl!.startsWith('http'))
                                ? const Icon(
                                    Icons.person,
                                    color: AppColors.primary,
                                    size: 28,
                                  )
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tech.fullName,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.star_rounded,
                                      color: Color(0xFFF59E0B),
                                      size: 16,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      tech.averageRating.toStringAsFixed(1),
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const Text(
                                      '  •  ',
                                      style: TextStyle(
                                        color: AppColors.textHint,
                                        fontSize: 13,
                                      ),
                                    ),
                                    Flexible(
                                      child: Text(
                                        'customer.find_technician.completed_orders'
                                            .tr(
                                              args: [
                                                '${tech.completedOrderCount}',
                                              ],
                                            ),
                                        style: const TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (tech.experienceLevel != null &&
                                        tech.experienceLevel!.isNotEmpty) ...[
                                      const Text(
                                        '  •  ',
                                        style: TextStyle(
                                          color: AppColors.textHint,
                                          fontSize: 13,
                                        ),
                                      ),
                                      Flexible(
                                        child: Text(
                                          tech.experienceLabelKey.startsWith(
                                                'customer.',
                                              )
                                              ? tech.experienceLabelKey.tr()
                                              : tech.experienceLabelKey,
                                          style: const TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            final technicianName = tech.fullName.trim();
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ChatPage(
                                  orderId: order.id,
                                  orderCode: order.orderCode,
                                  contactName: technicianName.isEmpty
                                      ? 'customer.chat.technician'.tr()
                                      : technicianName,
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.surface,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 18,
                          ),
                          label: Text(
                            'customer.activity.tracking.message'.tr(),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 16),

              // 2. Bản đồ realtime kỹ thuật viên trên đường
              TrackingMapCard(
                order: order,
                tracking: state.tracking,
                connection: state.trackingConnection,
                error: state.trackingError,
              ),

              const SizedBox(height: 16),

              // 3. Card Tiến trình phục vụ (5 bước)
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
                      'customer.activity.tracking.service_progress'.tr(),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildStepItem(
                      stepNumber: 1,
                      currentStep: currentStep,
                      title: 'customer.activity.tracking.step_1_title'.tr(),
                      subtitle: 'customer.activity.tracking.step_1_sub'.tr(
                        args: [order.orderCode],
                      ),
                      isLast: false,
                    ),
                    _buildStepItem(
                      stepNumber: 2,
                      currentStep: currentStep,
                      title: 'customer.activity.tracking.step_2_title'.tr(),
                      subtitle: 'customer.activity.tracking.step_2_sub'.tr(
                        args: [order.address],
                      ),
                      isLast: false,
                    ),
                    _buildStepItem(
                      stepNumber: 3,
                      currentStep: currentStep,
                      title: 'customer.activity.tracking.step_3_title'.tr(),
                      subtitle: 'customer.activity.tracking.step_3_sub'.tr(),
                      isLast: false,
                    ),
                    _buildStepItem(
                      stepNumber: 4,
                      currentStep: currentStep,
                      title: 'customer.activity.tracking.step_4_title'.tr(),
                      subtitle: 'customer.activity.tracking.step_4_sub'.tr(),
                      isLast: false,
                    ),
                    _buildStepItem(
                      stepNumber: 5,
                      currentStep: currentStep,
                      title: 'customer.activity.tracking.step_5_title'.tr(),
                      subtitle: 'customer.activity.tracking.step_5_sub'.tr(),
                      isLast: true,
                    ),
                    if (const {
                      'PENDING_ACCEPTANCE',
                      'COMPLETED',
                    }.contains(order.status.toUpperCase())) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    RepairReportPage(orderId: order.id),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(Icons.fact_check_outlined, size: 18),
                          label: Text(
                            'customer.activity.repair_report.view_result'.tr(),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ],
                    if (order.status.toUpperCase() == 'COMPLETED') ...[
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CreateComplaintPage(
                                  orderId: order.id,
                                  orderCode: order.orderCode,
                                ),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.error,
                            side: const BorderSide(color: AppColors.error),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(
                            Icons.report_problem_outlined,
                            size: 19,
                          ),
                          label: Text(
                            'customer.complaint.create_title'.tr(),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: _isCheckingReview
                              ? null
                              : () => _openReview(
                                  orderId: order.id,
                                  technicianName: tech?.fullName ?? '',
                                  technicianAvatarUrl: tech?.avatarUrl,
                                ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.surface,
                            disabledBackgroundColor: AppColors.primaryLight,
                            disabledForegroundColor: AppColors.surface,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: _isCheckingReview
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.surface,
                                  ),
                                )
                              : Icon(
                                  _hasReviewed
                                      ? Icons.rate_review_outlined
                                      : Icons.star_outline_rounded,
                                  size: 19,
                                ),
                          label: Text(
                            _isCheckingReview
                                ? 'customer.activity.review.checking_review'
                                      .tr()
                                : _hasReviewed
                                ? 'customer.activity.review.view_submitted_review'
                                      .tr()
                                : _reviewStatusFailed
                                ? 'customer.activity.review.open_review'.tr()
                                : 'customer.activity.review.write_review'.tr(),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // 4. Card Thiết bị & Chi tiết giá
              GestureDetector(
                onTap: quote != null
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => QuoteDetailPage(
                              order: order,
                              quoteId: quote.quoteId,
                            ),
                          ),
                        );
                      }
                    : null,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceMuted,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight.withValues(
                                  alpha: 0.15,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.home_repair_service_outlined,
                                color: AppColors.primary,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    order.deviceTypeName ??
                                        order.categoryName ??
                                        '',
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${'customer.activity.tracking.symptom_prefix'.tr()} : ${order.issueDescription}',
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                  if (order.issueMedia.isNotEmpty) ...[
                                    const SizedBox(height: 10),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: order.issueMedia
                                          .where(
                                            (media) => media.fileUrl.isNotEmpty,
                                          )
                                          .map(
                                            (media) => InkWell(
                                              onTap:
                                                  _isVideo(
                                                    media.mediaType,
                                                    media.fileUrl,
                                                  )
                                                  ? () => _openIssueVideo(
                                                      media.fileUrl,
                                                    )
                                                  : null,
                                              child: Container(
                                                width: 72,
                                                height: 72,
                                                decoration: BoxDecoration(
                                                  color: AppColors.surfaceMuted,
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  border: Border.all(
                                                    color: AppColors.border,
                                                  ),
                                                ),
                                                child:
                                                    _isVideo(
                                                      media.mediaType,
                                                      media.fileUrl,
                                                    )
                                                    ? const Icon(
                                                        Icons
                                                            .play_circle_fill_rounded,
                                                        color:
                                                            AppColors.primary,
                                                        size: 34,
                                                      )
                                                    : ClipRRect(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              9,
                                                            ),
                                                        child: Image.network(
                                                          media.fileUrl,
                                                          fit: BoxFit.cover,
                                                        ),
                                                      ),
                                              ),
                                            ),
                                          )
                                          .toList(),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (quote != null) ...[
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'customer.activity.tracking.estimated_price_detail'
                                  .tr(),
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.textSecondary,
                              size: 20,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'customer.activity.tracking.total_cost'.tr(),
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              _formatPriceRange(
                                quote.estimatedMinAmount,
                                quote.estimatedMaxAmount,
                              ),
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        if (quote.discountAmount > 0) ...[
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'customer.activity.tracking.customer_discount'
                                    .tr(),
                                style: const TextStyle(
                                  color: Color(0xFFD97706),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                '-${_formatCurrency(quote.discountAmount)}',
                                style: const TextStyle(
                                  color: Color(0xFFD97706),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ],
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Divider(color: AppColors.border, height: 1),
                        ),
                        Text(
                          'customer.activity.tracking.total_quote'.tr(),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatPriceRange(
                            quote.payableMinAmount,
                            quote.payableMaxAmount,
                          ),
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 22,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildStepItem({
    required int stepNumber,
    required int currentStep,
    required String title,
    required String subtitle,
    required bool isLast,
  }) {
    final isCompleted = stepNumber < currentStep;
    final isActive = stepNumber == currentStep;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: (isCompleted || isActive)
                      ? AppColors.primary
                      : AppColors.surfaceMuted,
                  shape: BoxShape.circle,
                  border: isActive
                      ? Border.all(color: const Color(0xFFFDBA74), width: 2.5)
                      : null,
                ),
                alignment: Alignment.center,
                child: isCompleted
                    ? const Icon(Icons.check, color: Colors.white, size: 14)
                    : Text(
                        '$stepNumber',
                        style: TextStyle(
                          color: isActive
                              ? Colors.white
                              : AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: isCompleted ? AppColors.primary : AppColors.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
              child: Container(
                padding: isActive ? const EdgeInsets.all(12) : EdgeInsets.zero,
                decoration: isActive
                    ? BoxDecoration(
                        color: AppColors.primaryLight.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                      )
                    : null,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: isActive
                            ? AppColors.primary
                            : (isCompleted
                                  ? AppColors.textPrimary
                                  : AppColors.textSecondary),
                        fontWeight: (isActive || isCompleted)
                            ? FontWeight.w700
                            : FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
