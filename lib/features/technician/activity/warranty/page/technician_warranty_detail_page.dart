import 'package:easy_localization/easy_localization.dart';
import 'package:fixhome/common/constants/app_color.dart';
import 'package:fixhome/features/technician/activity/warranty/page/technician_warranty_previous_order_page.dart';
import 'package:fixhome/features/technician/activity/warranty/api/technician_warranty_api.dart';
import 'package:fixhome/features/technician/activity/warranty/model/warranty_request_model.dart';
import 'package:fixhome/features/technician/activity/warranty/page/technician_warranty_action_pages.dart';
import 'package:flutter/material.dart';

class TechnicianWarrantyDetailPage extends StatefulWidget {
  final TechnicianWarrantyRequestModel request;

  const TechnicianWarrantyDetailPage({super.key, required this.request});

  @override
  State<TechnicianWarrantyDetailPage> createState() =>
      _TechnicianWarrantyDetailPageState();
}

class _TechnicianWarrantyDetailPageState
    extends State<TechnicianWarrantyDetailPage> {
  final TechnicianWarrantyApi _api = TechnicianWarrantyApi();
  late TechnicianWarrantyRequestModel _request;
  bool _isLoading = true;
  bool _isUpdating = false;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    _request = widget.request;
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _loadFailed = false;
    });
    try {
      final request = await _api.getRequest(widget.request.id);
      if (mounted) setState(() => _request = request);
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  bool get _isTerminal =>
      const {'COMPLETED', 'DECLINED', 'CANCELLED'}.contains(_request.status);

  bool get _canComplete =>
      _request.scheduledAt != null ||
      _request.status == 'SCHEDULED' ||
      _request.status == 'IN_PROGRESS';

  int get _activeStep {
    if (_isTerminal) return 4;
    if (_request.status == 'IN_PROGRESS') return 3;
    if (_request.scheduledAt != null || _request.status == 'SCHEDULED') {
      return 2;
    }
    if (!_request.requiresAcknowledgement) return 1;
    return 0;
  }

  Future<void> _acceptRequest() async {
    setState(() => _isUpdating = true);
    try {
      _request = _request.isTransferred
          ? await _api.accept(_request.id)
          : await _api.acknowledge(_request.id);
      if (!mounted) return;
      setState(() {});
      _showMessage('technician.activity.warranty.accept_success'.tr());
    } catch (_) {
      if (mounted) {
        _showMessage(
          'technician.activity.warranty.action_error'.tr(),
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  Future<void> _declineRequest() async {
    final controller = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('technician.activity.warranty.decline_title'.tr()),
        content: TextField(
          controller: controller,
          minLines: 2,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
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
    if (confirmed != true || reason.isEmpty) return;

    setState(() => _isUpdating = true);
    try {
      _request = await _api.decline(id: _request.id, reason: reason);
      if (!mounted) return;
      setState(() {});
      _showMessage('technician.activity.warranty.decline_success'.tr());
    } catch (_) {
      if (mounted) {
        _showMessage(
          'technician.activity.warranty.action_error'.tr(),
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  Future<void> _openSchedule() async {
    if (_request.customerConfirmedAt != null) return;

    final completed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => TechnicianWarrantySchedulePage(request: _request),
      ),
    );
    if (completed == true && mounted) {
      await _loadDetail();
      if (mounted) {
        _showMessage('technician.activity.warranty.schedule_success'.tr());
      }
    }
  }

  Future<void> _openCompletion() async {
    final completed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => TechnicianWarrantyCompletePage(request: _request),
      ),
    );
    if (completed == true && mounted) {
      await _loadDetail();
      if (mounted) {
        _showMessage('technician.activity.warranty.complete_success'.tr());
      }
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final status = _request.assignmentStatus.isNotEmpty
        ? _request.assignmentStatus
        : _request.status;
    final statusTranslation = 'technician.activity.warranty.status.$status';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text(
          (_request.requiresAcknowledgement
                  ? 'technician.activity.warranty.detail_title'
                  : 'technician.activity.warranty.track_title')
              .tr(),
        ),
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              tooltip: 'common.retry'.tr(),
              onPressed: _loadDetail,
              icon: const Icon(Icons.refresh),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadDetail,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            if (_loadFailed) _LoadErrorBanner(onRetry: _loadDetail),
            _CustomerCard(request: _request),
            const SizedBox(height: 12),
            _DeviceIssueCard(request: _request),
            const SizedBox(height: 12),
            _RepairSnapshotCard(request: _request),
            const SizedBox(height: 12),
            _ProgressCard(
              activeStep: _activeStep,
              statusTranslation: statusTranslation,
            ),
            if (_request.result?.isNotEmpty == true ||
                _request.notCoveredReason?.isNotEmpty == true) ...[
              const SizedBox(height: 12),
              _ResultCard(request: _request),
            ],
            if (_request.assignmentHistory.isNotEmpty) ...[
              const SizedBox(height: 12),
              _HistoryCard(items: _request.assignmentHistory),
            ],
          ],
        ),
      ),
      bottomNavigationBar: _isTerminal
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: _buildActions(),
            ),
    );
  }

  Widget _buildActions() {
    if (_request.requiresAcknowledgement) {
      if (_request.isTransferred) {
        return Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _isUpdating ? null : _declineRequest,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                  minimumSize: const Size.fromHeight(52),
                ),
                child: Text('technician.activity.warranty.decline'.tr()),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _isUpdating ? null : _acceptRequest,
                style: _primaryButtonStyle(),
                child: _isUpdating
                    ? _progressIndicator()
                    : Text('technician.activity.warranty.accept'.tr()),
              ),
            ),
          ],
        );
      }
      return ElevatedButton(
        onPressed: _isUpdating ? null : _acceptRequest,
        style: _primaryButtonStyle(),
        child: _isUpdating
            ? _progressIndicator()
            : Text('technician.activity.warranty.acknowledge'.tr()),
      );
    }

    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _request.customerConfirmedAt != null
                ? null
                : _openSchedule,
            icon: const Icon(Icons.calendar_month_outlined),
            label: Text('technician.activity.warranty.schedule'.tr()),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              minimumSize: const Size.fromHeight(52),
            ),
          ),
        ),
        if (_canComplete) ...[
          const SizedBox(width: 10),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _openCompletion,
              icon: const Icon(Icons.check_circle_outline),
              label: Text(
                'technician.activity.warranty.complete'.tr(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              style: _primaryButtonStyle(),
            ),
          ),
        ],
      ],
    );
  }

  ButtonStyle _primaryButtonStyle() => ElevatedButton.styleFrom(
    backgroundColor: AppColors.primary,
    foregroundColor: Colors.white,
    minimumSize: const Size.fromHeight(52),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  );

  Widget _progressIndicator() => const SizedBox(
    width: 20,
    height: 20,
    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
  );
}

