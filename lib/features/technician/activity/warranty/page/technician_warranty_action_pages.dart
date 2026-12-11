import 'package:easy_localization/easy_localization.dart';
import 'package:dio/dio.dart';
import 'package:fixhome/common/constants/app_color.dart';
import 'package:fixhome/features/technician/activity/warranty/api/technician_warranty_api.dart';
import 'package:fixhome/features/technician/activity/warranty/model/warranty_request_model.dart';
import 'package:flutter/material.dart';

String _warrantyActionErrorMessage(Object error) {
  if (error is DioException) {
    final response = error.response;
    final data = response?.data;
    String? detail;
    if (data is Map) {
      for (final key in ['message', 'detail', 'error_description']) {
        final value = data[key]?.toString().trim();
        if (value != null && value.isNotEmpty) {
          detail = value;
          break;
        }
      }
      detail ??= data['errors']?.toString();
    } else if (data is String && data.trim().isNotEmpty) {
      detail = data.trim();
    }

    if (response?.statusCode != null) {
      final status = 'HTTP ${response!.statusCode}';
      return detail == null ? status : '$status: $detail';
    }

    if (const {
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.receiveTimeout,
      DioExceptionType.connectionError,
    }.contains(error.type)) {
      return 'technician.activity.warranty.network_error'.tr();
    }

    return 'technician.activity.warranty.action_error'.tr();
  }

  return error.toString();
}

class TechnicianWarrantySchedulePage extends StatefulWidget {
  final TechnicianWarrantyRequestModel request;

  const TechnicianWarrantySchedulePage({super.key, required this.request});

  @override
  State<TechnicianWarrantySchedulePage> createState() =>
      _TechnicianWarrantySchedulePageState();
}

