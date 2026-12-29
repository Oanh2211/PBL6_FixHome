import 'package:easy_localization/easy_localization.dart';
import 'package:fixhome/common/constants/app_color.dart';
import 'package:fixhome/features/customer/activity/api/activity_api_service.dart';
import 'package:fixhome/features/customer/activity/model/repair_order_model.dart';
import 'package:fixhome/features/customer/activity/page/order_tracking_page.dart';
import 'package:fixhome/features/customer/activity/warranty/model/warranty_request_model.dart';
import 'package:fixhome/features/customer/activity/warranty/page/create_warranty_page.dart';
import 'package:fixhome/features/customer/activity/warranty/page/order_warranty_list_sheet.dart';
import 'package:fixhome/features/customer/activity/warranty/page/warranty_tracking_page.dart';
import 'package:fixhome/features/customer/home/booking_newdevice/model/new_device_request_model.dart';
import 'package:fixhome/features/customer/home/booking_newdevice/page/new_device_request_detail_page.dart';
import 'package:fixhome/features/customer/chat/page/chat_page.dart';
import 'package:fixhome/features/customer/home/find_technician/page/view_quote_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/activity_cubit.dart';
import '../cubit/activity_state.dart';

class CustomerActivityPage extends StatelessWidget {
  const CustomerActivityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ActivityCubit(ActivityApiService())..loadOrders(),
      child: const _CustomerActivityView(),
    );
  }
}

class _CustomerActivityView extends StatelessWidget {
  const _CustomerActivityView();

