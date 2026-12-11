import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:fixhome/common/constants/app_color.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../api/complaint_api.dart';
import '../model/complaint_model.dart';

class CreateComplaintPage extends StatefulWidget {
  final int orderId;
  final String orderCode;
  final ValueChanged<ComplaintModel>? onCreated;

  const CreateComplaintPage({
    super.key,
    required this.orderId,
    required this.orderCode,
    this.onCreated,
  });

  @override
  State<CreateComplaintPage> createState() => _CreateComplaintPageState();
}

class _CreateComplaintPageState extends State<CreateComplaintPage> {
  final _api = ComplaintApi();
  final _picker = ImagePicker();
  final _contentController = TextEditingController();
  final List<int> _mediaIds = [];
  final List<File> _selectedFiles = [];
  String _complaintType = 'PRICE_TRANSPARENCY';
  bool _isUploading = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    if (_selectedFiles.length >= 5) return;
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked == null) return;
    setState(() => _isUploading = true);
    try {
      final mediaId = await _api.uploadMedia(
        File(picked.path),
        mediaType: 'IMAGE',
      );
      if (!mounted) return;
      setState(() {
        _mediaIds.add(mediaId);
        _selectedFiles.add(File(picked.path));
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('customer.complaint.upload_error'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Future<void> _submit() async {
    final content = _contentController.text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('customer.complaint.content_required'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      final complaint = await _api.createComplaint(
        orderId: widget.orderId,
        complaintType: _complaintType,
        content: content,
        mediaIds: _mediaIds,
      );
      if (!mounted) return;
      widget.onCreated?.call(complaint);
      Navigator.pop(context, complaint);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('customer.complaint.create_success'.tr()),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('customer.complaint.create_error'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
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
          'customer.complaint.create_title'.tr(),
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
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
                    child: Text(
                      '#${widget.orderCode}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'customer.complaint.type_label'.tr(),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _complaintType,
              decoration: const InputDecoration(
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(),
              ),
              items: [
                for (final type in [
                  'TECHNICIAN_ATTITUDE',
                  'PRICE_TRANSPARENCY',
                  'REPAIR_QUALITY',
                  'PRICE_DISPUTE',
                  'OTHER',
                ])
                  DropdownMenuItem(
                    value: type,
                    child: Text('customer.complaint.types.$type'.tr()),
                  ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _complaintType = value);
              },
            ),
            const SizedBox(height: 16),
            Text(
              'customer.complaint.content_label'.tr(),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _contentController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'customer.complaint.content_hint'.tr(),
                filled: true,
                fillColor: AppColors.surface,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'customer.complaint.media_label'.tr(),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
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
                    ),
                  ),
                if (_selectedFiles.length < 5)
                  InkWell(
                    onTap: _isUploading ? null : _pickImage,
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
                          ? const CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary,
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
            child: ElevatedButton(
              onPressed: _isSubmitting || _isUploading ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      'customer.complaint.submit'.tr(),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
