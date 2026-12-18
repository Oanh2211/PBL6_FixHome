import 'package:easy_localization/easy_localization.dart';
import 'package:fixhome/common/constants/app_color.dart';
import 'package:fixhome/features/customer/activity/page/order_tracking_page.dart';
import 'package:fixhome/features/customer/home/booking_newdevice/api/new_device_request_api.dart';
import 'package:fixhome/features/customer/home/booking_newdevice/model/new_device_request_model.dart';
import 'package:flutter/material.dart';

class NewDeviceRequestDetailPage extends StatefulWidget {
  final int requestId;

  const NewDeviceRequestDetailPage({super.key, required this.requestId});

  @override
  State<NewDeviceRequestDetailPage> createState() =>
      _NewDeviceRequestDetailPageState();
}

class _NewDeviceRequestDetailPageState
    extends State<NewDeviceRequestDetailPage> {
  final NewDeviceRequestApi _api = NewDeviceRequestApi();
  late Future<NewDeviceRequestModel> _requestFuture;

  @override
  void initState() {
    super.initState();
    _requestFuture = _api.getRequest(widget.requestId);
  }

  void _reload() {
    setState(() {
      _requestFuture = _api.getRequest(widget.requestId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('customer.new_device.detail_title'.tr()),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'common.retry'.tr(),
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<NewDeviceRequestModel>(
        future: _requestFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'customer.new_device.detail_error'.tr(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.error),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _reload,
                      child: Text('common.retry'.tr()),
                    ),
                  ],
                ),
              ),
            );
          }
          final request = snapshot.data;
          if (request == null) {
            return Center(child: Text('customer.new_device.detail_error'.tr()));
          }
          return _buildDetails(request);
        },
      ),
    );
  }

  Widget _buildDetails(NewDeviceRequestModel request) {
    final status = request.status.toUpperCase();
    final isApproved = status == 'APPROVED';
    final isRejected = status == 'REJECTED';
    final statusColor = isApproved
        ? AppColors.success
        : isRejected
        ? AppColors.error
        : AppColors.primary;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Icon(
                isApproved
                    ? Icons.check_circle_outline
                    : isRejected
                    ? Icons.cancel_outlined
                    : Icons.hourglass_top_rounded,
                color: statusColor,
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'customer.new_device.status_title'.tr(),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _statusLabel(status),
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _section('customer.booking.device_info'.tr(), [
          _line('customer.booking.device'.tr(), request.deviceName),
        ]),
        _section('customer.new_device.issue_title'.tr(), [
          Text(
            request.issueDescription,
            style: const TextStyle(color: AppColors.textPrimary, height: 1.4),
          ),
        ]),
        _section('customer.booking.location_title'.tr(), [
          Text(request.address, style: const TextStyle(height: 1.4)),
        ]),
        if (isRejected && (request.rejectionReason?.isNotEmpty ?? false))
          _section('customer.new_device.rejection_reason'.tr(), [
            Text(request.rejectionReason!),
          ]),
        if (request.orderId != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          OrderTrackingPage(orderId: request.orderId!),
                    ),
                  );
                },
                icon: const Icon(Icons.track_changes),
                label: Text('customer.activity.track_order'.tr()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  String _statusLabel(String status) {
    final statusKey = switch (status) {
      'APPROVED' => 'customer.new_device.status_approved',
      'REJECTED' => 'customer.new_device.status_rejected',
      _ => 'customer.new_device.status_pending',
    };
    return statusKey.tr();
  }

  Widget _section(String title, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }

  Widget _line(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