  String _getStatusLabel(String status) {
    final normalized = status.trim().toLowerCase();
    final key = 'customer.activity.status.$normalized';
    final translated = key.tr();
    return translated == key ? status : translated;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ActivityCubit, ActivityState>(
      builder: (context, state) {
        if (state is ActivityLoading || state is ActivityInitial) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        if (state is ActivityError) {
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
                    onPressed: () => context.read<ActivityCubit>().loadOrders(),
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

        if (state is ActivityLoaded) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Segmented Tab Bar (3 tabs: Đang tiến hành, Lịch sử đã xong, Bảo hành)
              Container(
                color: AppColors.surface,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _TabButton(
                          title: 'customer.activity.in_progress_tab'.tr(),
                          count:
                              state.activeOrders.length +
                              state.newDeviceRequests.length,
                          isSelected: state.selectedTabIndex == 0,
                          onTap: () =>
                              context.read<ActivityCubit>().switchTab(0),
                        ),
                      ),
                      Expanded(
                        child: _TabButton(
                          title: 'customer.activity.completed_history_tab'.tr(),
                          count: state.completedOrders.length,
                          isSelected: state.selectedTabIndex == 1,
                          onTap: () =>
                              context.read<ActivityCubit>().switchTab(1),
                        ),
                      ),
                      Expanded(
                        child: _TabButton(
                          title: 'customer.activity.warranty_tab'.tr(),
                          count: state.warrantyRequests.length,
                          isSelected: state.selectedTabIndex == 2,
                          onTap: () =>
                              context.read<ActivityCubit>().switchTab(2),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (state.selectedTabIndex == 0)
                Expanded(child: _buildActiveOrdersTab(context, state))
              else if (state.selectedTabIndex == 1)
                Expanded(child: _buildCompletedHistoryTab(context, state))
              else
                Expanded(child: _buildWarrantyTab(context, state)),
            ],
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  bool _isOrderUnderWarranty(RepairOrderModel order) {
    final days = order.matchedQuote?.warrantyDurationDays ?? 0;
    if (days <= 0) return false;
    final completedAt = order.completedAt ?? order.updatedAt ?? order.createdAt;
    if (completedAt == null) return true;
    final end = completedAt.add(Duration(days: days));
    return end.isAfter(DateTime.now());
  }

  Widget _buildActiveOrdersTab(BuildContext context, ActivityLoaded state) {
    final orders = state.activeRequestFilter == 1
        ? const <RepairOrderModel>[]
        : state.activeOrders;
    final requests = state.newDeviceRequests;
    final hasContent = orders.isNotEmpty || requests.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Wrap(
            spacing: 8,
            children: [
              _ActiveRequestFilterChip(
                title: 'customer.activity.filter_all'.tr(),
                count:
                    state.activeOrders.length + state.newDeviceRequests.length,
                selected: state.activeRequestFilter == 0,
                onTap: () =>
                    context.read<ActivityCubit>().switchActiveRequestFilter(0),
              ),
              _ActiveRequestFilterChip(
                title: 'customer.activity.filter_new_device'.tr(),
                count: state.newDeviceRequests.length,
                selected: state.activeRequestFilter == 1,
                onTap: () =>
                    context.read<ActivityCubit>().switchActiveRequestFilter(1),
              ),
            ],
          ),
        ),
        if (orders.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF97316),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'customer.activity.current_repair_order'.tr(),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () => context.read<ActivityCubit>().loadOrders(),
            child: !hasContent
                ? ListView(
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.45,
                        child: Center(
                          child: Text(
                            state.activeRequestFilter == 1
                                ? 'customer.activity.no_new_device_requests'
                                      .tr()
                                : 'customer.activity.no_orders_found'.tr(),
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: orders.length + requests.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      if (index < orders.length) {
                        final order = orders[index];
                        return _OrderActivityCard(
                          order: order,
                          statusLabel: _getStatusLabel(order.status),
                        );
                      }
                      return _NewDeviceRequestCard(
                        request: requests[index - orders.length],
                        statusLabel: _getNewDeviceStatusLabel(
                          requests[index - orders.length].status,
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }

  String _getNewDeviceStatusLabel(String status) {
    final normalized = status.toUpperCase();
    final key = switch (normalized) {
      'APPROVED' => 'customer.new_device.status_approved',
      'REJECTED' => 'customer.new_device.status_rejected',
      _ => 'customer.new_device.status_pending',
    };
    return key.tr();
  }

  Widget _buildCompletedHistoryTab(BuildContext context, ActivityLoaded state) {
    final filteredOrders = state.completedOrders.where((order) {
      if (state.historyWarrantyFilter == 1) {
        return _isOrderUnderWarranty(order);
      }
      if (state.historyWarrantyFilter == 2) {
        return !_isOrderUnderWarranty(order);
      }
      return true;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _WarrantyFilterChips(
          selectedFilter: state.historyWarrantyFilter,
          onSelect: (filter) =>
              context.read<ActivityCubit>().switchHistoryFilter(filter),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
          child: Row(
            children: [
              const Icon(
                Icons.history_rounded,
                size: 18,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'customer.activity.recent_history_title'.tr(),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                'customer.activity.completed_orders_count'.tr(
                  args: ['${filteredOrders.length}'],
                ),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () => context.read<ActivityCubit>().loadOrders(),
            child: filteredOrders.isEmpty
                ? ListView(
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.4,
                        child: Center(
                          child: Text(
                            'customer.activity.no_orders_found'.tr(),
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: filteredOrders.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final order = filteredOrders[index];
                      final orderWarranties = state.warrantiesForOrder(
                        order.id,
                      );
                      return _CompletedOrderCard(
                        order: order,
                        orderWarranties: orderWarranties,
                        onWarrantyCreated: (created) => context
                            .read<ActivityCubit>()
                            .addCreatedWarranty(created),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildWarrantyTab(BuildContext context, ActivityLoaded state) {
    final filteredWarranties = state.warrantyRequests.where((item) {
      if (state.warrantyTabFilter == 1) {
        return item.isStillUnderWarranty;
      }
      if (state.warrantyTabFilter == 2) {
        return !item.isStillUnderWarranty;
      }
      return true;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _WarrantyFilterChips(
          selectedFilter: state.warrantyTabFilter,
          onSelect: (filter) =>
              context.read<ActivityCubit>().switchWarrantyTabFilter(filter),
        ),
        Expanded(
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () => context.read<ActivityCubit>().loadOrders(),
            child: filteredWarranties.isEmpty
                ? ListView(
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.45,
                        child: Center(
                          child: Text(
                            'customer.activity.warranty.empty_warranties'.tr(),
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: filteredWarranties.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final warranty = filteredWarranties[index];
                      final matchingOrder = state.completedOrders
                          .cast<RepairOrderModel?>()
                          .firstWhere(
                            (o) => o?.id == warranty.orderId,
                            orElse: () => null,
                          );
                      return _WarrantyRequestCard(
                        warranty: warranty,
                        matchingOrder: matchingOrder,
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}

class _ActiveRequestFilterChip extends StatelessWidget {
  final String title;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _ActiveRequestFilterChip({
    required this.title,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text('$title ($count)'),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.primary.withValues(alpha: 0.12),
      backgroundColor: AppColors.surface,
      side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
      labelStyle: TextStyle(
        color: selected ? AppColors.primary : AppColors.textSecondary,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}

class _NewDeviceRequestCard extends StatelessWidget {
  final NewDeviceRequestModel request;
  final String statusLabel;

  const _NewDeviceRequestCard({
    required this.request,
    required this.statusLabel,
  });

  @override
  Widget build(BuildContext context) {
    final normalizedStatus = request.status.toUpperCase();
    final isApproved = normalizedStatus == 'APPROVED';
    final isRejected = normalizedStatus == 'REJECTED';
    final statusColor = isApproved
        ? AppColors.success
        : isRejected
        ? AppColors.error
        : AppColors.primary;

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => NewDeviceRequestDetailPage(requestId: request.id),
            ),
          );
          if (context.mounted) {
            await context.read<ActivityCubit>().loadOrders();
          }
        },
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.devices_other_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request.deviceName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'customer.new_device.request_number'.tr(
                            args: ['${request.id}'],
                          ),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                request.issueDescription,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (isRejected &&
                  (request.rejectionReason?.trim().isNotEmpty ?? false)) ...[
                const SizedBox(height: 10),
                Text(
                  '${'customer.new_device.rejection_reason'.tr()}: '
                  '${request.rejectionReason}',
                  style: const TextStyle(color: AppColors.error, fontSize: 12),
                ),
              ],
              if (request.orderId != null) ...[
                const SizedBox(height: 10),
                Text(
                  'customer.new_device.approved_order'.tr(
                    args: ['${request.orderId}'],
                  ),
                  style: const TextStyle(
                    color: AppColors.success,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String title;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabButton({
    required this.title,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.textPrimary.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.textSecondary,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.divider,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderActivityCard extends StatelessWidget {
  final RepairOrderModel order;
  final String statusLabel;

  const _OrderActivityCard({required this.order, required this.statusLabel});

  @override
  Widget build(BuildContext context) {
    final tech = order.matchedQuote?.technician;
    final canChatWithTechnician = !const {
      'PENDING',
      'QUOTING',
      'WAITING_QUOTES',
      'NO_TECHNICIAN_FOUND',
    }.contains(order.status.toUpperCase());

    final formattedTime = order.scheduledAt != null
        ? DateFormat('HH:mm dd/MM/yyyy').format(order.scheduledAt!.toLocal())
        : (order.createdAt != null
              ? DateFormat(
                  'HH:mm dd/MM/yyyy',
                ).format(order.createdAt!.toLocal())
              : '');

    final deviceAndIssueTitle = [
      if (order.deviceTypeName != null && order.deviceTypeName!.isNotEmpty)
        order.deviceTypeName!,
      if (order.issueDescription.isNotEmpty) order.issueDescription,
    ].join(' - ');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Icon + Tên dịch vụ (Category) + Badge trạng thái + Tên thiết bị & Mô tả
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          flex: 2,
                          child: Text(
                            (order.categoryName ??
                                    'customer.activity.default_category'.tr())
                                .toUpperCase(),
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.4,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          flex: 3,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight.withValues(
                                alpha: 0.12,
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              statusLabel,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      deviceAndIssueTitle,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Box thông tin kỹ thuật viên (khi technician_id != null và map từ Quote API)
          if (order.technicianId != null && tech != null)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.primaryLight.withValues(
                      alpha: 0.2,
                    ),
                    backgroundImage:
                        (tech.avatarUrl != null &&
                            tech.avatarUrl!.startsWith('http'))
                        ? NetworkImage(tech.avatarUrl!)
                        : null,
                    child:
                        (tech.avatarUrl == null ||
                            !tech.avatarUrl!.startsWith('http'))
                        ? const Icon(Icons.person, color: AppColors.primary)
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                tech.fullName,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.verified,
                              color: AppColors.primary,
                              size: 15,
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 2,
                          runSpacing: 2,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: Color(0xFFF59E0B),
                              size: 15,
                            ),
                            Text(
                              tech.averageRating.toStringAsFixed(1),
                              style: const TextStyle(
                                color: Color(0xFFD97706),
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                            const Text(
                              '  •  ',
                              style: TextStyle(
                                color: AppColors.textHint,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              'customer.find_technician.completed_orders'.tr(
                                args: ['${tech.completedOrderCount}'],
                              ),
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                            if (tech.experienceLevel != null &&
                                tech.experienceLevel!.isNotEmpty) ...[
                              const Text(
                                '  •  ',
                                style: TextStyle(color: AppColors.textHint),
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
                                    fontSize: 12,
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
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'customer.activity.finding_technician'.tr(),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ),

          const SizedBox(height: 12),

          // Thời gian & Địa chỉ
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 15,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                formattedTime,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 16,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  order.address,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // 2 Nút hành động: Nhắn tin KTV & Theo dõi đơn
          Row(
            children: [
              if (canChatWithTechnician) ...[
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      final technicianName = order
                          .matchedQuote
                          ?.technician
                          ?.fullName
                          .trim();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatPage(
                            orderId: order.id,
                            orderCode: order.orderCode,
                            contactName:
                                technicianName == null || technicianName.isEmpty
                                ? 'customer.chat.technician'.tr()
                                : technicianName,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryLight.withValues(
                        alpha: 0.12,
                      ),
                      foregroundColor: AppColors.primary,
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
                      'customer.activity.chat_technician'.tr(),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Đơn đang chờ báo giá: mở trang tìm thợ
                    if (order.status.toUpperCase() == 'WAITING_QUOTES') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ViewQuotePage(orderId: order.id),
                        ),
                      );
                    } else {
                      // Các trạng thái khác: mở trang theo dõi đơn
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => OrderTrackingPage(orderId: order.id),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.map_outlined, size: 18),
                  label: Text(
                    'customer.activity.track_order'.tr(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WarrantyFilterChips extends StatelessWidget {
  final int selectedFilter;
  final ValueChanged<int> onSelect;

  const _WarrantyFilterChips({
    required this.selectedFilter,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final labels = [
      'customer.activity.filter_all'.tr(),
      'customer.activity.filter_under_warranty'.tr(),
      'customer.activity.filter_expired_warranty'.tr(),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Row(
        children: List.generate(labels.length, (index) {
          final isSelected = selectedFilter == index;
          return Padding(
            padding: EdgeInsets.only(right: index < labels.length - 1 ? 8 : 0),
            child: InkWell(
              onTap: () => onSelect(index),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primaryDark
                      : AppColors.primaryLight.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  labels[index],
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.primaryDark,
                    fontSize: 12.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _CompletedOrderCard extends StatelessWidget {
  final RepairOrderModel order;
  final List<WarrantyRequestModel> orderWarranties;
  final ValueChanged<WarrantyRequestModel> onWarrantyCreated;

  const _CompletedOrderCard({
    required this.order,
    required this.orderWarranties,
    required this.onWarrantyCreated,
  });

  String _formatCurrency(num amount) {
    final formatter = NumberFormat('#,###', 'vi_VN');
    return '${formatter.format(amount).replaceAll(',', '.')}đ';
  }

  void _openCreateWarranty(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            CreateWarrantyPage(order: order, onCreated: onWarrantyCreated),
      ),
    );
  }

  void _openWarrantyTracking(
    BuildContext context,
    WarrantyRequestModel warranty,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            WarrantyTrackingPage(warrantyId: warranty.id, order: order),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final warrantyDays = order.matchedQuote?.warrantyDurationDays ?? 0;
    final completedAt = order.completedAt ?? order.updatedAt ?? order.createdAt;
    final completedDateStr = completedAt != null
        ? DateFormat('dd/MM/yyyy').format(completedAt.toLocal())
        : '';

    bool isUnderWarranty = false;
    int remainingDays = 0;
    int expiredDays = 0;

    if (warrantyDays > 0 && completedAt != null) {
      final end = completedAt.add(Duration(days: warrantyDays));
      final now = DateTime.now();
      if (end.isAfter(now)) {
        isUnderWarranty = true;
        remainingDays = end.difference(now).inDays;
        if (remainingDays < 1) remainingDays = 1;
      } else {
        expiredDays = now.difference(end).inDays;
      }
    }

    final titleText = [
      if (order.deviceTypeName != null && order.deviceTypeName!.isNotEmpty)
        order.deviceTypeName!,
      if (order.issueDescription.isNotEmpty) order.issueDescription,
    ].join(' - ');

    final amount = order.finalAmount ?? order.matchedQuote?.payableMaxAmount;
    final subtitleText = (completedDateStr.isNotEmpty && amount != null)
        ? 'customer.activity.warranty.completed_and_paid'.tr(
            args: [completedDateStr, _formatCurrency(amount)],
          )
        : (completedDateStr.isNotEmpty
              ? 'customer.activity.warranty.completed_date'.tr(
                  args: [completedDateStr],
                )
              : order.orderCode);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (warrantyDays > 0) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isUnderWarranty
                    ? AppColors.success.withValues(alpha: 0.12)
                    : AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isUnderWarranty
                        ? Icons.verified_rounded
                        : Icons.access_time_rounded,
                    size: 14,
                    color: isUnderWarranty
                        ? AppColors.success
                        : AppColors.textSecondary,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    isUnderWarranty
                        ? 'customer.activity.warranty.days_remaining'.tr(
                            args: ['$remainingDays'],
                          )
                        : 'customer.activity.warranty.expired_days'.tr(
                            args: [
                              '${expiredDays > 0 ? expiredDays : warrantyDays}',
                            ],
                          ),
                    style: TextStyle(
                      color: isUnderWarranty
                          ? const Color(0xFF15803D)
                          : AppColors.textSecondary,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.ac_unit_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titleText.isNotEmpty ? titleText : order.orderCode,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitleText,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Nút bảo hành theo số lượng yêu cầu bảo hành của đơn
          if (orderWarranties.length >= 2) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => OrderWarrantyListSheet(
                      order: order,
                      warranties: orderWarranties,
                      onSelectWarranty: (w) =>
                          _openWarrantyTracking(context, w),
                      onCreateNew: isUnderWarranty
                          ? () => _openCreateWarranty(context)
                          : null,
                    ),
                  );
                },
                icon: const Icon(Icons.list_alt_rounded, size: 18),
                label: Text(
                  'customer.activity.warranty.view_requests_btn'.tr(
                    args: ['${orderWarranties.length}'],
                  ),
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ] else if (orderWarranties.length == 1) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () =>
                    _openWarrantyTracking(context, orderWarranties.first),
                icon: const Icon(Icons.verified_user_outlined, size: 18),
                label: Text(
                  'customer.activity.warranty.track_order_btn'.tr(),
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ] else if (isUnderWarranty || warrantyDays == 0) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _openCreateWarranty(context),
                icon: const Icon(Icons.verified_user_outlined, size: 18),
                label: Text(
                  'customer.activity.warranty.request_free_btn'.tr(),
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB45309),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],

          // Theo dõi đơn để xem nghiệm thu, đánh giá và gửi khiếu nại
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OrderTrackingPage(orderId: order.id),
                  ),
                );
              },
              icon: const Icon(
                Icons.track_changes_rounded,
                size: 18,
                color: AppColors.primary,
              ),
              label: Text(
                'customer.activity.track_order'.tr(),
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryLight.withValues(alpha: 0.1),
                foregroundColor: AppColors.textPrimary,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 11),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WarrantyRequestCard extends StatelessWidget {
  final WarrantyRequestModel warranty;
  final RepairOrderModel? matchingOrder;

  const _WarrantyRequestCard({required this.warranty, this.matchingOrder});

  @override
  Widget build(BuildContext context) {
    final isUnderWarranty = warranty.isStillUnderWarranty;
    final remainingDays = warranty.remainingWarrantyDays;
    final deviceTitle = warranty.device?.deviceTypeName.isNotEmpty == true
        ? warranty.device!.deviceTypeName
        : (matchingOrder?.deviceTypeName ??
              matchingOrder?.categoryName ??
              'customer.activity.default_category'.tr());

    final completedDate =
        warranty.orderSnapshot?.completedAt ??
        matchingOrder?.completedAt ??
        warranty.createdAt;
    final dateStr = completedDate != null
        ? DateFormat('dd/MM/yyyy').format(completedDate.toLocal())
        : '';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isUnderWarranty
                  ? AppColors.success.withValues(alpha: 0.12)
                  : AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isUnderWarranty
                      ? Icons.verified_rounded
                      : Icons.access_time_rounded,
                  size: 14,
                  color: isUnderWarranty
                      ? AppColors.success
                      : AppColors.textSecondary,
                ),
                const SizedBox(width: 5),
                Text(
                  isUnderWarranty
                      ? (remainingDays > 0
                            ? 'customer.activity.warranty.days_remaining'.tr(
                                args: ['$remainingDays'],
                              )
                            : 'customer.activity.warranty.under_warranty'.tr())
                      : 'customer.activity.warranty.expired'.tr(),
                  style: TextStyle(
                    color: isUnderWarranty
                        ? const Color(0xFF15803D)
                        : AppColors.textSecondary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.ac_unit_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      deviceTitle,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                    if (dateStr.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'customer.activity.warranty.completed_date'.tr(
                          args: [dateStr],
                        ),
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    if (warranty.issueDescription.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        warranty.issueDescription,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => WarrantyTrackingPage(
                      warrantyId: warranty.id,
                      order: matchingOrder,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.verified_user_outlined, size: 18),
              label: Text(
                'customer.activity.warranty.track_request_btn'.tr(),
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
