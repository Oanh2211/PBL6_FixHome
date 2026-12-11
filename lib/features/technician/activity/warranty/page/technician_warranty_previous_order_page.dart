import 'package:easy_localization/easy_localization.dart';
import 'package:fixhome/common/constants/app_color.dart';
import 'package:fixhome/features/technician/activity/warranty/api/technician_warranty_api.dart';
import 'package:fixhome/features/technician/activity/warranty/model/warranty_request_model.dart';
import 'package:flutter/material.dart';

class TechnicianWarrantyPreviousOrderPage extends StatefulWidget {
  final int warrantyRequestId;

  const TechnicianWarrantyPreviousOrderPage({
    super.key,
    required this.warrantyRequestId,
  });

  @override
  State<TechnicianWarrantyPreviousOrderPage> createState() =>
      _TechnicianWarrantyPreviousOrderPageState();
}

class _TechnicianWarrantyPreviousOrderPageState
    extends State<TechnicianWarrantyPreviousOrderPage> {
  final TechnicianWarrantyApi _api = TechnicianWarrantyApi();
  late Future<TechnicianWarrantyRequestModel> _requestFuture;

  @override
  void initState() {
    super.initState();
    _requestFuture = _api.getRequest(widget.warrantyRequestId);
  }

  void _retry() {
    setState(() {
      _requestFuture = _api.getRequest(widget.warrantyRequestId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text('technician.activity.warranty.previous_repair_title'.tr()),
      ),
      body: FutureBuilder<TechnicianWarrantyRequestModel>(
        future: _requestFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }
          if (snapshot.hasError || snapshot.data == null) {
            return _LoadError(onRetry: _retry);
          }
          return _PreviousOrderContent(request: snapshot.data!);
        },
      ),
    );
  }
}

class _PreviousOrderContent extends StatelessWidget {
  final TechnicianWarrantyRequestModel request;

  const _PreviousOrderContent({required this.request});