class _CustomerCard extends StatelessWidget {
  final TechnicianWarrantyRequestModel request;

  const _CustomerCard({required this.request});

  @override
  Widget build(BuildContext context) {
    return _DetailCard(
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                child: const Icon(
                  Icons.person_outline,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.customer.displayName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      request.customer.phone,
                      style: const TextStyle(
                        fontSize: 13,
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
          _InfoLine(
            icon: Icons.location_on_outlined,
            text: [
              request.serviceAddress.address,
              request.serviceAddress.wardCode,
            ].where((part) => part.isNotEmpty).join(', '),
          ),
          if (request.scheduledAt != null) ...[
            const SizedBox(height: 10),
            _InfoLine(
              icon: Icons.calendar_month_outlined,
              text: DateFormat(
                'HH:mm - dd/MM/yyyy',
                context.locale.languageCode,
              ).format(request.scheduledAt!),
            ),
          ],
        ],
      ),
    );
  }
}

class _DeviceIssueCard extends StatelessWidget {
  final TechnicianWarrantyRequestModel request;

  const _DeviceIssueCard({required this.request});

  @override
  Widget build(BuildContext context) {
    return _DetailCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeading(
            icon: Icons.devices_other_outlined,
            title: 'technician.activity.warranty.device_label'.tr(),
          ),
          const SizedBox(height: 12),
          Text(
            request.device.deviceTypeName.isEmpty
                ? 'technician.activity.warranty.device_fallback'.tr()
                : request.device.deviceTypeName,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          if (request.device.categoryName.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              request.device.categoryName,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
          const SizedBox(height: 12),
          _SectionHeading(
            icon: Icons.report_gmailerrorred_outlined,
            title: 'technician.activity.warranty.issue_title'.tr(),
          ),
          const SizedBox(height: 8),
          Text(
            request.issueDescription.isEmpty
                ? 'technician.activity.warranty.not_available'.tr()
                : request.issueDescription,
            style: const TextStyle(color: AppColors.textPrimary, height: 1.45),
          ),
          if (request.issueMedia.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              'technician.activity.warranty.media_title'.tr(),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 96,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: request.issueMedia.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final media = request.issueMedia[index];
                  final isVideo = media.mediaType.toUpperCase() == 'VIDEO';
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 116,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (!isVideo && media.fileUrl.isNotEmpty)
                            Image.network(
                              media.fileUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => _mediaPlaceholder(),
                            )
                          else
                            _mediaPlaceholder(),
                          if (isVideo)
                            const Center(
                              child: Icon(
                                Icons.play_circle_fill,
                                size: 32,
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
          ],
        ],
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

class _RepairSnapshotCard extends StatelessWidget {
  final TechnicianWarrantyRequestModel request;

  const _RepairSnapshotCard({required this.request});

  @override
  Widget build(BuildContext context) {
    return _DetailCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeading(
            icon: Icons.receipt_long_outlined,
            title: 'technician.activity.warranty.order_snapshot'.tr(),
          ),
          const SizedBox(height: 12),
          _InfoLine(icon: Icons.tag_outlined, text: '#${request.orderCode}'),
          if (request.completedAt != null) ...[
            const SizedBox(height: 10),
            _InfoLine(
              icon: Icons.check_circle_outline,
              text: 'technician.activity.warranty.repair_completed'.tr(
                args: [
                  DateFormat(
                    'dd/MM/yyyy',
                    context.locale.languageCode,
                  ).format(request.completedAt!),
                ],
              ),
            ),
          ],
          if (request.warrantyStartAt != null ||
              request.warrantyEndAt != null) ...[
            const Divider(height: 24),
            _InfoLine(
              icon: Icons.verified_user_outlined,
              text: [
                if (request.warrantyStartAt != null)
                  DateFormat(
                    'dd/MM/yyyy',
                    context.locale.languageCode,
                  ).format(request.warrantyStartAt!),
                if (request.warrantyEndAt != null)
                  DateFormat(
                    'dd/MM/yyyy',
                    context.locale.languageCode,
                  ).format(request.warrantyEndAt!),
              ].join(' - '),
            ),
          ],
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: request.orderId <= 0
                  ? null
                  : () {
                      Navigator.push<void>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TechnicianWarrantyPreviousOrderPage(
                            warrantyRequestId: request.id,
                          ),
                        ),
                      );
                    },
              icon: const Icon(Icons.receipt_long_outlined),
              label: Text(
                'technician.activity.warranty.view_previous_repair'.tr(),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final int activeStep;
  final String statusTranslation;

  const _ProgressCard({
    required this.activeStep,
    required this.statusTranslation,
  });

  @override
  Widget build(BuildContext context) {
    final labels = [
      'technician.activity.warranty.step_received'.tr(),
      'technician.activity.warranty.step_acknowledged'.tr(),
      'technician.activity.warranty.step_scheduled'.tr(),
      'technician.activity.warranty.step_inspection'.tr(),
      'technician.activity.warranty.step_complete'.tr(),
    ];

    return _DetailCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeading(
            icon: Icons.timeline_outlined,
            title: 'technician.activity.warranty.progress_title'.tr(),
          ),
          const SizedBox(height: 6),
          Text(
            statusTranslation.tr(),
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          for (var index = 0; index < labels.length; index++)
            _ProgressStep(
              label: labels[index],
              complete: index < activeStep,
              current: index == activeStep,
              isLast: index == labels.length - 1,
            ),
        ],
      ),
    );
  }
}

class _ProgressStep extends StatelessWidget {
  final String label;
  final bool complete;
  final bool current;
  final bool isLast;

  const _ProgressStep({
    required this.label,
    required this.complete,
    required this.current,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final color = complete || current ? AppColors.primary : AppColors.divider;
    return IntrinsicHeight(
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Icon(
                  complete
                      ? Icons.check_circle
                      : current
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  size: 18,
                  color: color,
                ),
                if (!isLast)
                  Expanded(child: Container(width: 2, color: AppColors.border)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14, top: 1),
              child: Text(
                label,
                style: TextStyle(
                  color: complete || current
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: current ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final TechnicianWarrantyRequestModel request;

  const _ResultCard({required this.request});

  @override
  Widget build(BuildContext context) {
    return _DetailCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeading(
            icon: Icons.fact_check_outlined,
            title: 'technician.activity.warranty.result'.tr(),
          ),
          if (request.covered != null) ...[
            const SizedBox(height: 10),
            Text(
              (request.covered!
                      ? 'technician.activity.warranty.covered'
                      : 'technician.activity.warranty.not_covered')
                  .tr(),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: request.covered! ? AppColors.success : AppColors.error,
              ),
            ),
          ],
          if (request.result?.isNotEmpty == true) ...[
            const SizedBox(height: 8),
            Text(
              request.result!,
              style: const TextStyle(
                color: AppColors.textPrimary,
                height: 1.45,
              ),
            ),
          ],
          if (request.notCoveredReason?.isNotEmpty == true) ...[
            const SizedBox(height: 8),
            Text(
              '${'technician.activity.warranty.not_covered_reason'.tr()}: ${request.notCoveredReason}',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final List<TechnicianWarrantyAssignmentHistoryModel> items;

  const _HistoryCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return _DetailCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeading(
            icon: Icons.history,
            title: 'technician.activity.warranty.assignment_history'.tr(),
          ),
          const SizedBox(height: 10),
          for (final item in items) ...[
            Text(
              item.action.replaceAll('_', ' '),
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (item.createdAt != null)
              Padding(
                padding: const EdgeInsets.only(top: 3, bottom: 10),
                child: Text(
                  DateFormat(
                    'HH:mm - dd/MM/yyyy',
                    context.locale.languageCode,
                  ).format(item.createdAt!),
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final TechnicianWarrantyRequestModel request;

  const _StatusBadge({required this.request});

  @override
  Widget build(BuildContext context) {
    final status = request.assignmentStatus.isNotEmpty
        ? request.assignmentStatus
        : request.status;
    return Container(
      constraints: const BoxConstraints(maxWidth: 140),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        'technician.activity.warranty.status.$status'.tr(),
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionHeading({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 19, color: AppColors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoLine({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text.isEmpty
                ? 'technician.activity.warranty.not_available'.tr()
                : text,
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

class _DetailCard extends StatelessWidget {
  final Widget child;

  const _DetailCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

class _LoadErrorBanner extends StatelessWidget {
  final VoidCallback onRetry;

  const _LoadErrorBanner({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'technician.activity.warranty.action_error'.tr(),
              style: const TextStyle(color: AppColors.error),
            ),
          ),
          TextButton(onPressed: onRetry, child: Text('common.retry'.tr())),
        ],
      ),
    );
  }
}
