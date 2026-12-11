import 'package:easy_localization/easy_localization.dart';
import 'package:fixhome/common/constants/app_color.dart';
import 'package:fixhome/features/technician/activity/warranty/cubit/technician_warranty_cubit.dart';
import 'package:fixhome/features/technician/activity/warranty/model/warranty_request_model.dart';
import 'package:fixhome/features/technician/activity/warranty/page/technician_warranty_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TechnicianWarrantyPage extends StatelessWidget {
  const TechnicianWarrantyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TechnicianWarrantyCubit, TechnicianWarrantyState>(
      builder: (context, state) {
        if (state is TechnicianWarrantyLoading ||
            state is TechnicianWarrantyInitial) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }
        if (state is TechnicianWarrantyError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  state.message.startsWith('technician.')
                      ? state.message.tr()
                      : state.message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.error),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () =>
                      context.read<TechnicianWarrantyCubit>().load(),
                  child: Text('common.retry'.tr()),
                ),
              ],
            ),
          );
        }
        if (state is! TechnicianWarrantyLoaded) {
          return const SizedBox.shrink();
        }
        if (state.filteredRequests.isEmpty) {
          return Center(
            child: Text(
              'technician.activity.warranty.empty'.tr(),
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: () => context.read<TechnicianWarrantyCubit>().load(),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: state.filteredRequests.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              return _WarrantyCard(request: state.filteredRequests[index]);
            },
          ),
        );
      },
    );
  }
}

class _WarrantyCard extends StatelessWidget {
  final TechnicianWarrantyRequestModel request;

  const _WarrantyCard({required this.request});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<TechnicianWarrantyCubit>();
    final scheduled = request.scheduledAt;
    final isAcknowledged = !request.requiresAcknowledgement;
    final isTerminal = const {
      'COMPLETED',
      'DECLINED',
      'CANCELLED',
    }.contains(request.status);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.handyman_outlined,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.device.deviceTypeName.isEmpty
                          ? 'technician.activity.warranty.device_fallback'.tr()
                          : request.device.deviceTypeName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (request.device.categoryName.isNotEmpty)
                      Text(
                        request.device.categoryName,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    Text(
                      '#${request.orderCode}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              _StatusBadge(request: request),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            request.customer.displayName,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          if (request.serviceAddress.address.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: AppColors.error,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    request.serviceAddress.address,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (scheduled != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.calendar_month_outlined,
                  size: 16,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  DateFormat('HH:mm - dd/MM/yyyy').format(scheduled),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                await Navigator.push<void>(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        TechnicianWarrantyDetailPage(request: request),
                  ),
                );
                if (context.mounted) await cubit.load();
              },
              icon: const Icon(Icons.visibility_outlined, size: 18),
              label: Text(
                (isAcknowledged
                        ? 'technician.activity.warranty.track_order'
                        : 'technician.activity.warranty.detail_title')
                    .tr(),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                minimumSize: const Size(0, 46),
              ),
            ),
          ),
          if (!isTerminal && request.requiresAcknowledgement) ...[
            const SizedBox(height: 12),
            if (request.isTransferred)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _showDeclineDialog(context, cubit),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error),
                        minimumSize: const Size(0, 48),
                      ),
                      child: Text('technician.activity.warranty.decline'.tr()),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _accept(context, cubit),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 48),
                      ),
                      child: Text('technician.activity.warranty.accept'.tr()),
                    ),
                  ),
                ],
              )
            else
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _accept(context, cubit),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 48),
                  ),
                  child: Text('technician.activity.warranty.acknowledge'.tr()),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Future<void> _accept(
    BuildContext context,
    TechnicianWarrantyCubit cubit,
  ) async {
    final updated = await cubit.accept(request);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          updated == null
              ? 'technician.activity.warranty.action_error'.tr()
              : 'technician.activity.warranty.accept_success'.tr(),
        ),
        backgroundColor: updated == null ? AppColors.error : AppColors.success,
      ),
    );
  }

  Future<void> _showDeclineDialog(
    BuildContext context,
    TechnicianWarrantyCubit cubit,
  ) async {
    final controller = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('technician.activity.warranty.decline_title'.tr()),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: 'technician.activity.warranty.reason'.tr(),
            alignLabelWithHint: true,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('common.cancel'.tr()),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: Text('technician.activity.warranty.decline'.tr()),
          ),
        ],
      ),
    );
    final reason = controller.text.trim();
    controller.dispose();
    if (!context.mounted || confirmed != true) return;
    if (reason.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('technician.activity.warranty.reason_required'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final ok = await cubit.decline(id: request.id, reason: reason);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'technician.activity.warranty.decline_success'.tr()
              : 'technician.activity.warranty.action_error'.tr(),
        ),
        backgroundColor: ok ? AppColors.success : AppColors.error,
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final TechnicianWarrantyRequestModel request;

  const _StatusBadge({required this.request});

  @override
  Widget build(BuildContext context) {
    final key =
        'technician.activity.warranty.status.${request.assignmentStatus.isNotEmpty ? request.assignmentStatus : request.status}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        key.tr(),
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
