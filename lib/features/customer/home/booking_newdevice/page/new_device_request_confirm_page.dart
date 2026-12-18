import 'package:easy_localization/easy_localization.dart';
import 'package:fixhome/common/constants/app_color.dart';
import 'package:fixhome/features/customer/main/page/customer_main_page.dart';
import 'package:fixhome/features/customer/home/booking/cubit/booking_cubit.dart';
import 'package:fixhome/features/customer/home/booking/cubit/booking_state.dart';
import 'package:fixhome/features/customer/home/booking_newdevice/cubit/new_device_request_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NewDeviceRequestConfirmPage extends StatefulWidget {
  final int categoryId;
  final String categoryName;
  final String deviceName;

  const NewDeviceRequestConfirmPage({
    super.key,
    required this.categoryId,
    required this.categoryName,
    required this.deviceName,
  });

  @override
  State<NewDeviceRequestConfirmPage> createState() =>
      _NewDeviceRequestConfirmPageState();
}

class _NewDeviceRequestConfirmPageState
    extends State<NewDeviceRequestConfirmPage> {
  bool _navigated = false;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NewDeviceRequestCubit, NewDeviceRequestState>(
      listener: (context, requestState) {
        if (requestState.status == NewDeviceRequestStatus.success &&
            !_navigated) {
          _navigated = true;
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (_) => const MainCustomerPage(initialIndex: 1),
            ),
            (route) => false,
          );
        }
        if (requestState.status == NewDeviceRequestStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                requestState.errorMessage ??
                    'customer.new_device.submit_error'.tr(),
              ),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, requestState) {
        final booking = context.watch<BookingCubit>().state;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text('customer.new_device.confirm_title'.tr()),
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.textPrimary,
            elevation: 0,
          ),
          body: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _section(
                      icon: Icons.devices_outlined,
                      title: 'customer.booking.device_info'.tr(),
                      child: Column(
                        children: [
                          _detail(
                            'customer.booking.category'.tr(),
                            widget.categoryName,
                          ),
                          _detail(
                            'customer.booking.device'.tr(),
                            widget.deviceName,
                          ),
                        ],
                      ),
                    ),
                    _section(
                      icon: Icons.warning_amber_rounded,
                      title: 'customer.new_device.issue_title'.tr(),
                      child: Text(
                        booking.issueDescription,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          height: 1.4,
                        ),
                      ),
                    ),
                    _section(
                      icon: Icons.photo_library_outlined,
                      title: 'customer.new_device.media_title'.tr(),
                      child: Text(
                        'customer.new_device.media_count'.tr(
                          args: ['${booking.mediaList.length}'],
                        ),
                      ),
                    ),
                    _section(
                      icon: Icons.access_time,
                      title: 'customer.booking.time_title'.tr(),
                      child: Text(_timeLabel(booking)),
                    ),
                    _section(
                      icon: Icons.location_on_outlined,
                      title: 'customer.booking.location_title'.tr(),
                      child: Text(
                        booking.address,
                        style: const TextStyle(height: 1.4),
                      ),
                    ),
                    _section(
                      icon: Icons.person_outline,
                      title: 'customer.booking.contact_title'.tr(),
                      child: Column(
                        children: [
                          _detail(
                            'customer.booking.contact_name'.tr(),
                            booking.contactName,
                          ),
                          _detail(
                            'customer.booking.contact_phone'.tr(),
                            booking.contactPhone,
                          ),
                          if (booking.customerNote.isNotEmpty)
                            _detail(
                              'customer.booking.customer_note'.tr(),
                              booking.customerNote,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'customer.new_device.pending_notice'.tr(),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed:
                          requestState.status ==
                              NewDeviceRequestStatus.submitting
                          ? null
                          : () => context.read<NewDeviceRequestCubit>().submit(
                              categoryId: widget.categoryId,
                              deviceName: widget.deviceName,
                              booking: booking,
                            ),
                      icon:
                          requestState.status ==
                              NewDeviceRequestStatus.submitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.arrow_forward),
                      label: Text(
                        requestState.status == NewDeviceRequestStatus.submitting
                            ? 'customer.new_device.submitting'.tr()
                            : 'customer.new_device.submit'.tr(),
                      ),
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
              ),
            ],
          ),
        );
      },
    );
  }

  String _timeLabel(BookingState booking) {
    if (booking.requestedTimeType == 'SCHEDULED' &&
        booking.scheduledAt != null) {
      return DateFormat('HH:mm - dd/MM/yyyy').format(booking.scheduledAt!);
    }
    return 'customer.booking.now'.tr();
  }

  Widget _section({
    required IconData icon,
    required String title,
    required Widget child,
  }) {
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
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _detail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
