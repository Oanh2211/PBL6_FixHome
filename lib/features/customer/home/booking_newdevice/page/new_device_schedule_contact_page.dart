import 'package:easy_localization/easy_localization.dart';
import 'package:fixhome/common/constants/app_color.dart';
import 'package:fixhome/features/customer/home/booking/cubit/booking_cubit.dart';
import 'package:fixhome/features/customer/home/booking/cubit/booking_state.dart';
import 'package:fixhome/features/customer/home/booking/pages/widget/booking_time_picker.dart';
import 'package:fixhome/features/customer/home/booking_newdevice/cubit/new_device_request_cubit.dart';
import 'package:fixhome/features/customer/home/booking_newdevice/page/new_device_request_confirm_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NewDeviceScheduleContactPage extends StatefulWidget {
  final int categoryId;
  final String categoryName;
  final String deviceName;

  const NewDeviceScheduleContactPage({
    super.key,
    required this.categoryId,
    required this.categoryName,
    required this.deviceName,
  });

  @override
  State<NewDeviceScheduleContactPage> createState() =>
      _NewDeviceScheduleContactPageState();
}

class _NewDeviceScheduleContactPageState
    extends State<NewDeviceScheduleContactPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    final booking = context.read<BookingCubit>().state;
    _nameController = TextEditingController(text: booking.contactName);
    _phoneController = TextEditingController(text: booking.contactPhone);
    _noteController = TextEditingController(text: booking.customerNote);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _continue(BookingState state) {
    if (!_formKey.currentState!.validate()) return;
    if (state.requestedTimeType == 'SCHEDULED' &&
        (state.scheduledAt == null ||
            !state.scheduledAt!.isAfter(DateTime.now()))) {
      _showError('customer.booking.invalid_schedule'.tr());
      return;
    }

    final bookingCubit = context.read<BookingCubit>();
    bookingCubit.updateContact(
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim().replaceAll(RegExp(r'[\s.-]'), ''),
    );
    bookingCubit.updateCustomerNote(_noteController.text.trim());
    final requestCubit = context.read<NewDeviceRequestCubit>();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: bookingCubit),
            BlocProvider.value(value: requestCubit),
          ],
          child: NewDeviceRequestConfirmPage(
            categoryId: widget.categoryId,
            categoryName: widget.categoryName,
            deviceName: widget.deviceName,
          ),
        ),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('customer.new_device.schedule_contact_title'.tr()),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: BlocBuilder<BookingCubit, BookingState>(
        builder: (context, state) => Column(
          children: [
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: BookingTimePicker(
                        selectedType: state.requestedTimeType,
                        scheduledAt: state.scheduledAt,
                        onSelectNow: context.read<BookingCubit>().selectNow,
                        onSelectScheduled: context
                            .read<BookingCubit>()
                            .selectScheduled,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _input(
                      label: 'customer.booking.contact_name'.tr(),
                      hint: 'customer.new_device.contact_name_hint'.tr(),
                      controller: _nameController,
                      icon: Icons.person_outline,
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'customer.booking.contact_required'.tr()
                          : null,
                    ),
                    _input(
                      label: 'customer.booking.contact_phone'.tr(),
                      hint: 'customer.new_device.contact_phone_hint'.tr(),
                      controller: _phoneController,
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      validator: (value) {
                        final phone = (value ?? '').replaceAll(
                          RegExp(r'[\s.-]'),
                          '',
                        );
                        if (phone.isEmpty) {
                          return 'customer.booking.phone_required'.tr();
                        }
                        if (!RegExp(r'^\+?[0-9]{9,15}$').hasMatch(phone)) {
                          return 'customer.booking.phone_invalid'.tr();
                        }
                        return null;
                      },
                    ),
                    _input(
                      label: 'customer.booking.customer_note'.tr(),
                      hint: 'customer.booking.note_hint'.tr(),
                      controller: _noteController,
                      icon: Icons.edit_note_outlined,
                      maxLines: 4,
                      required: false,
                    ),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () => _continue(state),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text('customer.booking.continue'.tr()),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _input({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    bool required = true,
    String? Function(String?)? validator,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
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
            label,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            textInputAction: maxLines == 1
                ? TextInputAction.next
                : TextInputAction.newline,
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: maxLines == 1 ? Icon(icon) : null,
              filled: true,
              fillColor: AppColors.surfaceMuted,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
            validator: required ? validator : null,
          ),
        ],
      ),
    );
  }
}