class _TechnicianWarrantySchedulePageState
    extends State<TechnicianWarrantySchedulePage> {
  final TechnicianWarrantyApi _api = TechnicianWarrantyApi();
  late DateTime _selectedDate;
  TimeOfDay _selectedTime = const TimeOfDay(hour: 9, minute: 0);
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final scheduledAt = widget.request.scheduledAt;
    _selectedDate = scheduledAt != null && scheduledAt.isAfter(now)
        ? DateUtils.dateOnly(scheduledAt)
        : DateUtils.dateOnly(now.add(const Duration(days: 1)));
    if (scheduledAt != null) {
      _selectedTime = TimeOfDay.fromDateTime(scheduledAt);
    }
  }

  Future<void> _selectTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (selected != null && mounted) {
      setState(() => _selectedTime = selected);
    }
  }

  Future<void> _confirmSchedule() async {
    final scheduledAt = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );
    if (!scheduledAt.isAfter(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('technician.activity.warranty.time_required'.tr()),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await _api.proposeSchedule(
        id: widget.request.id,
        scheduledAt: scheduledAt,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_warrantyActionErrorMessage(error)),
          backgroundColor: AppColors.error,
        ),
      );
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text('technician.activity.warranty.schedule_title'.tr()),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _InfoCard(
            icon: Icons.event_available_outlined,
            title: 'technician.activity.warranty.schedule_hint'.tr(),
            subtitle: widget.request.customer.displayName,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: CalendarDatePicker(
              initialDate: _selectedDate,
              firstDate: DateUtils.dateOnly(DateTime.now()),
              lastDate: DateUtils.dateOnly(
                DateTime.now().add(const Duration(days: 365)),
              ),
              onDateChanged: (date) {
                setState(() => _selectedDate = DateUtils.dateOnly(date));
              },
            ),
          ),
          const SizedBox(height: 12),
          Material(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      DateFormat(
                        'EEEE, dd/MM/yyyy',
                        context.locale.languageCode,
                      ).format(_selectedDate),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _isSubmitting ? null : _selectTime,
            icon: const Icon(Icons.schedule),
            label: Row(
              children: [
                Expanded(
                  child: Text(
                    'technician.activity.warranty.select_time'.tr(),
                    textAlign: TextAlign.left,
                  ),
                ),
                Text(
                  _selectedTime.format(context),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              minimumSize: const Size.fromHeight(52),
              side: const BorderSide(color: AppColors.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: ElevatedButton(
          onPressed: _isSubmitting ? null : _confirmSchedule,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: _isSubmitting
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : Text('technician.activity.warranty.confirm_schedule'.tr()),
        ),
      ),
    );
  }
}

class TechnicianWarrantyCompletePage extends StatefulWidget {
  final TechnicianWarrantyRequestModel request;

  const TechnicianWarrantyCompletePage({super.key, required this.request});

  @override
  State<TechnicianWarrantyCompletePage> createState() =>
      _TechnicianWarrantyCompletePageState();
}

class _TechnicianWarrantyCompletePageState
    extends State<TechnicianWarrantyCompletePage> {
  final TechnicianWarrantyApi _api = TechnicianWarrantyApi();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _resultController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();
  bool _covered = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _resultController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _confirmCompletion() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      await _api.complete(
        id: widget.request.id,
        covered: _covered,
        result: _resultController.text.trim(),
        notCoveredReason: _covered ? null : _reasonController.text.trim(),
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_warrantyActionErrorMessage(error)),
          backgroundColor: AppColors.error,
        ),
      );
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text('technician.activity.warranty.complete_title'.tr()),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _InfoCard(
              icon: Icons.home_repair_service_outlined,
              title: widget.request.device.deviceTypeName.isEmpty
                  ? 'technician.activity.warranty.device_fallback'.tr()
                  : widget.request.device.deviceTypeName,
              subtitle: '#${widget.request.orderCode}',
            ),
            const SizedBox(height: 12),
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
                    'technician.activity.warranty.coverage_title'.tr(),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  RadioGroup<bool>(
                    groupValue: _covered,
                    onChanged: (value) {
                      if (value != null) setState(() => _covered = value);
                    },
                    child: Column(
                      children: [
                        _CoverageOption(
                          label: 'technician.activity.warranty.covered'.tr(),
                          value: true,
                          groupValue: _covered,
                          onChanged: (value) =>
                              setState(() => _covered = value),
                        ),
                        const SizedBox(height: 8),
                        _CoverageOption(
                          label: 'technician.activity.warranty.not_covered'
                              .tr(),
                          value: false,
                          groupValue: _covered,
                          onChanged: (value) =>
                              setState(() => _covered = value),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _resultController,
                    minLines: 3,
                    maxLines: 5,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: 'technician.activity.warranty.result'.tr(),
                      alignLabelWithHint: true,
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'technician.activity.warranty.result_required'
                            .tr();
                      }
                      return null;
                    },
                  ),
                  if (!_covered) ...[
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _reasonController,
                      minLines: 2,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        labelText:
                            'technician.activity.warranty.not_covered_reason'
                                .tr(),
                        alignLabelWithHint: true,
                        filled: true,
                        fillColor: AppColors.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (value) {
                        if (!_covered &&
                            (value == null || value.trim().isEmpty)) {
                          return 'technician.activity.warranty.reason_required'
                              .tr();
                        }
                        return null;
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: ElevatedButton(
          onPressed: _isSubmitting ? null : _confirmCompletion,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: _isSubmitting
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : Text('technician.activity.warranty.confirm_complete'.tr()),
        ),
      ),
    );
  }
}

class _CoverageOption extends StatelessWidget {
  final String label;
  final bool value;
  final bool groupValue;
  final ValueChanged<bool> onChanged;

  const _CoverageOption({
    required this.label,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final selected = groupValue == value;
    return Material(
      color: selected
          ? AppColors.primary.withValues(alpha: 0.06)
          : AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => onChanged(value),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Radio<bool>(value: value),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.subtitle,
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
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