  @override
  Widget build(BuildContext context) {
    final order = request.orderSnapshot;
    final orderCode = order.orderCode.isEmpty ? request.orderCode : order.orderCode;
    final issueDescription = order.issueDescription.isEmpty
        ? request.issueDescription
        : order.issueDescription;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        _OrderCard(
          title: request.device.deviceTypeName.isEmpty
              ? 'technician.activity.warranty.device_fallback'.tr()
              : request.device.deviceTypeName,
          subtitle: [
            if (request.device.categoryName.isNotEmpty)
              request.device.categoryName,
            if (orderCode.isNotEmpty) '#$orderCode',
          ].join(' • '),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (order.status.isNotEmpty)
                _InfoLine(
                  icon: Icons.check_circle_outline,
                  text: 'technician.activity.status.${order.status}'.tr(),
                ),
              if (order.completedAt != null) ...[
                const SizedBox(height: 10),
                _InfoLine(
                  icon: Icons.event_available_outlined,
                  text: DateFormat(
                    'dd/MM/yyyy HH:mm',
                    context.locale.languageCode,
                  ).format(order.completedAt!),
                ),
              ],
              if (order.finalAmount != null) ...[
                const SizedBox(height: 10),
                _InfoLine(
                  icon: Icons.payments_outlined,
                  text:
                      '${NumberFormat.decimalPattern(context.locale.toString()).format(order.finalAmount)} ${context.locale.languageCode == 'vi' ? 'đ' : 'VND'}',
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        _OrderCard(
          title: 'technician.activity.warranty.issue_title'.tr(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _InfoLine(
                icon: Icons.location_on_outlined,
                text: request.serviceAddress.address,
              ),
              if (order.scheduledAt != null) ...[
                const SizedBox(height: 10),
                _InfoLine(
                  icon: Icons.calendar_month_outlined,
                  text: DateFormat(
                    'HH:mm - dd/MM/yyyy',
                    context.locale.languageCode,
                  ).format(order.scheduledAt!),
                ),
              ],
              const SizedBox(height: 12),
              Text(
                issueDescription.isEmpty
                    ? 'technician.activity.warranty.not_available'.tr()
                    : issueDescription,
                style: const TextStyle(
                  height: 1.45,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        if (order.customerNote.isNotEmpty) ...[
          const SizedBox(height: 12),
          _OrderCard(
            title: 'technician.activity.warranty.customer_note'.tr(),
            child: Text(
              order.customerNote,
              style: const TextStyle(
                height: 1.45,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
        if (order.diagnosis.isNotEmpty) ...[
          const SizedBox(height: 12),
          _OrderCard(
            title: 'technician.activity.warranty.diagnosis'.tr(),
            child: Text(
              order.diagnosis,
              style: const TextStyle(
                height: 1.45,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
        if (order.workPerformed.isNotEmpty) ...[
          const SizedBox(height: 12),
          _OrderCard(
            title: 'technician.activity.warranty.work_performed'.tr(),
            child: Text(
              order.workPerformed,
              style: const TextStyle(
                height: 1.45,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
        if (order.completionNote.isNotEmpty) ...[
          const SizedBox(height: 12),
          _OrderCard(
            title: 'technician.activity.warranty.completion_note'.tr(),
            child: Text(
              order.completionNote,
              style: const TextStyle(
                height: 1.45,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
        if (request.issueMedia.isNotEmpty) ...[
          const SizedBox(height: 12),
          _MediaCard(
            title: 'technician.activity.warranty.media_title'.tr(),
            media: request.issueMedia,
          ),
        ],
        if (request.acceptanceMedia.isNotEmpty) ...[
          const SizedBox(height: 12),
          _MediaCard(
            title: 'technician.activity.warranty.acceptance_media_title'.tr(),
            media: request.acceptanceMedia,
          ),
        ],
        if (order.warrantyStartAt != null || order.warrantyEndAt != null) ...[
          const SizedBox(height: 12),
          _OrderCard(
            title: 'technician.activity.warranty.warranty_period'.tr(),
            child: _InfoLine(
              icon: Icons.verified_user_outlined,
              text: [
                if (order.warrantyStartAt != null)
                  DateFormat(
                    'dd/MM/yyyy',
                    context.locale.languageCode,
                  ).format(order.warrantyStartAt!),
                if (order.warrantyEndAt != null)
                  DateFormat(
                    'dd/MM/yyyy',
                    context.locale.languageCode,
                  ).format(order.warrantyEndAt!),
              ].join(' - '),
            ),
          ),
        ],
      ],
    );
  }
}

class _MediaCard extends StatelessWidget {
  final String title;
  final List<TechnicianWarrantyIssueMediaModel> media;

  const _MediaCard({required this.title, required this.media});

  @override
  Widget build(BuildContext context) {
    return _OrderCard(
      title: title,
      child: SizedBox(
        height: 112,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: media.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final item = media[index];
            final isVideo = item.mediaType.toUpperCase() == 'VIDEO';
            return ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 132,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (!isVideo && item.fileUrl.isNotEmpty)
                      Image.network(
                        item.fileUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _mediaPlaceholder(),
                      )
                    else
                      _mediaPlaceholder(),
                    if (isVideo)
                      const Center(
                        child: Icon(
                          Icons.play_circle_fill,
                          size: 34,
                          color: Colors.white,
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _mediaPlaceholder() => Container(
    color: AppColors.surfaceMuted,
    child: const Center(
      child: Icon(
        Icons.image_not_supported_outlined,
        color: AppColors.textHint,
      ),
    ),
  );
}

class _OrderCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _OrderCard({
    required this.title,
    this.subtitle = '',
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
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
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoLine({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}

class _LoadError extends StatelessWidget {
  final VoidCallback onRetry;

  const _LoadError({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'technician.activity.warranty.action_error'.tr(),
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.error),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text('common.retry'.tr()),
            ),
          ],
        ),
      ),
    );
  }
}
