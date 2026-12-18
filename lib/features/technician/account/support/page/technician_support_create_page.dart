import 'dart:io';

import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:fixhome/common/constants/app_color.dart';
import 'package:fixhome/features/technician/activity/model/technician_order_model.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../api/technician_support_api.dart';

class TechnicianSupportCreatePage extends StatefulWidget {
  const TechnicianSupportCreatePage({super.key});

  @override
  State<TechnicianSupportCreatePage> createState() =>
      _TechnicianSupportCreatePageState();
}

class _TechnicianSupportCreatePageState
    extends State<TechnicianSupportCreatePage> {
  final TechnicianSupportApi _api = TechnicianSupportApi();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  final List<File> _selectedFiles = [];
  final List<int> _mediaIds = [];
  late Future<List<TechnicianOrderModel>> _ordersFuture;
  TechnicianOrderModel? _selectedOrder;
  String _selectedRequestType = 'SUPPORT';
  String _selectedCategory = 'CUSTOMER_ISSUE';
  bool _isUploading = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _ordersFuture = _api.getAssignedOrders();
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _retryOrders() {
    setState(() => _ordersFuture = _api.getAssignedOrders());
  }

  Future<void> _selectOrder(List<TechnicianOrderModel> orders) async {
    final order = await showModalBottomSheet<TechnicianOrderModel>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.65,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: Text(
                  'technician.account.support_ticket.select_order'.tr(),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  itemCount: orders.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = orders[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primary.withValues(
                          alpha: 0.1,
                        ),
                        child: const Icon(
                          Icons.home_repair_service_outlined,
                          color: AppColors.primary,
                        ),
                      ),
                      title: Text(
                        item.orderCode.isNotEmpty
                            ? item.orderCode
                            : '#${item.id}',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        [
                          if (item.deviceName.isNotEmpty) item.deviceName,
                          if (item.contactName.isNotEmpty) item.contactName,
                          item.status.replaceAll('_', ' '),
                        ].join(' · '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                      onTap: () => Navigator.pop(context, item),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (order != null && mounted) {
      setState(() => _selectedOrder = order);
    }
  }

  Future<void> _pickEvidence() async {
    if (_selectedFiles.length >= 5 || _isUploading) return;
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (image == null || !mounted) return;

    setState(() => _isUploading = true);
    try {
      final mediaId = await _api.uploadMedia(File(image.path));
      if (!mounted) return;
      setState(() {
        _mediaIds.add(mediaId);
        _selectedFiles.add(File(image.path));
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_errorMessage(error, 'upload_error')),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      final ticket = await _api.createTicket(
        subject: _subjectController.text.trim(),
        content: _contentController.text.trim(),
        requestType: _selectedRequestType,
        category: _selectedCategory,
        orderId: _selectedOrder?.id,
        mediaIds: _mediaIds,
      );
      if (!mounted) return;
      Navigator.pop(context, ticket);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_errorMessage(error, 'create_error')),
          backgroundColor: AppColors.error,
        ),
      );
      setState(() => _isSubmitting = false);
    }
  }

  String _errorMessage(Object error, String fallbackKey) {
    if (error is DioException) {
      final response = error.response;
      final data = response?.data;
      String? detail;
      if (data is Map) {
        detail =
            data['message']?.toString() ??
            data['detail']?.toString() ??
            data['error']?.toString();
      } else if (data is String && data.trim().isNotEmpty) {
        detail = data.trim();
      }
      if (response?.statusCode != null) {
        final status = 'HTTP ${response!.statusCode}';
        return detail == null || detail.isEmpty ? status : '$status: $detail';
      }
    }
    return 'technician.account.support_ticket.$fallbackKey'.tr();
  }

  Widget _buildOrderField() {
    return FutureBuilder<List<TechnicianOrderModel>>(
      future: _ordersFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Row(
            children: [
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'technician.account.support_ticket.loading_orders'.tr(),
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ],
          );
        }

        if (snapshot.hasError) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'technician.account.support_ticket.orders_load_error'.tr(),
                style: const TextStyle(color: AppColors.error, fontSize: 12),
              ),
              TextButton.icon(
                onPressed: _retryOrders,
                icon: const Icon(Icons.refresh),
                label: Text('technician.account.support_ticket.retry'.tr()),
              ),
            ],
          );
        }

        final orders = snapshot.data ?? const [];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_selectedOrder == null)
              OutlinedButton.icon(
                onPressed: orders.isEmpty ? null : () => _selectOrder(orders),
                icon: const Icon(Icons.receipt_long_outlined),
                label: Text(
                  'technician.account.support_ticket.select_order'.tr(),
                ),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.receipt_long_outlined,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _selectedOrder!.orderCode.isNotEmpty
                                ? _selectedOrder!.orderCode
                                : '#${_selectedOrder!.id}',
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (_selectedOrder!.deviceName.isNotEmpty)
                            Text(
                              _selectedOrder!.deviceName,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'technician.account.support_ticket.clear_order'
                          .tr(),
                      onPressed: () => setState(() => _selectedOrder = null),
                      icon: const Icon(
                        Icons.close,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            if (orders.isEmpty && _selectedOrder == null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'technician.account.support_ticket.no_orders'.tr(),
                  style: const TextStyle(
                    color: AppColors.textHint,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'technician.account.support_ticket.create_title'.tr(),
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            _SectionLabel(
              'technician.account.support_ticket.request_type'.tr(),
              required: true,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _selectedRequestType,
              decoration: const InputDecoration(
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(),
              ),
              items: [
                for (final requestType in ['SUPPORT', 'COMPLAINT'])
                  DropdownMenuItem(
                    value: requestType,
                    child: Text(
                      'technician.account.support_ticket.request_types.$requestType'
                          .tr(),
                    ),
                  ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedRequestType = value);
                }
              },
            ),
            const SizedBox(height: 18),
            _SectionLabel(
              'technician.account.support_ticket.category_label'.tr(),
              required: true,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: const InputDecoration(
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(),
              ),
              items: [
                for (final category in [
                  'CUSTOMER_ISSUE',
                  'WALLET_ESCROW',
                  'PROFILE_ACCOUNT',
                  'APP_ISSUE',
                  'OTHER',
                ])
                  DropdownMenuItem(
                    value: category,
                    child: Text(
                      'technician.account.support_ticket.categories.$category'
                          .tr(),
                    ),
                  ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedCategory = value);
                }
              },
            ),
            const SizedBox(height: 18),
            _SectionLabel('technician.account.support_ticket.order_label'.tr()),
            const SizedBox(height: 8),
            _buildOrderField(),
            const SizedBox(height: 18),
            _SectionLabel(
              'technician.account.support_ticket.subject_label'.tr(),
              required: true,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _subjectController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                hintText: 'technician.account.support_ticket.subject_hint'.tr(),
                filled: true,
                fillColor: AppColors.surface,
                border: const OutlineInputBorder(),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'technician.account.support_ticket.subject_required'.tr()
                  : null,
            ),
            const SizedBox(height: 18),
            _SectionLabel(
              'technician.account.support_ticket.content_label'.tr(),
              required: true,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _contentController,
              textCapitalization: TextCapitalization.sentences,
              minLines: 5,
              maxLines: 8,
              decoration: InputDecoration(
                hintText: 'technician.account.support_ticket.content_hint'.tr(),
                filled: true,
                fillColor: AppColors.surface,
                border: const OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'technician.account.support_ticket.content_required'.tr()
                  : null,
            ),
            const SizedBox(height: 18),
            _SectionLabel('technician.account.support_ticket.evidence'.tr()),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final file in _selectedFiles)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.file(
                      file,
                      width: 86,
                      height: 86,
                      fit: BoxFit.cover,
                      semanticLabel:
                          'technician.account.support_ticket.evidence'.tr(),
                    ),
                  ),
                if (_selectedFiles.length < 5)
                  InkWell(
                    onTap: _isUploading ? null : _pickEvidence,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 86,
                      height: 86,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: _isUploading
                          ? const Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primary,
                              ),
                            )
                          : const Icon(
                              Icons.add_photo_alternate_outlined,
                              color: AppColors.primary,
                            ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _isSubmitting || _isUploading ? null : _submit,
              icon: const Icon(Icons.send_outlined),
              label: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text('technician.account.support_ticket.submit'.tr()),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  final bool required;

  const _SectionLabel(this.label, {this.required = false});

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
        children: [
          if (required)
            const TextSpan(
              text: ' *',
              style: TextStyle(color: AppColors.error),
            ),
        ],
      ),
    );
  }
}
